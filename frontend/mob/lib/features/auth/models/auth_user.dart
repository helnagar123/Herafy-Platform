import 'package:flutter_application_1/features/auth/models/user_role.dart';

/// Immutable authenticated user summary model aligned with Backend
/// `AuthResponse` and `CurrentUserResponse`.
class AuthUser {
  /// Creates an [AuthUser].
  const AuthUser({
    required this.id,
    required this.email,
    required this.role,
    this.fullName,
    this.phone = '',
    this.isEmailVerified = true,
  });

  /// Creates an [AuthUser] from either Backend flat JSON (`userId`, `fullName`,
  /// `email`, `roles[]`) or local stored JSON (`id`, `email`, `role`, `phone`).
  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final id = (json['userId'] ?? json['id'] ?? '').toString().trim();
    final email = (json['email'] ?? '').toString().trim();
    final phone = (json['phone'] ?? json['phoneNumber'] ?? '').toString();
    final fullNameRaw = (json['fullName'] ?? json['displayName'])?.toString();
    final fullName = (fullNameRaw != null && fullNameRaw.trim().isNotEmpty)
        ? fullNameRaw.trim()
        : null;

    final UserRole role;
    final rawRoles = json['roles'];
    if (rawRoles is List) {
      role = UserRole.fromRolesList(rawRoles);
    } else {
      role = UserRole.fromJson(json['role']);
    }

    final isVerified =
        json['isEmailVerified'] as bool? ??
        json['emailConfirmed'] as bool? ??
        true;

    return AuthUser(
      id: id,
      email: email,
      fullName: fullName,
      phone: phone,
      role: role,
      isEmailVerified: isVerified,
    );
  }

  /// Backend user identifier (`userId` / JWT `sub`).
  final String id;

  /// Registered email address.
  final String email;

  /// User's full display name returned by Backend `fullName`.
  final String? fullName;

  /// Optional normalized phone number (empty when omitted from `AuthResponse`).
  final String phone;

  /// Single top-level account role (`Customer`, `Craftsman`, or `Admin`).
  final UserRole role;

  /// Whether the user's email address has been verified.
  final bool isEmailVerified;

  /// Alias for [fullName] used across presentation chrome.
  String? get displayName => fullName;

  /// Returns a copy with selectively updated fields.
  AuthUser copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phone,
    UserRole? role,
    bool? isEmailVerified,
  }) {
    return AuthUser(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
    );
  }

  /// Serializes this user to a JSON map for local secure storage.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'email': email,
    if (fullName != null) 'fullName': fullName,
    if (phone.isNotEmpty) 'phone': phone,
    'role': role.toJson(),
    'isEmailVerified': isEmailVerified,
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthUser &&
        other.id == id &&
        other.email == email &&
        other.fullName == fullName &&
        other.phone == phone &&
        other.role == role &&
        other.isEmailVerified == isEmailVerified;
  }

  @override
  int get hashCode =>
      Object.hash(id, email, fullName, phone, role, isEmailVerified);

  @override
  String toString() =>
      'AuthUser(id: $id, role: ${role.toJson()}, '
      'isEmailVerified: $isEmailVerified)';
}
