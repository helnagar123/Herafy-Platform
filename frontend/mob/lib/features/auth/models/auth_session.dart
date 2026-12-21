import 'package:flutter_application_1/features/auth/models/auth_user.dart';

/// Immutable authenticated session stored in secure storage.
///
/// Sensitive tokens are intentionally redacted from [toString] so they are
/// never leaked to logs or diagnostics.
class AuthSession {
  /// Creates an [AuthSession].
  const AuthSession({
    required this.accessToken,
    required this.user,
    this.refreshToken,
  });

  /// Creates an [AuthSession] from a JSON map.
  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final accessToken = (json['accessToken'] ?? json['token'] ?? '').toString();
    final userRaw = json['user'];
    if (accessToken.isEmpty || userRaw is! Map) {
      throw const FormatException('Invalid AuthSession JSON payload.');
    }
    return AuthSession(
      accessToken: accessToken,
      refreshToken: json['refreshToken'] as String?,
      user: AuthUser.fromJson(
        userRaw.map((dynamic k, dynamic v) => MapEntry(k.toString(), v)),
      ),
    );
  }

  /// Bearer access token issued by the backend.
  final String accessToken;

  /// Optional refresh token issued by the backend.
  final String? refreshToken;

  /// Authenticated user metadata and top-level role.
  final AuthUser user;

  /// Returns a copy with selectively updated fields.
  AuthSession copyWith({
    String? accessToken,
    String? refreshToken,
    AuthUser? user,
  }) {
    return AuthSession(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      user: user ?? this.user,
    );
  }

  /// Serializes this session for secure local storage.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'accessToken': accessToken,
    if (refreshToken != null) 'refreshToken': refreshToken,
    'user': user.toJson(),
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthSession &&
        other.accessToken == accessToken &&
        other.refreshToken == refreshToken &&
        other.user == user;
  }

  @override
  int get hashCode => Object.hash(accessToken, refreshToken, user);

  @override
  String toString() =>
      'AuthSession(user: $user, hasAccessToken: ${accessToken.isNotEmpty}, '
      'hasRefreshToken: ${refreshToken != null && refreshToken!.isNotEmpty})';
}
