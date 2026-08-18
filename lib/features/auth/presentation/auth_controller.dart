import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// A simple state class for our simulated authentication
class AuthState {
  final bool isAuthenticated;
  final String? errorMessage;

  AuthState({this.isAuthenticated = false, this.errorMessage});
}

// Modern Riverpod Notifier for Auth State
class AuthController extends AsyncNotifier<AuthState> {
  @override
  FutureOr<AuthState> build() {
    return AuthState(); // Initial state: not authenticated
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    
    // Instant login for simulation

    if (email.isEmpty || password.isEmpty) {
      state = AsyncValue.data(AuthState(errorMessage: 'Username dan kata sandi wajib diisi'));
      return;
    }

    if (email == 'admin' && password == 'password') {
      state = AsyncValue.data(AuthState(isAuthenticated: true));
    } else {
      state = AsyncValue.data(AuthState(errorMessage: 'Kredensial tidak valid'));
    }
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthState>(() {
  return AuthController();
});
