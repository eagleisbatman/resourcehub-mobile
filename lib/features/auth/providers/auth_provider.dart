import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/api/api_client.dart';
import '../../../core/storage/auth_storage.dart';

class AuthState {
  final bool isAuthenticated;
  final String? userId;
  final String? email;
  final String? name;
  final String? role;

  AuthState({
    this.isAuthenticated = false,
    this.userId,
    this.email,
    this.name,
    this.role,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    String? userId,
    String? email,
    String? name,
    String? role,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      userId: userId ?? this.userId,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _apiClient;
  final AuthStorage _authStorage;
  final GoogleSignIn _googleSignIn;

  AuthNotifier(this._apiClient, this._authStorage)
      : _googleSignIn = GoogleSignIn(),
        super(AuthState()) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final token = await _authStorage.getAccessToken();
    if (token != null) {
      try {
        final response = await _apiClient.get('/api/auth/me');
        final user = response.data['data'];
        state = AuthState(
          isAuthenticated: true,
          userId: user['id'],
          email: user['email'],
          name: user['name'],
          role: user['role'],
        );
      } catch (e) {
        await _authStorage.clearTokens();
      }
    }
  }

  Future<void> signIn() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) return;

      final response = await _apiClient.post('/api/auth/google', data: {
        'idToken': idToken,
      });

      final data = response.data['data'];
      await _authStorage.saveTokens(
        data['accessToken'],
        data['refreshToken'],
      );

      final user = data['user'];
      state = AuthState(
        isAuthenticated: true,
        userId: user['id'],
        email: user['email'],
        name: user['name'],
        role: user['role'],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _authStorage.clearTokens();
    state = AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final authStorage = ref.watch(authStorageProvider);
  return AuthNotifier(apiClient, authStorage);
});

