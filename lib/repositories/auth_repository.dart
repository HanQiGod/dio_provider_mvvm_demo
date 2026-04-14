import '../core/network/http_manager.dart';
import '../models/login_session.dart';
import '../models/user.dart';
import '../services/token_manager.dart';

class AuthRepository {
  AuthRepository({
    required HttpManager httpManager,
    required TokenManager tokenManager,
  }) : _httpManager = httpManager,
       _tokenManager = tokenManager;

  final HttpManager _httpManager;
  final TokenManager _tokenManager;

  Future<User> login({
    required String username,
    required String password,
  }) async {
    final session = await _httpManager.post<LoginSession>(
      '/auth/login',
      data: {'username': username, 'password': password},
      fromJson: (json) => LoginSession.fromJson(json as Map<String, dynamic>),
    );

    _tokenManager.saveTokens(session.tokens);
    return session.user;
  }

  Future<void> logout() async {
    try {
      await _httpManager.postVoid('/auth/logout');
    } finally {
      _tokenManager.logout();
    }
  }
}
