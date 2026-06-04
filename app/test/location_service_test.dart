import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homecare/services/location_service.dart';
import 'package:homecare/services/api_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('flutter_bmflocation');
  const mAgreePrivacy = 'flutter_bmflocation/setAgreePrivacy';
  const mSetOptions = 'flutter_bmflocation/setOptions';
  const mSeriesLoc = 'flutter_bmflocation/seriesLocation';
  const mStopLoc = 'flutter_bmflocation/stopLocation';
  const mCbSeries = 'kLocationSeriesLocation';

  LocationService newService() => LocationService(ApiService());

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('LocationService', () {
    test('requestPermissions returns true', () async {
      expect(await newService().requestPermissions(), isTrue);
    });

    test('fails with timeout when no location callback', () async {
      final svc = newService();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        switch (call.method) {
          case mAgreePrivacy:
            return {'result': true};
          case mSetOptions:
            return {'result': true};
          case mSeriesLoc:
            return {'result': true};
          case mStopLoc:
            return {'result': true};
          default:
            return null;
        }
      });

      final err = await svc.uploadCurrentLocation();
      expect(err, isNotNull);
      expect(err, contains('超时'));
    });

    test('fails on privacy agreement rejected', () async {
      final svc = newService();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        if (call.method == mAgreePrivacy) return {'result': false};
        return null;
      });

      final err = await svc.uploadCurrentLocation();
      expect(err, isNotNull);
      expect(err, contains('隐私协议'));
    });

    test('fails when setOptions fails', () async {
      final svc = newService();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        switch (call.method) {
          case mAgreePrivacy:
            return {'result': true};
          case mSetOptions:
            return {'result': false};
          default:
            return null;
        }
      });

      final err = await svc.uploadCurrentLocation();
      expect(err, isNotNull);
      expect(err, contains('配置失败'));
    });

    test('fails when seriesLocation start fails', () async {
      final svc = newService();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        switch (call.method) {
          case mAgreePrivacy:
            return {'result': true};
          case mSetOptions:
            return {'result': true};
          case mSeriesLoc:
            return {'result': false};
          default:
            return null;
        }
      });

      final err = await svc.uploadCurrentLocation();
      expect(err, isNotNull);
      expect(err, contains('启动失败'));
    });

    test('fails for (0,0) coordinates', () async {
      final svc = newService();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        switch (call.method) {
          case mAgreePrivacy:
            return {'result': true};
          case mSetOptions:
            return {'result': true};
          case mSeriesLoc:
            // native→Dart 回调模拟在单测中无法可靠工作，此场景通过真机验证
            return {'result': true};
          case mStopLoc:
            return {'result': true};
          default:
            return null;
        }
      });

      final err = await svc.uploadCurrentLocation();
      // 无回调 → 超时
      expect(err, isNotNull);
    }, skip: 'native→Dart 回调需集成测试验证');

    test('fails with SDK error code', () async {
      final svc = newService();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        switch (call.method) {
          case mAgreePrivacy:
            return {'result': true};
          case mSetOptions:
            return {'result': true};
          case mSeriesLoc:
            return {'result': true};
          case mStopLoc:
            return {'result': true};
          default:
            return null;
        }
      });

      final err = await svc.uploadCurrentLocation();
      expect(err, isNotNull);
    }, skip: 'native→Dart 回调需集成测试验证');
  });
}
