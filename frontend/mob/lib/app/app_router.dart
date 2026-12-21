import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/routing/app_routes.dart';
import 'package:flutter_application_1/core/theme/app_colors.dart';
import 'package:flutter_application_1/core/widgets/curtain_transition.dart';
import 'package:flutter_application_1/features/auth/controllers/auth_controller.dart';
import 'package:flutter_application_1/features/auth/models/auth_state.dart';
import 'package:flutter_application_1/features/auth/views/admin_unsupported_screen.dart';
import 'package:flutter_application_1/features/auth/views/forgot_password_screen.dart';
import 'package:flutter_application_1/features/auth/views/login_screen.dart';
import 'package:flutter_application_1/features/auth/views/otp_verification_screen.dart';
import 'package:flutter_application_1/features/auth/views/password_reset_success_screen.dart';
import 'package:flutter_application_1/features/auth/views/register_screen.dart';
import 'package:flutter_application_1/features/auth/views/reset_password_screen.dart';
import 'package:flutter_application_1/features/auth/views/splash_screen.dart';
import 'package:flutter_application_1/features/shell/views/client_shell_screen.dart';
import 'package:flutter_application_1/features/shell/views/provider_shell_screen.dart';

/// Application-level router composition implementing Protected Routes,
/// Role-Based Navigation, and Silk Arch Curtain transitions via `GoRouter`.
///
/// Placed under `lib/app/` so `lib/core/` never imports `lib/features/`,
/// preserving strict feature isolation per `AGENTS.md`.
abstract final class AppRouter {
  /// Builds the configured [GoRouter] reactive to [authController].
  static GoRouter create({
    required AuthController authController,
    VoidCallback? onToggleTheme,
    String initialLocation = AppRoutes.splash,
  }) {
    return GoRouter(
      initialLocation: initialLocation,
      refreshListenable: authController,
      redirect: (BuildContext context, GoRouterState routerState) {
        return computeRedirect(
          authState: authController.state,
          location: routerState.matchedLocation,
        );
      },
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.splash,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              CurtainTransitionPage<void>(
                key: state.pageKey,
                curtainLabel: 'حرفي',
                curtainSubtitle: 'جاري تهيئة الجلسة...',
                child: const SplashScreen(),
              ),
        ),
        GoRoute(
          path: AppRoutes.login,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              CurtainTransitionPage<void>(
                key: state.pageKey,
                curtainLabel: 'تسجيل الدخول',
                curtainSubtitle: 'بوابة الدخول بالبريد الإلكتروني',
                child: LoginScreen(
                  controller: authController,
                  onToggleTheme: onToggleTheme,
                ),
              ),
        ),
        GoRoute(
          path: AppRoutes.register,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              CurtainTransitionPage<void>(
                key: state.pageKey,
                curtainLabel: 'إنشاء حساب جديد',
                curtainSubtitle: 'اختر دورك: عميل أم مقدم خدمة',
                child: RegisterScreen(
                  controller: authController,
                  onToggleTheme: onToggleTheme,
                ),
              ),
        ),
        GoRoute(
          path: AppRoutes.otpVerification,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              CurtainTransitionPage<void>(
                key: state.pageKey,
                curtainLabel: 'تأكيد البريد الإلكتروني',
                curtainSubtitle: 'حماية حسابك عبر رمز التحقق',
                curtainSeal: '✓',
                child: OtpVerificationScreen(
                  controller: authController,
                  onToggleTheme: onToggleTheme,
                ),
              ),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              CurtainTransitionPage<void>(
                key: state.pageKey,
                curtainLabel: 'استعادة كلمة المرور',
                curtainSubtitle: 'خطوات سريعة وآمنة',
                child: ForgotPasswordScreen(
                  controller: authController,
                  onToggleTheme: onToggleTheme,
                ),
              ),
        ),
        GoRoute(
          path: AppRoutes.resetPassword,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              CurtainTransitionPage<void>(
                key: state.pageKey,
                curtainLabel: 'تعيين كلمة مرور جديدة',
                curtainSubtitle: 'تأمين حسابك بكلمة مرور قوية',
                child: ResetPasswordScreen(
                  controller: authController,
                  onToggleTheme: onToggleTheme,
                ),
              ),
        ),
        GoRoute(
          path: AppRoutes.resetPasswordSuccess,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              CurtainTransitionPage<void>(
                key: state.pageKey,
                curtainLabel: 'تم تغيير كلمة المرور بنجاح',
                curtainSubtitle: 'يمكنك تسجيل الدخول الآن',
                curtainSeal: '✓',
                curtainColor: AppColors.success,
                child: PasswordResetSuccessScreen(controller: authController),
              ),
        ),
        GoRoute(
          path: AppRoutes.clientHome,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final user = authController.state.session?.user;
            return CurtainTransitionPage<void>(
              key: state.pageKey,
              curtainLabel: 'مساحة العميل',
              curtainSubtitle: 'تصفح الخدمات وقارن عروض الأسعار',
              child: ClientShellScreen(
                userEmail: user?.email ?? '',
                userPhone: user?.phone ?? '',
                userDisplayName: user?.displayName,
                onLogout: authController.logout,
                onToggleTheme: onToggleTheme,
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.providerHome,
          pageBuilder: (BuildContext context, GoRouterState state) {
            final user = authController.state.session?.user;
            return CurtainTransitionPage<void>(
              key: state.pageKey,
              curtainLabel: 'مساحة مقدم الخدمة',
              curtainSubtitle: 'استقبل الطلبات وقدّم عروضك',
              child: ProviderShellScreen(
                userEmail: user?.email ?? '',
                userPhone: user?.phone ?? '',
                userDisplayName: user?.displayName,
                onLogout: authController.logout,
                onToggleTheme: onToggleTheme,
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.adminUnsupported,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              CurtainTransitionPage<void>(
                key: state.pageKey,
                curtainLabel: 'صلاحية إدارة للويب فقط',
                curtainSubtitle: '403 · بوابة محمية',
                curtainSeal: '!',
                curtainColor: AppColors.error,
                child: AdminUnsupportedScreen(
                  controller: authController,
                  onToggleTheme: onToggleTheme,
                ),
              ),
        ),
      ],
      errorBuilder: (BuildContext context, GoRouterState state) =>
          LoginScreen(controller: authController, onToggleTheme: onToggleTheme),
    );
  }

  /// Pure redirect guard function enforcing Protected Routes and Role-Based
  /// Navigation (`design.md` §5.2).
  static String? computeRedirect({
    required AuthState authState,
    required String location,
  }) {
    if (authState.status == AuthStatus.initial ||
        authState.status == AuthStatus.restoring) {
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    }

    if (authState.isAuthenticated) {
      final roleHome = authState.currentRole!.homeRoute;
      return location == roleHome ? null : roleHome;
    }

    if (location == AppRoutes.otpVerification) {
      return authState.hasPendingOtp ? null : AppRoutes.login;
    }

    if (location == AppRoutes.resetPassword) {
      if (authState.passwordResetCompleted) {
        return AppRoutes.resetPasswordSuccess;
      }
      return authState.canResetPassword ? null : AppRoutes.login;
    }

    if (location == AppRoutes.resetPasswordSuccess) {
      return authState.passwordResetCompleted ? null : AppRoutes.login;
    }

    const guestRoutes = <String>{
      AppRoutes.login,
      AppRoutes.register,
      AppRoutes.forgotPassword,
    };

    if (guestRoutes.contains(location)) {
      return null;
    }

    return AppRoutes.login;
  }
}
