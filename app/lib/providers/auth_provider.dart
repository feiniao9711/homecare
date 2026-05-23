import 'package:flutter/material.dart';
import 'package:homecare/services/api_service.dart';
import 'package:homecare/services/auth_service.dart';
import 'package:homecare/config/api.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api;
  final AuthService _auth;
  bool _loading = false;
  String? _error;
  String _phone = '';

  AuthProvider(this._api, this._auth);

  bool get loading => _loading;
  String? get error => _error;
  String get phone => _phone;

  Future<bool> register(String phone, String uniqueName) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _api.post('${ApiConfig.auth}/register', {
        'phone': phone,
        'unique_name': uniqueName,
      });
      final data = res['data'];
      _api.setToken(data['token']);
      await _auth.saveLogin(
        data['token'],
        data['user']['id'],
        data['user']['phone'],
        data['user']['unique_name'],
      );
      _loading = false;
      notifyListeners();
      return true;
    } on Exception catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String phone, String code) async {
    _loading = true;
    _error = null;
    _phone = phone;
    notifyListeners();

    try {
      final res = await _api.post('${ApiConfig.auth}/login', {
        'phone': phone,
        'code': code,
      });
      final data = res['data'];
      if (data['need_register'] == true) {
        _loading = false;
        notifyListeners();
        return false; // need register
      }
      _api.setToken(data['token']);
      await _auth.saveLogin(
        data['token'],
        data['user']['id'],
        data['user']['phone'],
        data['user']['unique_name'],
      );
      _loading = false;
      notifyListeners();
      return true;
    } on Exception catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> sendCode(String phone) async {
    try {
      await _api.post('${ApiConfig.auth}/send-code', {'phone': phone});
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _auth.logout();
    _api.setToken(null);
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
