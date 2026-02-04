import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import '../services/secure_storage_service.dart';
import '../services/api_client.dart';
import 'auth_repository.dart';

enum AuthStatus { checking, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.errorMessage,
    this.isLoading = false,
  });

  final AuthStatus status;
  final User? user;
  final String? errorMessage;
  final bool isLoading;

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? errorMessage,
    bool? isLoading,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository, this._storage)
      : super(const AuthState(status: AuthStatus.checking));

  final AuthRepository _repository;
  final SecureStorageService _storage;

  Future<void> initialize() async {
    final token = await _storage.readToken();
    if (token != null && token.isNotEmpty) {
      state = state.copyWith(status: AuthStatus.authenticated);
    } else {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final result = await _repository.login(email: email, password: password);
      await _storage.writeToken(result.$1);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: result.$2,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Invalid credentials. Please try again.',
      );
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final result = await _repository.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
      await _storage.writeToken(result.$1);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: result.$2,
        isLoading: false,
      );
    } catch (error) {
      String errorMsg = 'Unable to register. Please check your details.';
      if (error.toString().contains('409') || error.toString().contains('already registered')) {
        errorMsg = 'Email already registered. Please login instead.';
      } else if (error.toString().contains('400') || error.toString().contains('Missing required')) {
        errorMsg = 'Please fill in all required fields.';
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: errorMsg,
      );
    }
  }

  Future<void> logout() async {
    await _storage.deleteToken();
    state = state.copyWith(status: AuthStatus.unauthenticated, user: null);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(
    ref.read(authRepositoryProvider),
    ref.read(secureStorageProvider),
  );
});
