# Module 01 — Authentication & Authorization (Cumulative Module Record)

**Platform:** Mobile (Flutter — `frontend/mob`)  
**Module Order:** 1 of 11  
**Current Status:** `In Progress` *(Handover approved by user; kept `In Progress` until Backend Auth API contracts are published, wired via `AuthEndpointConfig`, and live-tested)*  
**Last Updated:** Phase 6 — Documentation & Module Handover (Approved)

---

## 1. Module Purpose and Scope

Module 1 (**Authentication & Authorization**) establishes the foundational mobile authentication experience, secure session persistence, Design System light-theme & Arabic RTL shell, HTTP transport layer, protected routing, and top-level role isolation for the Herafy Flutter application (`حرفي`).

### In-Scope Deliverables Covered
All 9 checklist items from the approved task reference (`media_1796149876951_50d41e42.jpg`):
1. Registration Page
2. OTP Verification Page
3. Login Page
4. Forgot Password Page (including Reset Password & Password Reset Success confirmation)
5. Input validation and error states (Egyptian phone UX validation + all 7 approved Auth error states)
6. Authentication State Management (`AuthController` via `ChangeNotifier`)
7. Protected Routes (`GoRouter` guards)
8. Role-Based Navigation (`Client`, `Service Provider`, and Web-only `Administrator` block)
9. API Integration & Testing (`DioApiClient`, `SecureStorageService`, `AuthRepository`, and 48 automated unit/widget/router tests; live Backend endpoint binding explicitly deferred until Backend publishes Auth API contracts)

### Explicitly Excluded (Deferred to Later Modules)
- Backend Auth API implementation (`backend/`).
- Client Onboarding (`التعريف بالتطبيق`), Service Provider subtype selection (`حرفي مستقل` / `مقاول`), full profile editing, and verification upload — deferred to **Module 2 (User Management, Onboarding & Profiles)**.
- Full content for Client/Provider bottom-nav tabs — deferred to **Modules 2–11**.
- Bundling custom `Tajawal` and `IBM Plex Sans Arabic` `.ttf` font assets (system Arabic fallback active per approved decision).
- Dark theme (explicitly unapproved in `HERAFY_DESIGN_SYSTEM.md` §15).

---

## 2. Current Status

- **Module Status:** `In Progress` *(Confirmed by User on Handover — remains `In Progress` until live Backend Auth API integration is finished; Module 2 may not start until Module 1 is marked `Completed`)*
- **Phase Completion Status:**
  - Phase 0 — Task Intake: `Approved`
  - Phase 1 — Awareness: `Approved`
  - Phase 2 — Planning: `Approved`
  - Phase 3 — Design: `Approved`
  - Phase 4 — Coding: `Approved`
  - Phase 5 — Testing: `Approved`
  - Phase 6 — Documentation & Module Handover: `Approved` (Status retained as `In Progress`)

---

## 3. Module Functionality and Completed Tasks

