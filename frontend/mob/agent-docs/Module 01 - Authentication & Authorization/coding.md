# Module 01 — Authentication & Authorization: Coding Record

**Platform:** Mobile (Flutter)  
**Module:** 1. Authentication & Authorization (`Module Order: 1 of 11`)  
**Document Phase:** Phase 4 — Coding  
**Approval State:** `Approved`

---

## 1. Approved Task & Scope

Implemented Tasks **`T1`–`T6`** of approved [planning.md](./planning.md) and [design.md](./design.md) for **Module 1 (Authentication & Authorization)** on Flutter (`frontend/mob`):

- Design System Light-only theme alignment (`#B65D3A` Terracotta, `#FAF9F7` warm background, `#FFFFFF` surfaces, `1px #EAE5DF` borders, `8px`/`12px`/`6px` radii) and Arabic-only RTL root setup (`Locale('ar')`, `flutter_localizations`).
- Egyptian 11-digit phone (`010/011/012/015`) UX validation, password & OTP validation, Arabic-Indic numeral normalization, and shared reusable UI widgets (`HerafyLogo`, `PrimaryButton`, `AppTextField`, `AppAlertBanner`).
- Concrete HTTP transport (`DioApiClient`), encrypted token persistence (`SecureStorageService`), typed Auth models, and backend-contract-isolated `AuthRepository` / `RemoteAuthRepository` (zero fabricated endpoints).
- `ChangeNotifier`-based `AuthController` managing session restore, login, registration, SMS OTP verification, 60-second resend countdown, forgot/reset password, logout, and 401 session expiry.
- Declarative `GoRouter` Protected Routes and Role-Based Navigation (`ClientShellScreen`, `ProviderShellScreen`, `AdminUnsupportedScreen`).
- All approved Auth screens (`SplashScreen`, `LoginScreen`, `RegisterScreen`, `OtpVerificationScreen`, `ForgotPasswordScreen`, `ResetPasswordScreen`, `PasswordResetSuccessScreen`, `AdminUnsupportedScreen`).

Tasks strictly excluded per approved scope: `T7` formal verification & test suites (Phase 5 — Testing), Backend Auth API implementation, Module 2 Onboarding/Provider subtype screens, dark theme, and `lib/features/home/**`.

---

## 2. Implemented Behavior

- **Root App & Localization (`lib/main.dart`):** Boots into `MaterialApp.router` with `Locale('ar')`, `GlobalMaterialLocalizations`/`GlobalWidgetsLocalizations`/`GlobalCupertinoLocalizations`, light-only `AppTheme.light` (no `darkTheme`), `SecureStorageService`, `DioApiClient` (wired with bearer token provider and 401 session-expired hook), `RemoteAuthRepository`, `AuthController.restoreSession()`, and `AppRouter`.
- **Login (`LoginScreen`):** Egyptian phone + password form with RTL labels, LTR input isolation, eye visibility toggle, inline validation, recovery banners for all 7 approved auth errors (including `إرسال رمز التحقق` on unverified phone and `إعادة المحاولة` on network/credentials failure), plus links to Forgot Password and Registration.
- **Registration (`RegisterScreen`):** Mutually exclusive `RoleSelector` cards (`حساب عميل (صاحب شقة / منزل)` vs `حساب مقدم خدمة (حرفي أو مقاول)` defaulting to Client per approved proposal), Egyptian phone, password (`>= 8` chars with letters & digits), confirm password, and transition to OTP verification.
- **OTP Verification (`OtpVerificationScreen`):** 6 separate LTR digit boxes (`OtpCodeInput`) with auto-advance, backspace traversal, 6-digit paste distribution, and Arabic-Indic numeral normalization; live 60-second countdown (`يمكنك إعادة الإرسال خلال 00:XX` -> `انتهى وقت الرمز الحالي`) enabling `إعادة إرسال الرمز` at `00:00`; purpose-aware routing for Registration vs Password Reset; clean back cancellation via `PopScope`.
- **Forgot Password -> Reset Password -> Success:** Phone validation on `ForgotPasswordScreen` -> OTP (`OtpPurpose.passwordReset`) -> new password + confirmation on `ResetPasswordScreen` -> `PasswordResetSuccessScreen` (`تم تغيير كلمة المرور بنجاح`) -> return to `/login`.
- **Protected Routes & Role-Based Navigation (`AppRouter`):**
  - Unauthenticated access to `/client`, `/provider`, `/admin-unsupported`, or incomplete OTP/reset routes redirects to `/login`.
  - Authenticated access to guest routes redirects to the user's `UserRole.homeRoute`.
  - `Client` lands on `ClientShellScreen` (5-tab `64px` bottom nav: `الرئيسية`, `الخدمات`, `طلباتي`, `حاسبة التكلفة`, `حسابي` + Logout).
  - `Service Provider` lands on `ProviderShellScreen` (5-tab `64px` bottom nav: `الرئيسية`, `الطلبات`, `عروض الأسعار`, `أعمالي`, `حسابي` + Logout).
  - `Administrator` lands on `AdminUnsupportedScreen` (`403 · صلاحية إدارة للويب فقط` + `تسجيل الخروج وتبديل الحساب`).

