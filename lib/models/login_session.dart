import 'session_tokens.dart';
import 'user.dart';

class LoginSession {
  LoginSession({
    required this.user,
    required this.tokens,
    required this.warmTip,
  });

  final User user;
  final SessionTokens tokens;
  final String warmTip;

  factory LoginSession.fromJson(Map<String, dynamic> json) {
    return LoginSession(
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      tokens: SessionTokens.fromJson(json),
      warmTip: json['warmTip'] as String? ?? '',
    );
  }
}