| Task ID | Summary | Outcome |
|---|---|---|
| `T1` | Installed approved packages (`flutter_localizations`, `go_router`, `dio`, `flutter_secure_storage`, `mocktail`), updated `AndroidManifest.xml` (`INTERNET`, label `حرفي`), and aligned `AppColors`, `AppTextStyles`, `AppTheme`, and `AppConstants` to `HERAFY_DESIGN_SYSTEM.md` Light Theme + Arabic RTL. | Completed |
| `T2` | Implemented Egyptian 11-digit phone (`010/011/012/015`), Arabic-Indic numeral normalization, password, confirm-password, and 6-digit OTP validators, plus shared core widgets (`HerafyLogo`, `PrimaryButton`, `AppTextField`, `AppAlertBanner`). | Completed |
| `T3` | Extended `ApiClient`/`ApiException`, implemented `DioApiClient`, `SecureStorageService`, `AppRoutes`, Auth models (`UserRole`, `AuthUser`, `AuthSession`, `AuthFailure`, `AuthRequests`, `AuthState`), and `AuthRepository` / `RemoteAuthRepository` (zero fabricated endpoints). | Completed |
| `T4` | Implemented `AuthController` (`ChangeNotifier`) covering session restoration, login, registration, OTP verify, 60-second resend countdown, forgot/reset password, offline-resilient logout, duplicate-submit guard, and 401 session expiry. | Completed |
| `T5` | Implemented `AppRouter` (`GoRouter` with `computeRedirect`), `SplashScreen`, `ClientShellScreen`, `ProviderShellScreen`, `AdminUnsupportedScreen`, and wired `lib/main.dart`. | Completed |
| `T6` | Implemented `AuthHeader`, `AuthFailureBanner`, `RoleSelector`, `OtpCodeInput`, `LoginScreen`, `RegisterScreen`, `OtpVerificationScreen`, `ForgotPasswordScreen`, `ResetPasswordScreen`, and `PasswordResetSuccessScreen`. | Completed |
| `T7` | Authored and executed 48 automated unit, widget, router-integration, responsive (`375×667`, `412×915`, `375×420`), accessibility, and regression tests; fixed 3 defects (`D1`–`D3`); verified `dart format`, `dart analyze` (0 issues), and `flutter test` (`48/48` passed). | Completed *(Live Backend HTTP & physical device TalkBack deferred)* |

---

## 4. Key User Flows and Screens

### Screens & Route Map
| Route | Screen | Access Guard |
|---|---|---|
| `/splash` | `SplashScreen` (`lib/features/auth/views/splash_screen.dart`) | Active while `AuthStatus` is `initial` or `restoring` |
| `/login` | `LoginScreen` (`lib/features/auth/views/login_screen.dart`) | Guest-only |
| `/register` | `RegisterScreen` (`lib/features/auth/views/register_screen.dart`) | Guest-only |
| `/otp-verification` | `OtpVerificationScreen` (`lib/features/auth/views/otp_verification_screen.dart`) | Requires active `pendingVerification` |
| `/forgot-password` | `ForgotPasswordScreen` (`lib/features/auth/views/forgot_password_screen.dart`) | Guest-only |
| `/reset-password` | `ResetPasswordScreen` (`lib/features/auth/views/reset_password_screen.dart`) | Requires verified `passwordResetToken` |
| `/reset-password-success` | `PasswordResetSuccessScreen` (`lib/features/auth/views/password_reset_success_screen.dart`) | Requires `passwordResetCompleted == true` |
| `/client` | `ClientShellScreen` (`lib/features/shell/views/client_shell_screen.dart`) | Protected (`UserRole.client` only) |
| `/provider` | `ProviderShellScreen` (`lib/features/shell/views/provider_shell_screen.dart`) | Protected (`UserRole.serviceProvider` only) |
| `/admin-unsupported` | `AdminUnsupportedScreen` (`lib/features/auth/views/admin_unsupported_screen.dart`) | Protected (`UserRole.administrator` only) |

### Core User Journeys
1. **Startup & Session Restore:** `/splash` -> `AuthController.restoreSession()` -> `/login` (if unauthenticated/corrupt) or role destination (`/client`, `/provider`, `/admin-unsupported`).
2. **Login:** Egyptian phone (`010/011/012/015`) + password -> authenticated role shell (or `/otp-verification` when phone is unverified, with inline `إرسال رمز التحقق` recovery banner).
3. **Registration:** Mutually exclusive role selection (`حساب عميل` vs `حساب مقدم خدمة`) + phone + password + confirm -> `/otp-verification` (`6` LTR boxes, `60s` countdown) -> authenticated role shell.
4. **Forgot & Reset Password:** `/forgot-password` -> `/otp-verification` (`OtpPurpose.passwordReset`) -> `/reset-password` -> `/reset-password-success` (`تم تغيير كلمة المرور بنجاح`) -> `/login`.
5. **Logout & Session Expiry (401):** Clears `SecureStorageService`, resets state to `unauthenticated`, and redirects to `/login` (with `انتهت جلسة العمل` banner on 401 expiry).

---