---

## 3. Created, Modified, and Deleted Files

### Modified Files (`frontend/mob/`)
| Path | Summary of Change |
|---|---|
| `pubspec.yaml` | Added `flutter_localizations` (SDK), `go_router: ^14.8.1`, `dio: ^5.8.0+1`, `flutter_secure_storage: ^9.2.4`, and dev `mocktail: ^1.0.4`. |
| `pubspec.lock` | Updated via `flutter pub get`. |
| `android/app/src/main/AndroidManifest.xml` | Added `INTERNET` permission and updated `android:label` to `حرفي`. |
| `lib/main.dart` | Wired `MaterialApp.router`, Arabic RTL localization, light-only `AppTheme.light`, `AuthController`, `SecureStorageService`, `DioApiClient`, and `AppRouter` (with injectable test hooks). |
| `lib/core/constants/app_constants.dart` | Updated `appName` to `'حرفي'`; added radius (`8/12/6`), touch target (`48`), bottom nav (`64`), OTP (`6` digits / `60s`), min password (`8`), and storage key constants. |
| `lib/core/constants/api_endpoints.dart` | Switched `baseUrl` to `String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:5094')`; zero fabricated Auth paths. |
| `lib/core/theme/app_colors.dart` | Replaced starter purple tokens with exact `HERAFY_DESIGN_SYSTEM.md` §3.1 semantic palette. |
| `lib/core/theme/app_text_styles.dart` | Aligned typography scale (`36/28/22/18/16/14/13/12`) + tabular numeric style with Arabic fallback families. |
| `lib/core/theme/app_theme.dart` | Implemented flat light-only Herafy Material 3 theme (`1px #EAE5DF` borders, `8px`/`12px` radii, zero dark theme). |
| `lib/core/services/api_client.dart` | Added `ApiErrorType`, `errorCode`, `fieldErrors`, and optional `headers` support on `ApiClient`/`ApiException`. |
| `lib/core/utils/validators.dart` | Added Arabic-Indic numeral normalization, `egyptianPhone`, `loginPassword`, `newPassword`, `confirmPassword`, and `otpCode` validators. |
| `lib/core/widgets/primary_button.dart` | Updated to `8px` radius, `>= 48px` height, `loadingLabel`, and Design System variants (`primary`, `secondary`, `outline`, `danger`). |

