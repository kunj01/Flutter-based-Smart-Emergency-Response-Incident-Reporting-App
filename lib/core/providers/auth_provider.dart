import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

class AuthProvider extends ChangeNotifier {
  AppUser? _currentUser;
  bool _isLoading = false;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isLoading => _isLoading;

  // Demo accounts
  static const List<Map<String, String>> _accounts = [
    {
      'name': 'Admin User',
      'email': 'admin@emergency.com',
      'password': 'Admin@123',
      'role': 'admin',
    },
    {
      'name': 'Field Reporter',
      'email': 'user@emergency.com',
      'password': 'User@123',
      'role': 'user',
    },
  ];

  AuthProvider() {
    _loadSession();
  }

  Future<void> _loadSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('session_email');
      if (email != null) {
        for (final a in _accounts) {
          if (a['email'] == email) {
            _currentUser = AppUser(
              name: a['name']!,
              email: a['email']!,
              role: a['role']!,
            );
            break;
          }
        }
      }
    } catch (e) {
      debugPrint('Session load error: $e');
    }
    notifyListeners();
  }

  /// Returns null on success, or an error message string on failure.
  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 900));

    Map<String, String>? matched;
    for (final a in _accounts) {
      if (a['email']!.toLowerCase() == email.trim().toLowerCase() &&
          a['password'] == password) {
        matched = a;
        break;
      }
    }

    if (matched == null) {
      _isLoading = false;
      notifyListeners();
      return 'Invalid email or password';
    }

    _currentUser = AppUser(
      name: matched['name']!,
      email: matched['email']!,
      role: matched['role']!,
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('session_email', matched['email']!);
      // Sync admin flag for legacy screens
      await prefs.setBool('is_admin', matched['role'] == 'admin');
    } catch (_) {}

    _isLoading = false;
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _currentUser = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('session_email');
      await prefs.remove('is_admin');
    } catch (_) {}
    notifyListeners();
  }
}
