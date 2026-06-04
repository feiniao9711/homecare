import 'dart:async';
import 'dart:convert';
import 'dart:io' show HttpClient;
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_bmflocation/flutter_bmflocation.dart';
import 'package:http/io_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';
import 'package:homecare/config/api.dart';

// ============================================================
// 后台定位：flutter_background_service(通知栏常驻) + workmanager(定时触发)
// ============================================================

const _taskName = 'locationUpload';
const _frequency = Duration(minutes: 15);

// ---- 通用上传逻辑 ----
Future<void> _doUpload() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null || token.isEmpty) return;

    final plugin = LocationFlutterPlugin();
    final agree = await plugin.setAgreePrivacy(true);
    if (!agree) return;

    final opt = BaiduLocationAndroidOption(
      coordType: BMFLocationCoordType.bd09ll,
      openGps: true,
      isNeedAddress: false,
      isNeedAltitude: false,
      isNeedLocationDescribe: false,
      scanspan: 0,
      locationMode: BMFLocationMode.batterySaving,
    );
    final prepOk = await plugin.prepareLoc(opt.getMap(), {});
    if (!prepOk) return;

    final completer = Completer<BaiduLocation?>();
    plugin.singleLocationCallback(callback: (BaiduLocation r) {
      if (!completer.isCompleted) completer.complete(r);
    });

    await plugin.singleLocation({});
    final loc = await completer.future.timeout(
      const Duration(seconds: 1),
      onTimeout: () => null,
    );
    await plugin.stopLocation();

    if (loc == null || loc.latitude == null || loc.longitude == null) return;
    if (loc.latitude == 0.0 && loc.longitude == 0.0) return;

    final ioClient = HttpClient()
      ..badCertificateCallback = (cert, host, port) => true;
    final client = IOClient(ioClient);
    await client.post(
      Uri.parse('${ApiConfig.locations}/upload'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({'latitude': loc.latitude!, 'longitude': loc.longitude!}),
    );
    client.close();
  } catch (_) {}
}

// ---- flutter_background_service ----
@pragma('vm:entry-point')
void onServiceStart(ServiceInstance service) async {
  service.on('stop').listen((_) => service.stopSelf());
  service.on('upload').listen((_) => _doUpload());

  // 立即上传一次
  await _doUpload();

  // 每 15 分钟上传一次
  Timer.periodic(_frequency, (_) => _doUpload());
}

Future<void> _startForegroundService() async {
  try {
    final svc = FlutterBackgroundService();
    await svc.configure(
      iosConfiguration: IosConfiguration(autoStart: false),
      androidConfiguration: AndroidConfiguration(
        onStart: onServiceStart,
        autoStart: false,
        autoStartOnBoot: true,
        isForegroundMode: true,
        initialNotificationTitle: 'homecare 位置共享',
        initialNotificationContent: '正在后台共享位置信息',
        foregroundServiceNotificationId: 888,
        foregroundServiceTypes: [AndroidForegroundType.location],
        notificationChannelId: 'homecare_location',
      ),
    );
    await svc.startService();
  } catch (_) {}
}

Future<void> _stopForegroundService() async {
  final svc = FlutterBackgroundService();
  svc.invoke('stop');
}

// ---- workmanager 备份 ----
@pragma('vm:entry-point')
void workmanagerCallback() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName == _taskName) {
      await _doUpload();
      return true;
    }
    return false;
  });
}

Future<void> _startWorkManager() async {
  try {
    await Workmanager().initialize(workmanagerCallback);
    await Workmanager().registerPeriodicTask(
      'homecare_location',
      _taskName,
      frequency: _frequency,
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  } catch (_) {
    // workmanager 初始化失败不影响主流程
  }
}

Future<void> _stopWorkManager() async {
  await Workmanager().cancelByUniqueName('homecare_location');
}

// ---- 对外接口 ----
bool _started = false;

Future<bool> startBackgroundLocation() async {
  if (_started) return true;
  // 鸿蒙上 flutter_background_service/workmanager 会导致闪退
  if (ApiConfig.isHarmonyOS) return false;
  try {
    await _startForegroundService();
  } catch (e) {
    // foreground service 失败不影响 app 运行
  }
  try {
    await _startWorkManager();
  } catch (e) {
    // workmanager 失败不影响 app 运行
  }
  _started = true;
  return true;
}

Future<void> stopBackgroundLocation() async {
  if (!_started) return;
  await _stopForegroundService();
  await _stopWorkManager();
  _started = false;
}

// ---- 手动上传 ----
Future<String?> uploadCurrentLocation() async {
  try {
    await _doUpload().timeout(
      const Duration(seconds: 5),
      onTimeout: () => throw Exception('上传超时'),
    );
    return null;
  } catch (e) {
    return '上传失败: $e';
  }
}