### Created Files (`frontend/mob/`)
| Path | Purpose |
|---|---|
| `lib/core/routing/app_routes.dart` | Pure route path constants (zero `features/` imports). |
| `lib/core/services/dio_api_client.dart` | Concrete `Dio`-based `ApiClient` with timeouts, bearer token hook, 401 callback, and safe error mapping. |
| `lib/core/services/secure_storage_service.dart` | `FlutterSecureStorage` implementation of `StorageService` with graceful `PlatformException` handling. |
| `lib/core/widgets/herafy_logo.dart` | Native Flutter Herafy logo mark (terracotta square `ح` + `حرفي`). |
| `lib/core/widgets/app_text_field.dart` | RTL-labeled flat text field with required `*`, password toggle, helper/error text, and optional LTR isolation. |
| `lib/core/widgets/app_alert_banner.dart` | Soft-tinted semantic alert card (`error`, `warning`, `success`, `info`) with icon + optional recovery action button. |
| `lib/features/auth/models/user_role.dart` | Mutually exclusive top-level `UserRole` enum (`client`, `serviceProvider`, `administrator`). |
| `lib/features/auth/models/auth_user.dart` | Immutable `AuthUser` model (`fromJson`/`toJson`/`copyWith`). |
| `lib/features/auth/models/auth_session.dart` | Immutable `AuthSession` model with token-redacted `toString()`. |
| `lib/features/auth/models/auth_error.dart` | `AuthErrorKind` + `AuthFailure` covering all 7 approved Auth error states and `ApiException` mapping. |
| `lib/features/auth/models/auth_requests.dart` | Typed auth request, OTP challenge, and operation result models. |
| `lib/features/auth/models/auth_state.dart` | Immutable `AuthState` and `AuthStatus` lifecycle enum. |
| `lib/features/auth/data/auth_repository.dart` | Abstract `AuthRepository`, injectable `AuthEndpointConfig`, and guarded `RemoteAuthRepository`. |
| `lib/features/auth/controllers/auth_controller.dart` | `ChangeNotifier` managing full auth lifecycle, OTP countdown timer, and secure persistence. |
| `lib/features/auth/widgets/auth_header.dart` | Auth screen header (`HerafyLogo` or terracotta icon badge + title + subtitle). |
| `lib/features/auth/widgets/auth_failure_banner.dart` | Maps `AuthFailure` to `AppAlertBanner` with contextual recovery actions. |
| `lib/features/auth/widgets/role_selector.dart` | Mutually exclusive Client vs Service Provider stacked radio cards. |
| `lib/features/auth/widgets/otp_code_input.dart` | 6-box LTR OTP widget with auto-advance, backspace traversal, and paste support. |
| `lib/features/auth/views/splash_screen.dart` | Startup session restoration screen. |
| `lib/features/auth/views/login_screen.dart` | Login screen. |
| `lib/features/auth/views/register_screen.dart` | Registration screen. |
| `lib/features/auth/views/otp_verification_screen.dart` | OTP verification screen. |
| `lib/features/auth/views/forgot_password_screen.dart` | Forgot password request screen. |
| `lib/features/auth/views/reset_password_screen.dart` | Set new password screen. |
| `lib/features/auth/views/password_reset_success_screen.dart` | Password reset success confirmation screen. |
| `lib/features/auth/views/admin_unsupported_screen.dart` | Admin-on-mobile `403`-style Web-only notice screen. |
| `lib/features/shell/widgets/role_shell_scaffold.dart` | Shared `AndroidShell` chrome (`64px` 5-tab bottom nav + account placeholder with Logout). |
| `lib/features/shell/views/client_shell_screen.dart` | Minimal Client role placeholder shell. |
| `lib/features/shell/views/provider_shell_screen.dart` | Minimal Service Provider role placeholder shell. |
| `lib/app/app_router.dart` | `GoRouter` composition root with `computeRedirect` protected/role guards. |

### Deleted Files
- None (`lib/features/home/**` and `backend/**` preserved untouched).

---

## 4. Important Implementation Decisions

1. **Strict Feature Isolation (`AGENTS.md` §3):**
   - `lib/core/routing/app_routes.dart` holds pure path constants only (zero imports from `features/`).
   - `lib/features/shell/` accepts primitive user fields (`userPhone`, `userDisplayName`) and an `onLogout` callback instead of importing `features/auth/controllers/auth_controller.dart`.
   - `lib/app/app_router.dart` serves as the single app-shell composition root wiring `features/auth/` and `features/shell/`.
2. **Honest Backend Contract Boundary:** `RemoteAuthRepository` requires an explicit `AuthEndpointConfig` (defaulting to `null`). Until Backend publishes real Auth endpoints, invoking remote operations fails honestly with `ApiErrorType.notConfigured` (`خدمة المصادقة غير مرتبطة بالخادم بعد`) instead of hitting invented URLs or faking success.
3. **Arabic-Indic Numeral Normalization:** Egyptian mobile keyboards frequently emit `٠١٢٣٤٥٦٧٨٩`; `Validators.normalizeDigits` converts them cleanly before regex validation and repository calls.
4. **Token Safety:** `AuthSession.toString()` redacts `accessToken`/`refreshToken`, `DioApiClient` logs only HTTP method/path/status code (never headers or request bodies), and `SecureStorageService` isolates corrupt keystore reads gracefully.
5. **Testability Hooks:** `MyApp` accepts optional `authController`, `authRepository`, `storageService`, and `initialLocation`, and `AuthController` accepts configurable `otpCooldownSeconds` and `timerTick` so Phase 5 tests run deterministically.

---

## 5. API Integration & Contract References

- **Transport Implemented:** `DioApiClient` (`lib/core/services/dio_api_client.dart`) implements `ApiClient`, attaching `Authorization: Bearer <token>`, triggering `AuthController.handleSessionExpired()` on HTTP `401`, parsing ASP.NET Core `ValidationProblemDetails`-style `errors` maps, and mapping timeouts/network/401/403/429/400/422/5xx into `ApiException`.
- **Backend Contract Status (`Blocked / Deferred`):** `backend/Herafy.API` currently contains no Auth controllers, DTOs, or OpenAPI schema. Once published, bind real endpoint paths via `AuthEndpointConfig` in `lib/main.dart` and verify JSON field keys in `AuthUser.fromJson`, `AuthSession.fromJson`, and `auth_requests.dart`.

