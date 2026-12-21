import 'package:flutter_application_1/features/auth/models/auth_user.dart';

/// Immutable authenticated session stored in secure storage.
///
/// Supports parsing both the Backend flat `AuthResponse` (`token`, `expiresAt`,
/// `userId`, `fullName`, `email`, `roles[]`) and persisted local storage JSON.
/// Sensitive tokens are intentionally redacted from [toString].
class AuthSession {
  /// Creates an [AuthSession].
  const AuthSession({
    required this.accessToken,
    required this.user,
    this.expiresAt,
    this.refreshToken,
  });

  /// Creates an [AuthSession] from Backend `AuthResponse` or local storage JSON.
  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final accessToken = (json['token'] ?? json['accessToken'] ?? '')
        .toString()
        .trim();
    if (accessToken.isEmpty) {
      throw const FormatException('AuthSession missing access token.');
    }

    final rawExpires = json['expiresAt']?.toString();
    final expiresAt = rawExpires != null && rawExpires.isNotEmpty
        ? DateTime.tryParse(rawExpires)?.toUtc()
        : null;

    final userRaw = json['user'];
    final AuthUser user;
    if (userRaw is Map) {
      user = AuthUser.fromJson(
        userRaw.map((dynamic k, dynamic v) => MapEntry(k.toString(), v)),
      );
    } else if (json.containsKey('userId') || json.containsKey('roles')) {
      user = AuthUser.fromJson(json);
    } else {
      throw const FormatException('Invalid AuthSession JSON payload.');
    }

    return AuthSession(
      accessToken: accessToken,
      expiresAt: expiresAt,
      refreshToken: json['refreshToken'] as String?,
      user: user,
    );
  }

  /// Bearer JWT access token issued by the backend.
  final String accessToken;

  /// Optional UTC token expiration timestamp returned by `AuthResponse.expiresAt`.
  final DateTime? expiresAt;

  /// Optional refresh token (not used by stateless JWT Backend currently).
  final String? refreshToken;

  /// Authenticated user metadata and top-level role.
  final AuthUser user;

  /// Whether [expiresAt] is known and has elapsed in UTC.
  bool get isExpired {
    final expiry = expiresAt;
    if (expiry == null) return false;
    return !expiry.toUtc().isAfter(DateTime.now().toUtc());
  }

  /// Returns a copy with selectively updated fields.
  AuthSession copyWith({
    String? accessToken,
    DateTime? expiresAt,
    String? refreshToken,
    AuthUser? user,
  }) {
    return AuthSession(
      accessToken: accessToken ?? this.accessToken,
      expiresAt: expiresAt ?? this.expiresAt,
      refreshToken: refreshToken ?? this.refreshToken,
      user: user ?? this.user,
    );
  }

  /// Serializes this session for secure local storage.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'accessToken': accessToken,
    if (expiresAt != null) 'expiresAt': expiresAt!.toUtc().toIso8601String(),
    if (refreshToken != null) 'refreshToken': refreshToken,
    'user': user.toJson(),
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthSession &&
        other.accessToken == accessToken &&
        other.expiresAt == expiresAt &&
        other.refreshToken == refreshToken &&
        other.user == user;
  }

  @override
  int get hashCode => Object.hash(accessToken, expiresAt, refreshToken, user);

  @override
  String toString() =>
      'AuthSession(user: $user, hasAccessToken: ${accessToken.isNotEmpty}, '
      'hasExpiresAt: ${expiresAt != null}, '
      'hasRefreshToken: ${refreshToken != null && refreshToken!.isNotEmpty})';
}
