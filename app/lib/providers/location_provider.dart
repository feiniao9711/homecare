import 'package:flutter/material.dart';
import 'package:homecare/services/api_service.dart';
import 'package:homecare/models/location.dart';
import 'package:homecare/config/api.dart';

class LocationProvider extends ChangeNotifier {
  final ApiService _api;
  LocationPoint? _latest;
  List<LocationPoint> _track = [];
  bool _loading = false;

  LocationProvider(this._api);

  LocationPoint? get latest => _latest;
  List<LocationPoint> get track => _track;
  bool get loading => _loading;

  Future<void> loadLatest(int userId) async {
    _latest = null;
    _loading = true;
    notifyListeners();
    try {
      final res = await _api.get('${ApiConfig.locations}/$userId');
      if (res['data'] != null) {
        _latest = LocationPoint.fromJson(res['data']);
      }
    } catch (_) {}
    _loading = false;
    notifyListeners();
  }

  Future<void> loadTrack(int userId) async {
    _track = [];
    _loading = true;
    notifyListeners();
    try {
      final res = await _api.get('${ApiConfig.locations}/$userId/track');
      _track = (res['data'] as List).map((e) => LocationPoint.fromJson(e)).toList();
    } catch (_) {}
    _loading = false;
    notifyListeners();
  }
}