## 5. Architecture and Implementation Decisions

- **Feature-Based Architecture (`AGENTS.md`):** Preserved strict separation under `lib/core/` and `lib/features/{auth,shell}/` with `ChangeNotifier` + `ListenableBuilder`, immutable manual models (`fromJson`/`toJson`/`copyWith`), and `package:material_ui/material_ui.dart`.
- **Zero Cross-Layer Violations:**
  - `lib/core/` contains zero imports from `lib/features/` (`AppRoutes` holds pure string constants).
  - `lib/features/shell/` contains zero imports from `lib/features/auth/` (receives primitives + `onLogout` callback).
  - `lib/app/app_router.dart` acts as the single app-shell composition root.
- **Design System Fidelity:** Strictly Light Theme ONLY (`#FAF9F7` background, `#FFFFFF` surfaces, `1px #EAE5DF` borders, `#B65D3A` terracotta action accent, `8px`/`12px`/`6px` radii, zero gradients/heavy shadows, Arabic RTL via `Locale('ar')` + `GlobalMaterialLocalizations.delegates`).
- **Egyptian Phone & BiDi UX:** Normalized Arabic-Indic numerals (`٠-٩`) and isolated LTR rendering for phone numbers, passwords, OTP digit boxes, and `00:XX` timers.
- **Security Hygiene:** Redacted `accessToken`/`refreshToken` from `AuthSession.toString()`, suppressed payload/header logging in `DioApiClient`, hid internal 5xx server details, and handled corrupt secure storage gracefully.

---

## 6. Shared Components and Utilities Available for Future Modules

Downstream modules (Modules 2–11) should reuse these established core building blocks instead of duplicating them:
- **Theme & Constants:** `AppColors`, `AppTextStyles`, `AppTheme.light`, `AppConstants`, `AppRoutes`, `ApiEndpoints`.
- **UI Widgets (`lib/core/widgets/`):** `HerafyLogo`, `PrimaryButton` (`primary`, `secondary`, `outline`, `danger`, loading state), `AppTextField` (RTL label, required `*`, password toggle, LTR option), `AppAlertBanner` (`error`, `warning`, `success`, `info`, optional action CTA), plus existing `AppLoadingIndicator` and `AppEmptyState`.
- **Services (`lib/core/services/`):** `ApiClient`, `ApiException`, `ApiErrorType`, `DioApiClient`, `StorageService`, `InMemoryStorageService`, `SecureStorageService`, `LoggerService`.
- **Validation (`lib/core/utils/validators.dart`):** `normalizeDigits`, `normalizePhone`, `egyptianPhone`, `loginPassword`, `newPassword`, `confirmPassword`, `otpCode`, `required`, `email`, `minLength`.
- **Role Shells (`lib/features/shell/`):** `RoleShellScaffold`, `ClientShellScreen`, `ProviderShellScreen` (ready for Modules 2–11 to replace placeholder tab bodies).

---

## 7. API Integrations and Contract References

- **Transport Layer (`lib/core/services/dio_api_client.dart`):** Configured with `ApiEndpoints.baseUrl` (`--dart-define=API_BASE_URL`, default `http://localhost:5094`), timeouts, `Authorization: Bearer <token>` attachment, 401 `AuthController.handleSessionExpired()` hook, ASP.NET Core `ValidationProblemDetails` field-error parsing, and typed error mapping.
- **Repository Boundary (`lib/features/auth/data/auth_repository.dart`):** `RemoteAuthRepository` requires an explicit `AuthEndpointConfig`. Currently `endpoints == null` because `backend/Herafy.API` has no published Auth controllers or OpenAPI schema; invoking remote auth methods fails transparently with `ApiErrorType.notConfigured` (`خدمة المصادقة غير مرتبطة بالخادم بعد`).
- **Drop-In Integration Checklist (Once Backend Auth Contract Is Published):**
  1. Supply `AuthEndpointConfig` with authoritative paths in `lib/main.dart`.
  2. Verify JSON field keys in `auth_requests.dart`, `auth_user.dart`, `auth_session.dart`, and error codes in `auth_error.dart` against the Backend OpenAPI spec.
  3. Execute live E2E HTTP tests against `Herafy.API`.

