import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileController extends ChangeNotifier {
  ProfileController._();

  static final ProfileController instance = ProfileController._();

  static const String _nameKey = 'profile_name';
  static const String _emailKey = 'profile_email';
  static const String _tokenKey = 'profile_token';
  static const String _phoneKey = 'profile_phone';
  static const String _outageGroupsKey = 'profile_outage_groups';

  File? _avatar;
  String? _avatarUrl;
  String _name = '';
  String _phone = '';
  String _email = '';
  List<String> _outageGroups = [];
  String? _token;

  File? get avatar => _avatar;
  String? get avatarUrl => _avatarUrl;
  String get name => _name;
  String get phone => _phone;
  String get email => _email;
  List<String> get outageGroups => List.unmodifiable(_outageGroups);
  String? get token => _token;

  Future<void> restoreProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedName = prefs.getString(_nameKey);
      final savedEmail = prefs.getString(_emailKey);
      final savedToken = prefs.getString(_tokenKey);
      final savedPhone = prefs.getString(_phoneKey);
      final savedGroups = prefs.getStringList(_outageGroupsKey);

      if (savedEmail != null && savedEmail.isNotEmpty) {
        _email = savedEmail;
      }

      if (savedToken != null && savedToken.isNotEmpty) {
        _token = savedToken;
      }

      if (savedPhone != null && savedPhone.isNotEmpty) {
        _phone = savedPhone;
      }

      if (savedGroups != null && savedGroups.isNotEmpty) {
        _outageGroups = List<String>.from(savedGroups);
      }

      if ((savedName != null && savedName.isNotEmpty) ||
          (savedEmail != null && savedEmail.isNotEmpty) ||
          (savedToken != null && savedToken.isNotEmpty) ||
          (savedPhone != null && savedPhone.isNotEmpty) ||
          (savedGroups != null && savedGroups.isNotEmpty)) {
        if (savedName != null) _name = savedName;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Profile restore error: $e');
    }
  }

  Future<void> _saveName(String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_nameKey, value);
    } catch (e) {
      debugPrint('Name save error: $e');
    }
  }

  Future<void> _saveEmail(String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_emailKey, value);
    } catch (e) {
      debugPrint('Email save error: $e');
    }
  }

  void setAvatar(File? value) {
    if (_avatar?.path == value?.path) return;
    _avatar = value;
    notifyListeners();
  }

  void setAvatarUrl(String? value) {
    if (_avatarUrl == value) return;
    _avatarUrl = value;
    notifyListeners();
  }

  void setName(String value) {
    if (_name == value) return;
    _name = value;
    notifyListeners();
    unawaited(_saveName(value));
  }

  Future<void> _saveToken(String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, value);
    } catch (e) {
      debugPrint('Token save error: $e');
    }
  }

  void setToken(String value) {
    if (_token == value) return;
    _token = value;
    notifyListeners();
    unawaited(_saveToken(value));
  }

  Future<void> _savePhone(String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_phoneKey, value);
    } catch (e) {
      debugPrint('Phone save error: $e');
    }
  }

  void setPhone(String value) {
    if (_phone == value) return;
    _phone = value;
    notifyListeners();
    unawaited(_savePhone(value));
  }

  void setEmail(String value) {
    if (_email == value) return;
    _email = value;
    notifyListeners();
    unawaited(_saveEmail(value));
  }

  Future<void> _saveOutageGroups(List<String> value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_outageGroupsKey, value);
    } catch (e) {
      debugPrint('Outage groups save error: $e');
    }
  }

  void setOutageGroups(List<String> value) {
    if (listEquals(_outageGroups, value)) return;
    _outageGroups = List<String>.from(value);
    notifyListeners();
    unawaited(_saveOutageGroups(_outageGroups));
  }

  Future<void> clear() async {
    _avatar = null;
    _avatarUrl = null;
    _name = '';
    _token = null;
    _phone = '';
    _email = '';
    _outageGroups = [];
    notifyListeners();
    await _clearSavedProfile();
  }

  Future<void> _clearSavedProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_nameKey);
      await prefs.remove(_emailKey);
      await prefs.remove(_tokenKey);
      await prefs.remove(_phoneKey);
      await prefs.remove(_outageGroupsKey);
    } catch (e) {
      debugPrint('Profile clear error: $e');
    }
  }
}
