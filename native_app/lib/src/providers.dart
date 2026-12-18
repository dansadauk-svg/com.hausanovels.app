import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth/auth_controller.dart';
import 'auth/session_store.dart';
import 'network/api_client.dart';

final sessionStoreProvider = Provider<SessionStore>((ref) {
  const storage = FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true));
  return SessionStore(storage);
});

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(ref.watch(sessionStoreProvider)));

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.watch(apiClientProvider), ref.watch(sessionStoreProvider))..restore();
});

