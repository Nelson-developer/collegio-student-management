import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/app_user.dart';
import 'service/api_service.dart';

class AppState extends ChangeNotifier {
  final ApiService api = ApiService();
  ThemeMode themeMode = ThemeMode.light;
  AppUser? user;
  bool ready = false;

  Future<void> initialize() async {
    final p = await SharedPreferences.getInstance();
    themeMode = p.getBool('darkMode') == true
        ? ThemeMode.dark
        : ThemeMode.light;
    final t = p.getString('token');
    if (t != null) {
      api.token = t;
      try {
        user = await api.me();
      } catch (_) {
        await logout();
      }
    }
    ready = true;
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    themeMode = value ? ThemeMode.dark : ThemeMode.light;
    final p = await SharedPreferences.getInstance();
    await p.setBool('darkMode', value);
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    final (t, u) = await api.login(email, password);
    final p = await SharedPreferences.getInstance();
    await p.setString('token', t);
    user = u;
    notifyListeners();
  }

  Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('token');
    api.token = null;
    user = null;
    notifyListeners();
  }
}
