import 'package:dio/dio.dart';

import '../models/session_tokens.dart';
import '../core/network/api_response.dart';

class TokenManager {
  String? _accessToken;
  String? _refreshToken;
  Future<String?>? _refreshingFuture;
  Dio? _refreshDio;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;

  void attachRefreshDio(Dio dio) {
    _refreshDio = dio;
  }

  void saveTokens(SessionTokens tokens) {
    _accessToken = tokens.accessToken;
    _refreshToken = tokens.refreshToken;
  }

  Future<String?> refreshAccessToken() async {
    if (_refreshingFuture != null) {
      return _refreshingFuture;
    }

    final refreshDio = _refreshDio;
    final refreshToken = _refreshToken;
    if (refreshDio == null || refreshToken == null || refreshToken.isEmpty) {
      return null;
    }

    _refreshingFuture = _doRefresh(
      refreshDio: refreshDio,
      refreshToken: refreshToken,
    );

    try {
      return await _refreshingFuture;
    } finally {
      _refreshingFuture = null;
    }
  }

  Future<String?> _doRefresh({
    required Dio refreshDio,
    required String refreshToken,
  }) async {
    try {
      final response = await refreshDio.post<dynamic>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final raw = response.data;
      if (raw is! Map<String, dynamic>) {
        logout();
        return null;
      }

      final parsed = ApiResponse<SessionTokens>.fromJson(
        raw,
        (json) => SessionTokens.fromJson(json as Map<String, dynamic>),
      );

      if (!parsed.isSuccess || parsed.data == null) {
        logout();
        return null;
      }

      saveTokens(parsed.data as SessionTokens);
      return _accessToken;
    } catch (_) {
      logout();
      return null;
    }
  }

  void logout() {
    _accessToken = null;
    _refreshToken = null;
    _refreshingFuture = null;
  }
}
