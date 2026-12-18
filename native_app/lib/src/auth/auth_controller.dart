import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import 'session_store.dart';
import 'user_session.dart';

enum AuthStatus { checking, guest, authenticated }

class AuthState {
  const AuthState({required this.status, this.user, this.busy = false, this.error});
  const AuthState.checking() : this(status: AuthStatus.checking);
  final AuthStatus status;
  final UserSession? user;
  final bool busy;
  final String? error;

  AuthState copyWith({AuthStatus? status, UserSession? user, bool? busy, String? error, bool clearError = false}) => AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        busy: busy ?? this.busy,
        error: clearError ? null : error ?? this.error,
      );
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._api, this._store) : super(const AuthState.checking());
  final ApiClient _api;
  final SessionStore _store;

  Future<void> restore() async {
    try {
      final token = await _store.readToken();
      if (token == null || token.isEmpty) {
        state = const AuthState(status: AuthStatus.guest);
        return;
      }
      final response = await _api.dio.get<Map<String, dynamic>>('/auth/me');
      state = AuthState(status: AuthStatus.authenticated, user: UserSession.fromJson(response.data!['user'] as Map<String, dynamic>));
    } catch (_) {
      try {
        await _store.clear();
      } catch (_) {
        // A broken vendor keystore must not prevent the app from opening.
      }
      state = const AuthState(status: AuthStatus.guest);
    }
  }

  Future<bool> signIn(String identifier, String credential) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final response = await _api.dio.post<Map<String, dynamic>>('/auth/login', data: {'identifier': identifier.trim(), 'credential': credential});
      final data = response.data!;
      await _store.saveToken(data['token'] as String);
      state = AuthState(status: AuthStatus.authenticated, user: UserSession.fromJson(data['user'] as Map<String, dynamic>));
      return true;
    } catch (error) {
      state = state.copyWith(busy: false, error: _api.messageFrom(error));
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      await _api.dio.delete<void>('/auth/logout');
    } catch (_) {
      // Local sign-out must still succeed when offline.
    }
    try {
      await _store.clear();
    } catch (_) {
      // The server token was already revoked; keep local sign-out usable.
    }
    state = const AuthState(status: AuthStatus.guest);
  }
}

