import 'package:flutter_application_1/core/routing/app_routes.dart';

/// Top-level account roles in Herafy.
///
/// Each account has exactly one top-level role. [client] and [serviceProvider]
/// are strictly mutually exclusive; dual-role accounts are prohibited.
enum UserRole {
  client,
  serviceProvider,
  administrator;

  /// Parses a role identifier returned by the backend or local session storage.
  static UserRole fromJson(Object? value) {
    final normalized = value?.toString().trim().toLowerCase() ?? '';
    return switch (normalized) {
      'client' || 'customer' || '1' => UserRole.client,
      'serviceprovider' ||
      'service_provider' ||
      'provider' ||
      '2' => UserRole.serviceProvider,
      'administrator' || 'admin' || '3' => UserRole.administrator,
      _ => throw FormatException('Unsupported user role: $value'),
    };
  }

  /// Canonical wire/storage representation.
  String toJson() => switch (this) {
    UserRole.client => 'Client',
    UserRole.serviceProvider => 'ServiceProvider',
    UserRole.administrator => 'Administrator',
  };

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