---

## 8. Role-Specific Behavior

- **Client (`UserRole.client`):** Registers via `حساب عميل`, routes exclusively to `/client` (`ClientShellScreen`: `الرئيسية`, `الخدمات`, `طلباتي`, `حاسبة التكلفة`, `حسابي`). Blocked from `/provider`, `/admin-unsupported`, and guest auth routes.
- **Service Provider (`UserRole.serviceProvider`):** Registers via `حساب مقدم خدمة`, routes exclusively to `/provider` (`ProviderShellScreen`: `الرئيسية`, `الطلبات`, `عروض الأسعار`, `أعمالي`, `حسابي`). Blocked from `/client`, `/admin-unsupported`, and guest auth routes.
- **Administrator (`UserRole.administrator`):** Cannot self-register on mobile; if authenticated as Admin, routed exclusively to `/admin-unsupported` (`لوحة الإدارة متاحة على الويب فقط`) with `تسجيل الخروج وتبديل الحساب`.
- **Non-Negotiable Rule Preserved:** Zero dual-role accounts; Client and Service Provider are strictly mutually exclusive; Backend remains authoritative for all security/authorization enforcement.

---

## 9. Testing Summary

- **`dart analyze Herafy-Platform\frontend\mob`:** `Passed` — `No issues found!` (exit code `0`).
- **`dart format` (Module 1 files):** `Passed` — all 47 Module 1 library & test files cleanly formatted without modifying unrelated starter files.
- **`flutter test --reporter expanded`:** `Passed` — **48/48 tests green** across 7 test suites (Unit, Widget, GoRouter Integration, Responsive `375×667`/`412×915`/`375×420`, Accessibility touch targets/tooltips, and `HomeState`/`HomeController` regressions).
- **Defects Resolved & Retested:** Fixed Dart 3.14 / Dio 5.8 analyzer issues (`D1`), Flutter 3.47 `GlobalMaterialLocalizations.delegates` Arabic localization warning (`D2`), and narrow-viewport countdown `RenderFlex` overflow in `OtpVerificationScreen` (`D3`).
- **Blocked / Not Run:** Live HTTP E2E against `Herafy.API` (`Blocked` — backend endpoints absent); physical Android emulator/device TalkBack & Keystore manual check (`Not Run` — no device attached).

---

## 10. Limitations and Technical Debt

1. **Pending Backend Auth API Contract (Primary Blocker):** Live login, register, OTP, password reset, and logout HTTP calls cannot execute against `Herafy.API` until Backend publishes Auth endpoints and DTO contracts.
2. **System Arabic Font Fallback:** `Tajawal` and `IBM Plex Sans Arabic` `.ttf` assets are not bundled in `pubspec.yaml` yet (`AppTextStyles` already declares fallback names for drop-in bundling).
3. **Physical Android Device Verification Pending:** Automated widget tests verified viewports, RTL/LTR directionality, and touch target sizes, but real Android hardware back behavior, TalkBack announcements, and `FlutterSecureStorage` keystore persistence remain to be smoke-tested on a physical/emulated Android device.
4. **Placeholder Role Shell Tabs:** `ClientShellScreen` and `ProviderShellScreen` tabs 1–4 render Module 1 placeholder cards intentionally until Modules 2–11 are implemented.
5. **Starter `features/home/` Retained:** Existing starter counter feature was preserved untouched per repository rules until explicitly scheduled for removal.

---

## 11. Dependencies and Integration Notes for Module 2+

