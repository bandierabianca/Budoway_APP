import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum AuthStatus { guest, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final String? userName;
  final String? accessToken;
  final String? refreshToken;

  const AuthState({
    this.status = AuthStatus.unauthenticated,
    this.userName,
    this.accessToken,
    this.refreshToken,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? userName,
    String? accessToken,
    String? refreshToken,
  }) {
    return AuthState(
      status: status ?? this.status,
      userName: userName ?? this.userName,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
    );
  }
}

final FlutterSecureStorage secureStorage = const FlutterSecureStorage(
  aOptions: AndroidOptions(encryptedSharedPreferences: true),
  iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
);

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  final FlutterSecureStorage _secureStorage = secureStorage;

  Future<void> login({
    required String name,
    required String accessToken,
    required String refreshToken,
  }) async {
    await _secureStorage.write(key: 'access_token', value: accessToken);
    await _secureStorage.write(key: 'refresh_token', value: refreshToken);

    state = state.copyWith(status: AuthStatus.authenticated, userName: name);
  }

  Future<void> logout() async {
    await _secureStorage.delete(key: 'access_token');
    await _secureStorage.delete(key: 'refresh_token');

    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void loginAsGuest() {
    state = state.copyWith(
      status: AuthStatus.guest,
      userName: "Guest",
      accessToken: null,
    );
  }

  Future<void> checkAuthStatus() async {
    final accessToken = await _secureStorage.read(key: 'access_token');
    final refreshToken = await _secureStorage.read(key: 'refresh_token');

    if (accessToken != null && refreshToken != null) {
      state = state.copyWith(
        status: AuthStatus.authenticated,
        userName: 'User', // Puoi personalizzare il nome utente
      );
    } else {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
