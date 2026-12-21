import 'package:flutter_application_1/core/routing/app_routes.dart';

/// Top-level account roles in Herafy.
///
/// Each account has exactly one top-level role. [client] (`Customer`) and
/// [serviceProvider] (`Craftsman`) are strictly mutually exclusive; dual-role
/// accounts are prohibited.
enum UserRole {
  client,
  serviceProvider,
  administrator;

  /// Parses a role identifier returned by the backend or local session storage.
  static UserRole fromJson(Object? value) {
    final normalized = value?.toString().trim().toLowerCase() ?? '';
    return switch (normalized) {
      'customer' || 'client' || '1' => UserRole.client,
      'craftsman' ||
      'serviceprovider' ||
      'service_provider' ||
      'provider' ||
      '2' => UserRole.serviceProvider,
      'admin' || 'administrator' || '3' => UserRole.administrator,
      _ => throw FormatException('Unsupported user role: $value'),
    };
  }

  /// Extracts a single top-level [UserRole] from a Backend `roles` array.
  ///
  /// Enforces Herafy's non-negotiable rule that an account cannot simultaneously
  /// hold both Client (`Customer`) and Service Provider (`Craftsman`) roles.
  static UserRole fromRolesList(List<dynamic> roles) {
    if (roles.isEmpty) {
      throw const FormatException('User roles list cannot be empty.');
    }
    final parsed = roles.map(UserRole.fromJson).toSet();
    if (parsed.contains(UserRole.client) &&
        parsed.contains(UserRole.serviceProvider)) {
      throw const FormatException(
        'Dual-role accounts (Customer + Craftsman) are prohibited.',
      );
    }
    if (parsed.contains(UserRole.administrator)) {
      return UserRole.administrator;
    }
    return parsed.first;
  }

  /// Authoritative Backend wire value (`Roles.Customer`, `Roles.Craftsman`, `Roles.Admin`).
  String toBackendRole() => switch (this) {
    UserRole.client => 'Customer',
    UserRole.serviceProvider => 'Craftsman',
    UserRole.administrator => 'Admin',
  };

  /// Canonical wire/storage representation aligned with Backend `Roles`.
  String toJson() => toBackendRole();

  /// Arabic display label for role badges and UI feedback.
  String get arabicLabel => switch (this) {
    UserRole.client => 'حساب عميل',
    UserRole.serviceProvider => 'حساب مقدم خدمة',
    UserRole.administrator => 'مدير المنصة',
  };

  /// Default mobile shell route for this role.
  String get homeRoute => switch (this) {
    UserRole.client => AppRoutes.clientHome,
    UserRole.serviceProvider => AppRoutes.providerHome,
    UserRole.administrator => AppRoutes.adminUnsupported,
  };
}