- **Installed Dependencies (`pubspec.yaml`):** `flutter_localizations` (SDK), `material_ui: ^1.1.0` (`1.11.1`), `go_router: ^14.8.1`, `dio: ^5.8.0+1`, `flutter_secure_storage: ^9.2.4`, dev `mocktail: ^1.0.4`.
- **Android Manifest:** Includes `android.permission.INTERNET` and `android:label="حرفي"`.
- **Module 2 (`User Management, Onboarding & Profiles`) Handoff Notes:**
  - Read authenticated identity and role from `AuthController.state.session?.user`.
  - Use `DioApiClient` for authenticated API requests (bearer token + 401 auto-expiry already wired in `main.dart`).
  - Add onboarding routes (e.g., Client Welcome, Provider Subtype `حرفي مستقل`/`مقاول`, Profile Setup) inside `lib/app/app_router.dart` extending `computeRedirect` without breaking `core/` or cross-feature isolation.
  - Replace the Account tab placeholder (`حسابي`) inside `ClientShellScreen` and `ProviderShellScreen` with Module 2 profile/settings views while preserving `تسجيل الخروج`.

---

## 12. Outstanding Tasks

1. **Backend Auth Contract Binding (Blocked on Backend):** Configure `AuthEndpointConfig` in `lib/main.dart`, align DTO keys/error codes with published `Herafy.API` Auth docs, and execute live HTTP E2E tests.
2. **Manual Android Device Verification:** Smoke-test on Android emulator/device (keyboard scrolling, hardware back button, TalkBack, and `FlutterSecureStorage` persistence across restart).
3. **Arabic Font Bundling (Optional / Design Task):** Bundle `Tajawal` and `IBM Plex Sans Arabic` `.ttf` files in `assets/fonts/` and register in `pubspec.yaml`.

---

## 13. Phase Documents

- [planning.md](./planning.md) — Approved implementation plan, task breakdown (`T1`–`T7`), file impact analysis, and acceptance criteria (`AC-01`–`AC-14`).
- [design.md](./design.md) — Approved UI & flow design specification reconciled with the official AI Studio prototype and `HERAFY_DESIGN_SYSTEM.md`.
- [coding.md](./coding.md) — Implementation record, complete file inventory, architectural decisions, and coding-time checks.
- [testing.md](./testing.md) — Approved verification report, AC checklist, 48/48 test evidence, resolved defects (`D1`–`D3`), and blocked/unexecuted items.


---

## 14. Change Control Update — Creative Arch UI, Silk Arch Curtain (`flutter_animate`), & Warm Dark Mode

- **Approved Upgrade Summary:**
  - Added `flutter_animate: ^4.5.2` and custom architectural Silk Arch Curtain transitions (`CurtainTransitionPage` on every `GoRouter` route + `StateCurtainOverlay` for Light↔Warm Dark switches and 401 session expiry + `CurtainReveal` staggered entrances respecting `disableAnimationsOf`).
  - Added Warm Dark Mode (`HerafyColors.dark` `ThemeExtension` + `AppTheme.dark` + persisted `ThemeController` + accessible `ThemeToggleButton` in Auth headers and Role Shell AppBars).
  - Upgraded Auth headers to curved architectural terracotta banners (`AuthHeader`) with blueprint texture and overlapping cards across both Light & Warm Dark themes.
- **Updated Verification Status:** `dart analyze` (`No issues found!`), `flutter test` (**52/52 Passed** including Light & Warm Dark `375px` responsive and Curtain tests).
- **Module Status:** Remains `In Progress` per user's explicit decision until Backend Auth API endpoints are published and wired via `AuthEndpointConfig`.
- **`pinput` OTP Upgrade (`pinput: ^5.0.1` / `5.0.2`):** Upgraded `OtpCodeInput` to `Pinput` with smooth zero-jitter waving-box motion (`focusedPinTheme` glides `6px` upward with `14px` radius & warm halo, `submittedPinTheme` settles to `3px` mid-height with `12px` radius & `primaryTint`, constant `58px` vertical slot so the row never jumps, `PinAnimationType.fade`, `260ms`, `Curves.easeOutCubic`, no harsh `shakeX`), Light & Warm Dark `PinTheme` states, and Arabic-Indic numeral normalization; verified via `dart analyze` (`No issues found!`) and `flutter test --reporter expanded` (**52/52 Passed**, exit `0`).
