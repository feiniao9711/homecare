import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:homecare/services/api_service.dart';
import 'package:homecare/services/auth_service.dart';
import 'package:homecare/services/location_service.dart';
import 'package:homecare/services/background_task.dart';
import 'package:homecare/providers/auth_provider.dart';
import 'package:homecare/providers/group_provider.dart';
import 'package:homecare/providers/location_provider.dart';
import 'package:homecare/screens/login_screen.dart';
import 'package:homecare/screens/home_screen.dart';
import 'package:homecare/config/theme.dart';
import 'package:homecare/config/api.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HomeCareApp());
}

class HomeCareApp extends StatefulWidget {
  const HomeCareApp({super.key});

  @override
  State<HomeCareApp> createState() => _HomeCareAppState();
}

class _HomeCareAppState extends State<HomeCareApp> {
  final ApiService _api = ApiService();
  final AuthService _auth = AuthService();
  late final LocationService _location;
  bool _loading = true;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _location = LocationService(_api);
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final loggedIn = await _auth.isLoggedIn();
    if (loggedIn) {
      final token = await _auth.getToken();
      _api.setToken(token);
      setState(() { _loggedIn = true; _loading = false; });
      _startBackgroundServices();
    } else {
      setState(() { _loggedIn = false; _loading = false; });
    }
  }

  Future<void> _startBackgroundServices() async {
    // 鸿蒙上 flutter_background_service 和 workmanager 会导致闪退，跳过
    if (ApiConfig.isHarmonyOS) {
      _location.uploadCurrentLocation();
      return;
    }
    // Android：启动后台定位服务
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await _location.requestPermissions();
        await startBackgroundLocation();
      } catch (_) {}
      _location.uploadCurrentLocation();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(_api, _auth)),
        ChangeNotifierProvider(create: (_) => GroupProvider(_api)),
        ChangeNotifierProvider(create: (_) => LocationProvider(_api)),
      ],
      child: MaterialApp(
        title: 'homecare',
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: _loading
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : _loggedIn
                ? HomeScreen(locationService: _location)
                : const LoginScreen(),
      ),
    );
  }
}
