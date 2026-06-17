import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/entities/user.dart';

class AuthState {
  final AuraUser? user;
  final bool initialized;
  const AuthState({this.user, this.initialized = false});
  bool get isLoggedIn => user != null;
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref)..init();
});

class AuthController extends StateNotifier<AuthState> {
  final Ref _ref;
  AuthController(this._ref) : super(const AuthState());

  Future<void> init() async {
    final user = await _ref.read(authRepositoryProvider).currentUser();
    state = AuthState(user: user, initialized: true);
  }

  Future<void> login(String email, String password) async {
    final user = await _ref.read(authRepositoryProvider).login(email, password);
    state = AuthState(user: user, initialized: true);
  }

  Future<void> register(String name, String email, String password) async {
    final user =
        await _ref.read(authRepositoryProvider).register(name, email, password);
    state = AuthState(user: user, initialized: true);
  }

  Future<void> logout() async {
    await _ref.read(authRepositoryProvider).logout();
    state = const AuthState(user: null, initialized: true);
  }
}
