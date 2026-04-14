import 'package:dio/dio.dart';

class MockServerResult {
  const MockServerResult({required this.statusCode, required this.body});

  final int statusCode;
  final Map<String, dynamic> body;
}

class MockServer {
  static const demoUsername = 'demo';
  static const demoPassword = '123456';

  String _validAccessToken = 'access-token-live-0';
  String _validRefreshToken = 'refresh-token-live-0';
  int _refreshHits = 0;
  int _tokenVersion = 0;

  Future<MockServerResult> handle(RequestOptions options) async {
    await Future<void>.delayed(_mockDelayFor(options.path));

    final method = options.method.toUpperCase();
    final path = options.path;

    if (method == 'POST' && path == '/auth/login') {
      return _handleLogin(options.data);
    }
    if (method == 'POST' && path == '/auth/refresh') {
      return _handleRefresh(options.data);
    }
    if (method == 'POST' && path == '/auth/logout') {
      return _success(data: {'message': '已退出当前模拟会话'});
    }
    if (method == 'GET' && path == '/me') {
      return _handleCurrentUser(options.headers['Authorization'] as String?);
    }
    if (method == 'GET' && path == '/dashboard') {
      return _handleDashboard(options.headers['Authorization'] as String?);
    }

    return const MockServerResult(
      statusCode: 404,
      body: {'code': 404, 'message': '未实现的模拟接口', 'data': null},
    );
  }

  Duration _mockDelayFor(String path) {
    switch (path) {
      case '/auth/refresh':
        return const Duration(milliseconds: 800);
      case '/me':
      case '/dashboard':
        return const Duration(milliseconds: 220);
      default:
        return const Duration(milliseconds: 320);
    }
  }

  MockServerResult _handleLogin(dynamic payload) {
    final body = payload is Map<String, dynamic>
        ? payload
        : Map<String, dynamic>.from(payload as Map);
    final username = (body['username'] as String?)?.trim() ?? '';
    final password = body['password'] as String? ?? '';

    if (username != demoUsername || password != demoPassword) {
      return const MockServerResult(
        statusCode: 200,
        body: {
          'code': 40001,
          'message': '账号或密码错误，试试 demo / 123456',
          'data': null,
        },
      );
    }

    _tokenVersion++;
    _validAccessToken = 'access-token-live-$_tokenVersion';
    _validRefreshToken = 'refresh-token-live-$_tokenVersion';

    return MockServerResult(
      statusCode: 200,
      body: {
        'code': 200,
        'message': '登录成功',
        'data': {
          'accessToken': 'access-token-expired-bootstrap',
          'refreshToken': _validRefreshToken,
          'warmTip': '登录后的首个受保护请求会返回 401，用于演示自动刷新与重试',
          'user': {'id': 'u_flutter_001', 'name': 'CodeMonkey77', 'avatar': ''},
        },
      },
    );
  }

  MockServerResult _handleRefresh(dynamic payload) {
    final body = payload is Map<String, dynamic>
        ? payload
        : Map<String, dynamic>.from(payload as Map);
    final refreshToken = body['refreshToken'] as String? ?? '';

    if (refreshToken != _validRefreshToken) {
      return const MockServerResult(
        statusCode: 401,
        body: {'code': 401, 'message': 'refresh_token 已失效', 'data': null},
      );
    }

    _refreshHits++;
    _tokenVersion++;
    _validAccessToken = 'access-token-live-$_tokenVersion';
    _validRefreshToken = 'refresh-token-live-$_tokenVersion';

    return MockServerResult(
      statusCode: 200,
      body: {
        'code': 200,
        'message': '刷新成功',
        'data': {
          'accessToken': _validAccessToken,
          'refreshToken': _validRefreshToken,
        },
      },
    );
  }

  MockServerResult _handleCurrentUser(String? authorizationHeader) {
    if (!_isAuthorized(authorizationHeader)) {
      return _unauthorized();
    }

    return MockServerResult(
      statusCode: 200,
      body: {
        'code': 200,
        'message': '获取用户成功',
        'data': {'id': 'u_flutter_001', 'name': 'CodeMonkey77', 'avatar': ''},
      },
    );
  }

  MockServerResult _handleDashboard(String? authorizationHeader) {
    if (!_isAuthorized(authorizationHeader)) {
      return _unauthorized();
    }

    return MockServerResult(
      statusCode: 200,
      body: {
        'code': 200,
        'message': '获取首页数据成功',
        'data': {
          'pendingApprovals': 3,
          'unreadMessages': 12,
          'refreshHits': _refreshHits,
          'tokenState': '两个并发请求只触发了 $_refreshHits 次 refresh',
          'note': '首页同时请求 /me 与 /dashboard，401 后共用同一个刷新 Future',
          'lastUpdatedAt': DateTime.now().toIso8601String(),
        },
      },
    );
  }

  bool _isAuthorized(String? authorizationHeader) {
    final token = authorizationHeader?.replaceFirst('Bearer ', '');
    return token != null && token == _validAccessToken;
  }

  MockServerResult _unauthorized() {
    return const MockServerResult(
      statusCode: 401,
      body: {'code': 401, 'message': 'access_token 已过期，请刷新后重试', 'data': null},
    );
  }

  MockServerResult _success({required Map<String, dynamic> data}) {
    return MockServerResult(
      statusCode: 200,
      body: {'code': 200, 'message': 'success', 'data': data},
    );
  }
}
