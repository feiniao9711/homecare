import 'package:flutter/material.dart';
import 'package:homecare/services/api_service.dart';
import 'package:homecare/models/group.dart';
import 'package:homecare/models/member.dart';
import 'package:homecare/config/api.dart';

class GroupProvider extends ChangeNotifier {
  final ApiService _api;
  List<Group> _groups = [];
  List<Member> _members = [];
  bool _loading = false;
  String? _error;

  GroupProvider(this._api);

  List<Group> get groups => _groups;
  List<Member> get members => _members;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadMyGroups() async {
    _loading = true;
    notifyListeners();
    try {
      final res = await _api.get('${ApiConfig.groups}/my');
      _groups = (res['data'] as List).map((e) => Group.fromJson(e)).toList();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> joinGroup(String groupName, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _api.post('${ApiConfig.groups}/join', {
        'group_name': groupName,
        'password': password,
      });
      await loadMyGroups();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadMembers(String groupId) async {
    _loading = true;
    notifyListeners();
    try {
      final res = await _api.get('${ApiConfig.groups}/$groupId/members');
      _members = (res['data'] as List).map((e) => Member.fromJson(e)).toList();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
