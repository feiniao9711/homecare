import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:homecare/services/api_service.dart';
import 'package:homecare/config/api.dart';

class LocationService {
  final ApiService _api;
  Timer? _timer;

  LocationService(this._api);

  Future<Position?> getCurrentPosition() async {
    try {
      final hasPermission = await Geolocator.checkPermission();
      if (hasPermission == LocationPermission.denied ||
          hasPermission == LocationPermission.deniedForever) {
        await Geolocator.requestPermission();
      }
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
    } catch (e) {
      return null;
    }
  }

  void startBackgroundUpload() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 5), (_) async {
      final pos = await getCurrentPosition();
      if (pos != null) {
        try {
          await _api.post(ApiConfig.locations + '/upload', {
            'latitude': pos.latitude,
            'longitude': pos.longitude,
          });
        } catch (_) {}
      }
    });
    // 立即上传一次
    getCurrentPosition().then((pos) {
      if (pos != null) {
        _api.post(ApiConfig.locations + '/upload', {
          'latitude': pos.latitude,
          'longitude': pos.longitude,
        });
      }
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
