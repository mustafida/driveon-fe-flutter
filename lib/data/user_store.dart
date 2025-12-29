// lib/data/user_store.dart
import 'package:flutter/foundation.dart';

import '../utils/api_client.dart';

class AppUser {
  final int id;
  final String firstName;
  final String lastName;
  final String email;

  const AppUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: (json['id'] as num).toInt(),
      firstName: (json['first_name'] ?? '').toString(),
      lastName: (json['last_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
    );
  }
}

class UserStore extends ChangeNotifier {
  UserStore._();
  static final UserStore instance = UserStore._();

  AppUser? _user;
  String? _token;
  bool _loading = false;
  String? _error;

  AppUser? get user => _user;
  String? get token => _token;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> init() async {
    _token = await ApiClient.instance.getToken();
    if (isLoggedIn) {
      await fetchProfile(silent: true);
    }
  }

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final json = await ApiClient.instance.post(
        '/api/users/register',
        body: {
          'first_name': firstName,
          'last_name': lastName,
          'email': email,
          'password': password,
        },
      );

      final map = Map<String, dynamic>.from(json as Map);
      final token = (map['token'] ?? '').toString();
      if (token.isEmpty) throw ApiException('Token tidak ditemukan dari server');

      await ApiClient.instance.setToken(token);
      _token = token;

      final userJson = Map<String, dynamic>.from(map['user'] ?? {});
      _user = AppUser.fromJson(userJson);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final json = await ApiClient.instance.post(
        '/api/users/login',
        body: {'email': email, 'password': password},
      );

      final map = Map<String, dynamic>.from(json as Map);
      final token = (map['token'] ?? '').toString();
      if (token.isEmpty) throw ApiException('Token tidak ditemukan dari server');

      await ApiClient.instance.setToken(token);
      _token = token;

      final userJson = Map<String, dynamic>.from(map['user'] ?? {});
      _user = AppUser.fromJson(userJson);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchProfile({bool silent = false}) async {
    if (!silent) {
      _loading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final json = await ApiClient.instance.get('/api/users/me', auth: true);
      _user = AppUser.fromJson(Map<String, dynamic>.from(json as Map));
    } catch (e) {
      _error = e.toString();
      // kalau token invalid, auto logout biar ga nyangkut
      await logout();
    } finally {
      if (!silent) {
        _loading = false;
        notifyListeners();
      } else {
        notifyListeners();
      }
    }
  }

  Future<void> logout() async {
    _user = null;
    _token = null;
    await ApiClient.instance.setToken(null);
    notifyListeners();
  }
}
