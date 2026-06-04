import 'package:homecare/services/background_task.dart' as bg;

class LocationService {
  LocationService(dynamic _);

  Future<bool> requestPermissions() async => true;

  Future<String?> uploadCurrentLocation() => bg.uploadCurrentLocation();
}
