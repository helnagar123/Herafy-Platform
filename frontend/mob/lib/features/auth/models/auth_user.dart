import 'package:flutter_application_1/features/auth/models/user_role.dart';

/// Immutable authenticated user summary model.
class AuthUser {
  /// Creates an [AuthUser].
  const AuthUser({
    required this.id,
    required this.phone,
    required this.role,
    this.isPhoneVerified = true,
    this.displayName,
  });

  /// Creates an [AuthUser] from a JSON map.
  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id']?.toString() ?? '',
      phone: (json['phone'] ?? json['phoneNumber'] ?? '').toString(),
      role: UserRole.fromJson(json['role']),
      isPhoneVerified: json['isPhoneVerified'] as bool? ?? true,
      displayName: (json['displayName'] ?? json['fullName']) as String?,
    );
  }

  /// Backend user identifier.
  final String id;

  /// Registered 11-digit Egyptian phone number.
  final String phone;

  /// Single top-level account role.
  final UserRole role;

  /// Whether the user's phone number has passed SMS OTP verification.
  final bool isPhoneVerified;

  /// Optional display name populated once profile/onboarding is complete.
  final String? displayName;

  /// Returns a copy with selectively updated fields.
  AuthUser copyWith({
    String? id,
    String? phone,
    UserRole? role,
    bool? isPhoneVerified,
    String? displayName,
  }) {
    return AuthUser(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      displayName: displayName ?? this.displayName,
    );
  }

  /// Serializes this user to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'phone': phone,
    'role': role.toJson(),
    'isPhoneVerified': isPhoneVerified,
    if (displayName != null) 'displayName': displayName,
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthUser &&
        other.id == id &&
        other.phone == phone &&
        other.role == role &&
        other.isPhoneVerified == isPhoneVerified &&
        other.displayName == displayName;
  }

  @override
  int get hashCode =>
      Object.hash(id, phone, role, isPhoneVerified, displayName);

  @override
  String toString() =>
      'AuthUser(id: $id, role: ${role.toJson()}, isPhoneVerified: $isPhoneVerified)';
}
