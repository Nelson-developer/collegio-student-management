import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/user_model.dart';
import '../models/app_user.dart';

class ApiService {
  static String get baseUrl {
    const configuredUrl = String.fromEnvironment('API_BASE_URL');
    if (configuredUrl.isNotEmpty) {
      return configuredUrl;
    }
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return 'http://localhost:3000';
    }
    return 'http://10.0.2.2:3000';
  }

  String? token;
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };
  dynamic _decode(http.Response r) {
    final data = r.body.isEmpty ? {} : jsonDecode(r.body);
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw Exception(
        data is Map
            ? (data['error'] ?? 'Request failed (${r.statusCode})')
            : 'Request failed (${r.statusCode})',
      );
    }
    return data;
  }

  Future<T> _request<T>(
    Future<http.Response> Function() send,
    T Function(dynamic) parse,
  ) async {
    try {
      final r = await send().timeout(const Duration(seconds: 15));
      return parse(_decode(r));
    } on TimeoutException {
      throw Exception(
        'The API is taking too long to respond. Check that the backend is running.',
      );
    } on SocketException {
      throw Exception(
        'Cannot reach the API. Check that the backend is running and that the device can access it.',
      );
    } on http.ClientException {
      throw Exception(
        'Cannot reach the API. Check that the backend is running.',
      );
    } on FormatException {
      throw Exception('The API returned an invalid response.');
    }
  }

  Future<(String, AppUser)> login(String email, String password) async {
    final data = await _request(
      () => http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _headers,
        body: jsonEncode({'email': email, 'password': password}),
      ),
      (d) => d,
    );
    token = data['token'];
    return (token!, AppUser.fromJson(data['user']));
  }

  Future<AppUser> me() async => _request(
    () => http.get(Uri.parse('$baseUrl/auth/me'), headers: _headers),
    (d) => AppUser.fromJson(d),
  );
  Future<void> changePassword(String current, String next) async => _request(
    () => http.post(
      Uri.parse('$baseUrl/auth/change-password'),
      headers: _headers,
      body: jsonEncode({'currentPassword': current, 'newPassword': next}),
    ),
    (d) {},
  );
  Future<void> createStaff(String name, String email, String password) async =>
      _request(
        () => http.post(
          Uri.parse('$baseUrl/staff'),
          headers: _headers,
          body: jsonEncode({
            'name': name,
            'email': email,
            'password': password,
          }),
        ),
        (d) {},
      );

  Future<List<UserModel>> getUsers() async => _request(
    () => http.get(Uri.parse('$baseUrl/students'), headers: _headers),
    (d) => (d as List).map((e) => UserModel.fromJson(e)).toList(),
  );
  Future<void> createUser(UserModel u) async => _request(
    () => http.post(
      Uri.parse('$baseUrl/students'),
      headers: _headers,
      body: jsonEncode(u.toJson()),
    ),
    (d) {},
  );
  Future<void> updateUser(UserModel u) async => _request(
    () => http.put(
      Uri.parse('$baseUrl/students/${u.id}'),
      headers: _headers,
      body: jsonEncode(u.toJson()),
    ),
    (d) {},
  );
  Future<void> patchUser(int id, Map<String, dynamic> updates) async =>
      _request(
        () => http.patch(
          Uri.parse('$baseUrl/students/$id'),
          headers: _headers,
          body: jsonEncode(updates),
        ),
        (d) {},
      );
  Future<void> deleteUser(int id) async => _request(
    () => http.delete(Uri.parse('$baseUrl/students/$id'), headers: _headers),
    (d) {},
  );
}
