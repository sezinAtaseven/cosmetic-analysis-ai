/// Riverpod kimlik doğrulama state provider'ları.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

/// Kullanıcı oturum durumu.
enum AuthState { initial, loading, authenticated, unauthenticated, error }

/// Auth durumu notifier'ı.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState.initial);

  String? errorMessage;

  Future<void> checkAuth() async {
    state = AuthState.loading;
    final isLoggedIn = await AuthService.isLoggedIn();
    state = isLoggedIn ? AuthState.authenticated : AuthState.unauthenticated;
  }

  Future<bool> login(String email, String password) async {
    state = AuthState.loading;
    try {
      await ApiService.login(email, password);
      state = AuthState.authenticated;
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
      state = AuthState.error;
      return false;
    }
  }

  Future<bool> register(String email, String password, {String? phone}) async {
    state = AuthState.loading;
    try {
      await ApiService.register(email, password, phone: phone);
      state = AuthState.authenticated;
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
      state = AuthState.error;
      return false;
    }
  }

  Future<void> logout() async {
    await AuthService.clearToken();
    state = AuthState.unauthenticated;
  }
}

/// Auth provider.
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

/// Kullanıcı profili provider.
final userProfileProvider = FutureProvider<UserModel?>((ref) async {
  final authState = ref.watch(authProvider);
  if (authState != AuthState.authenticated) return null;
  try {
    return await ApiService.getProfile();
  } catch (e) {
    return null;
  }
});