---

## 6. Reused & Added Components

- **Reused:** `StorageService` / `InMemoryStorageService`, `LoggerService`, `ApiClient` / `ApiException` (extended compatibly), `PrimaryButton` (extended compatibly), `Validators` (extended compatibly), `AppConstants`.
- **Added (Shared Core):** `HerafyLogo`, `AppTextField`, `AppAlertBanner`, `DioApiClient`, `SecureStorageService`, `AppRoutes`.
- **Added (Auth & Shell Features):** `AuthHeader`, `AuthFailureBanner`, `RoleSelector`, `OtpCodeInput`, `RoleShellScaffold`, `AppRouter`, plus the 10 screens listed in Section 3.

---

## 7. Deviations & Approval References

- **Minor structural additions aligned with approved `design.md`:**
  - Added `lib/features/auth/widgets/auth_failure_banner.dart` to map `AuthFailure` into `AppAlertBanner` without duplicating banner action mapping across screens.
  - Added `lib/features/shell/widgets/role_shell_scaffold.dart` to share identical `AndroidShell` bottom-nav chrome between `ClientShellScreen` and `ProviderShellScreen` without duplicating UI code.
- **Phase 5 Defect-Resolution Refinements (Recorded in `testing.md` §8):**
  - `dio_api_client.dart`: added `DioExceptionType.transformTimeout` case and Dart 3.14 initializing formals / null-aware spread.
  - `main.dart`: switched to `GlobalMaterialLocalizations.delegates` (plural) for Flutter 3.47 `material_ui` Arabic localization compatibility.
  - `otp_verification_screen.dart` & `role_shell_scaffold.dart`: replaced non-wrapping countdown `Row` with `Wrap` and wrapped AppBar role badge in `Flexible` to prevent horizontal overflow at `375px`/`412px`.
  - Cleaned Dart 3.14 lints (`unnecessary_import`, `prefer_initializing_formals`, `use_null_aware_elements`) and formatted all Module 1 files via `dart format`.
- **No unapproved scope, architecture, or UI deviations.**

---

## 8. Coding-Time Checks Actually Run

| Check | Status | Actual Result |
|---|---|---|
| `flutter pub get --directory="Herafy-Platform\frontend\mob"` | `Passed` | Exit code `0`; resolved `go_router 14.8.1`, `dio 5.8.0+1`, `flutter_secure_storage 9.2.4`, `mocktail 1.0.4`, `flutter_localizations`, alongside `material_ui 1.11.1`. |
| Architecture & token boundary scan (`Select-String` on `lib/`) | `Passed` | `0` imports from `features/` in `lib/core/`; `0` imports from `features/auth/` in `lib/features/shell/`; `0` hardcoded `Color(0x...)` in `lib/features/`; `0` `package:flutter/material.dart` imports. |
| Manual static code review | `Passed (with fixes applied)` | Found & fixed missing `import 'dart:ui' show FontFeature;` in 3 files, missing `break;` in `DioApiClient._mapDioException` switch, and 2 unimported doc-comment references. |
| `dart analyze` / `flutter analyze` | `Not Run` | Flutter SDK resides on `E:\dev\flutter_sdk\flutter\bin` (outside the sandbox); unsandboxed runs were interrupted by IDE restarts before approval. Must be executed first in Phase 5 — Testing. |

*(Coding-time checks do not replace formal Phase 5 — Testing.)*

---

## 9. Limitations & Blockers

1. **Backend Auth Endpoints Pending:** Live HTTP authentication cannot execute against `Herafy.API` until Backend publishes Auth endpoints and DTO schemas.
2. **Static Analyzer Not Yet Executed:** `flutter analyze` / `dart analyze` and `flutter test` require running outside the sandbox because Flutter SDK is installed at `E:\dev\flutter_sdk\flutter\bin`.
3. **Existing Smoke Test Pending Alignment:** `test/widget_test.dart` still expects `MyApp()` to boot directly into the counter `HomeScreen` and will be updated in Phase 5 (`T7`) while preserving `HomeState` and `HomeController` unit tests.
4. **System Font Fallback:** `Tajawal` and `IBM Plex Sans Arabic` `.ttf` files are not bundled yet per approved Phase 1 decision.

---

## 10. Items to Verify in Phase 5 — Testing

