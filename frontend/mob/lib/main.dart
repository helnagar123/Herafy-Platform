import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/app/app_router.dart';
import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/routing/app_routes.dart';
import 'package:flutter_application_1/core/services/dio_api_client.dart';
import 'package:flutter_application_1/core/services/secure_storage_service.dart';
import 'package:flutter_application_1/core/services/storage_service.dart';
import 'package:flutter_application_1/core/theme/app_colors.dart';
import 'package:flutter_application_1/core/theme/app_theme.dart';
import 'package:flutter_application_1/core/theme/theme_controller.dart';
import 'package:flutter_application_1/core/widgets/curtain_transition.dart';
import 'package:flutter_application_1/features/auth/controllers/auth_controller.dart';
import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/auth/models/auth_error.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

/// Root Herafy mobile application configuring Arabic RTL localization,
/// Light & Warm Dark Design System themes, Silk Arch Curtain state transitions,
/// authentication state, and protected routing.
class MyApp extends StatefulWidget {
  /// Creates the root [MyApp] widget with optional injectable dependencies for testing.
  const MyApp({
    super.key,
    this.authController,
    this.authRepository,
    this.storageService,
    this.themeController,
    this.initialLocation = AppRoutes.splash,
  });

  final AuthController? authController;
  final AuthRepository? authRepository;
  final StorageService? storageService;
  final ThemeController? themeController;
  final String initialLocation;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthController _authController;
  late final bool _ownsAuthController;
  late final ThemeController _themeController;
  late final bool _ownsThemeController;
  late final StateCurtainController _stateCurtainController;
  late final GoRouter _router;
  AuthErrorKind? _lastErrorKind;

  @override
  void initState() {
    super.initState();
    final storage = widget.storageService ?? SecureStorageService();

    _ownsThemeController = widget.themeController == null;
    if (widget.themeController != null) {
      _themeController = widget.themeController!;
    } else {
      _themeController = ThemeController(storage: storage);
      _themeController.restoreTheme();
    }

    _stateCurtainController = StateCurtainController();

    _ownsAuthController = widget.authController == null;
    if (widget.authController != null) {
      _authController = widget.authController!;
    } else {
      late final AuthController controller;
      final apiClient = DioApiClient(
        tokenProvider: () async => controller.accessToken,
        onUnauthorized: () => controller.handleSessionExpired(),
      );
      final repository =
          widget.authRepository ??
          RemoteAuthRepository(
            apiClient: apiClient,
            endpoints: AuthEndpointConfig.herafy,
          );
      controller = AuthController(repository: repository, storage: storage);
      _authController = controller;
      _authController.restoreSession();
    }

    _lastErrorKind = _authController.state.failure?.kind;
    _authController.addListener(_onAuthStateChanged);

    _router = AppRouter.create(
      authController: _authController,
      onToggleTheme: _toggleThemeWithCurtain,
      initialLocation: widget.initialLocation,
    );
  }

  void _onAuthStateChanged() {
    final currentError = _authController.state.failure?.kind;
    if (currentError == AuthErrorKind.sessionExpired &&
        _lastErrorKind != AuthErrorKind.sessionExpired) {
      _stateCurtainController.trigger(
        label: 'انتهت جلسة العمل',
        subtitle: 'تم تأمين حسابك — يرجى إعادة الدخول',
        seal: '!',
        color: AppColors.warning,
      );
    }
    _lastErrorKind = currentError;
  }

  void _toggleThemeWithCurtain() {
    final switchingToDark = !_themeController.isDarkMode;
    _stateCurtainController.trigger(
      label: switchingToDark ? 'تفعيل الوضع الداكن' : 'تفعيل الوضع الفاتح',
      subtitle: 'حرفي · مظهر متناغم ومريح للعين',
      seal: 'ح',
      color: switchingToDark
          ? HerafyColors.dark.archHeaderBg
          : AppColors.primary,
      onMidpoint: () {
        _themeController.toggleTheme();
      },
    );
  }

  @override
  void dispose() {
    _authController.removeListener(_onAuthStateChanged);
    _router.dispose();
    _stateCurtainController.dispose();
    if (_ownsAuthController) {
      _authController.dispose();
    }
    if (_ownsThemeController) {
      _themeController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _themeController,
      builder: (BuildContext context, _) {
        return MaterialApp.router(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _themeController.themeMode,
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          routerConfig: _router,
          builder: (BuildContext context, Widget? child) {
            return StateCurtainOverlay(
              controller: _stateCurtainController,
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}
