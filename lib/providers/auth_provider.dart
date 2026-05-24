import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_account.dart';

const _kUsersKey = 'shop_registered_users';
const _kCurrentUserEmailKey = 'shop_current_user_email';

/// Local-only auth for demo. Do not store plaintext passwords in production.
class AuthProvider extends ChangeNotifier {
  AuthProvider();

  final Map<String, UserAccount> _users = {};
  String? _currentEmail;

  String? get currentUserEmail => _currentEmail;

  UserAccount? get currentUser =>
      _currentEmail == null ? null : _users[_currentEmail];

  bool get isLoggedIn => currentUser != null;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kUsersKey);
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      for (final e in list) {
        final u = UserAccount.fromJson(Map<String, dynamic>.from(e as Map));
        _users[u.email.toLowerCase()] = u;
      }
    }
    _currentEmail = prefs.getString(_kCurrentUserEmailKey);
    if (_currentEmail != null) {
      _currentEmail = _currentEmail!.toLowerCase();
      if (!_users.containsKey(_currentEmail)) {
        _currentEmail = null;
        await prefs.remove(_kCurrentUserEmailKey);
      }
    }
    notifyListeners();
  }

  Future<void> _persistUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _users.values.map((u) => u.toJson()).toList();
    await prefs.setString(_kUsersKey, jsonEncode(list));
  }

  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (_currentEmail == null) {
      await prefs.remove(_kCurrentUserEmailKey);
    } else {
      await prefs.setString(_kCurrentUserEmailKey, _currentEmail!);
    }
  }

  String? validateLogin(String email, String password) {
    final key = email.trim().toLowerCase();
    final u = _users[key];
    if (u == null) return 'No account found for this email.';
    if (u.password != password) return 'Incorrect password.';
    return null;
  }

  Future<String?> login(String email, String password) async {
    final err = validateLogin(email, password);
    if (err != null) return err;
    _currentEmail = email.trim().toLowerCase();
    await _persistSession();
    notifyListeners();
    return null;
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final key = email.trim().toLowerCase();
    if (key.isEmpty) return 'Email is required.';
    if (password.length < 6) return 'Password must be at least 6 characters.';
    if (_users.containsKey(key)) return 'An account already exists for this email.';
    _users[key] = UserAccount(email: key, name: name.trim(), password: password);
    await _persistUsers();
    _currentEmail = key;
    await _persistSession();
    notifyListeners();
    return null;
  }

  /// Demo reset: sets password to a known value for existing accounts.
  /// Returns null on success, or an error message.
  Future<String?> forgotPassword(String email) async {
    final key = email.trim().toLowerCase();
    final u = _users[key];
    if (u == null) return 'No account found for this email.';
    u.password = 'Reset123!';
    await _persistUsers();
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _currentEmail = null;
    await _persistSession();
    notifyListeners();
  }
}