1. Run `flutter analyze` (zero errors/warnings/lints) and `dart format --output=none --set-exit-if-changed`.
2. Verify all testable Acceptance Criteria (`AC-01`–`AC-14`) via unit, widget, and `GoRouter` integration tests with `mocktail`:
   - Models (`UserRole`, `AuthUser`, `AuthSession` redaction, `AuthFailure` mapping for all 7 error states).
   - `Validators` (Egyptian phone `010/011/012/015`, Arabic-Indic digits, password, confirm password, 6-digit OTP).
   - `DioApiClient` (timeouts, network error, 401 unauthorized hook, 422 `ValidationProblemDetails` field errors, bearer header injection).
   - `AuthController` (session restore, login, register, OTP verify, 60s countdown & resend, forgot/reset password, duplicate-submit guard, logout, 401 expiry).
   - All screens (`LoginScreen`, `RegisterScreen`, `OtpVerificationScreen`, `ForgotPasswordScreen`, `ResetPasswordScreen`, `PasswordResetSuccessScreen`, `AdminUnsupportedScreen`, `ClientShellScreen`, `ProviderShellScreen`).
   - Protected routes & cross-role navigation guards (`AppRouter.computeRedirect` & full widget router tests).
   - Responsive viewport tests (`375×667` and `412×915`) asserting zero RTL overflow, semantics labels, and touch target sizes.
   - Align `test/widget_test.dart` while confirming `HomeState` & `HomeController` regression tests still pass.


---

## 11. Change Control Addendum — Creative Arch UI, Curtain Motion (`flutter_animate`), & Warm Dark Mode

- **Approved Package Added:** `flutter_animate: ^4.5.2` in `pubspec.yaml`.
- **New Files Added:**
  - `lib/core/theme/theme_controller.dart` (`ChangeNotifier` persisted via `StorageService` key `herafy_theme_mode_v1`).
  - `lib/core/widgets/theme_toggle_button.dart` (`>= 44×44px` accessible Light/Warm Dark toggle with animated icon transition).
  - `lib/core/widgets/curtain_transition.dart` (`ArchCurtainClipper`, `CurtainTransitionPage` for `GoRouter`, `StateCurtainController` & `StateCurtainOverlay` for state/theme sweeps, and `CurtainReveal` powered by `flutter_animate`).
- **Updated Files:**
  - `lib/core/theme/app_colors.dart` & `app_theme.dart` & `lib/core/utils/extensions.dart`: Added `HerafyColors` `ThemeExtension` (`HerafyColors.light` & `HerafyColors.dark`), `AppTheme.dark`, and `context.herafyColors` / `context.isDarkMode`.
  - `lib/core/widgets/{herafy_logo,primary_button,app_text_field,app_alert_banner}.dart`, `lib/features/auth/{widgets,views}/*`, `lib/features/shell/{widgets,views}/*`: Converted to theme-aware `context.herafyColors`, upgraded `AuthHeader` to architectural curved banner with blueprint dot grid + Light/Dark toggle, added staggered `CurtainReveal` entrances.
  - `lib/app/app_router.dart` & `lib/main.dart`: Replaced default transitions with `CurtainTransitionPage`, wired `ThemeController` + `StateCurtainOverlay` sweeping the Silk Arch Curtain on Light↔Dark toggle and 401 session expiry.

### `pinput` OTP Input Upgrade (`pinput: ^5.0.1` / `5.0.2`)
- Replaced custom multi-`TextField` OTP row in `lib/features/auth/widgets/otp_code_input.dart` with `Pinput`, animating the OTP boxes themselves as a smooth zero-jitter wave via `pinput`'s native `AnimatedContainer` inside a constant `58px` vertical footprint (`52px` box + `6px` vertical margin):
  - `defaultPinTheme`: `margin: EdgeInsets.only(top: 6, bottom: 0)`, `10px` radius.
  - `focusedPinTheme`: glides smoothly `6px` upward (`margin: EdgeInsets.only(top: 0, bottom: 6)`), `14px` radius, `1.8px` accent border, and warm halo shadow.
  - `submittedPinTheme`: settles to calm mid-height (`margin: EdgeInsets.only(top: 3, bottom: 3)`), `12px` radius, and `primaryTint` fill.
  - `errorPinTheme`: smooth semantic error tint/border (`errorBg`/`error`) without harsh `shakeX` trembling.
  - Uses `PinAnimationType.fade`, `260ms`, `Curves.easeOutCubic` (respecting `MediaQuery.disableAnimationsOf`), responsive `LayoutBuilder` sizing, Light/Warm Dark `PinTheme` states, and `_ArabicDigitsInputFormatter` normalizing `٠-٩`.
- Isolated Flutter 3.47 `material_ui` <-> `pinput` compatibility cleanly inside `OtpCodeInput` using `Localizations.override` (`GlobalMaterialLocalizations.delegate`) -> `Directionality(TextDirection.ltr)` -> `Material(type: transparency)` -> `Pinput`.
