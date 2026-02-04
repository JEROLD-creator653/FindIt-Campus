import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import '../services/api_client.dart';

class AuthRepository {
  AuthRepository(this._dio);

  final Dio _dio;

  Future<(String token, User user)> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final response = await _dio.post('/auth/login', data: {
      'email': normalizedEmail,
      'password': password,
    });

    final data = response.data as Map<String, dynamic>;
    return (
      data['token'] as String,
      User.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<(String token, User user)> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedPhone = phone.trim();
    final response = await _dio.post('/auth/register', data: {
      'name': name,
      'email': normalizedEmail,
      'phone': normalizedPhone,
      'password': password,
    });

    final data = response.data as Map<String, dynamic>;
    return (
      data['token'] as String,
      User.fromJson(data['user'] as Map<String, dynamic>),
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.read(dioProvider));
});
