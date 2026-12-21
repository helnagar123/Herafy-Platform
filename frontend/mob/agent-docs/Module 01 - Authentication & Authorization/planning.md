# Module 01 — Authentication & Authorization: Implementation Plan

**Platform:** Mobile (Flutter)  
**Module:** 1. Authentication & Authorization (`Module Order: 1 of 11`)  
**Task Type:** New Feature — Full Module Scope  
**Document Phase:** Phase 2 — Planning (Revised with Approved Design Prototype Decisions)  
**Approval State:** `Approved`

---

## 1. Task Context

### 1.1 Objective
Implement Module 1 (**Authentication & Authorization**) in the Herafy Flutter mobile application (`frontend/mob`), covering all 9 checklist items from the approved task reference (`media_1796149876951_50d41e42.jpg`):

1. Registration Page
2. OTP Verification Page
3. Login Page
4. Forgot Password Page (with OTP Verification, Reset Password, and Password Change Success screen)
5. Input validation and error states (including the 7 approved Auth error states)
6. Authentication State Management
7. Protected Routes
8. Role-Based Navigation
9. API Integration & Testing

### 1.2 Approved Decisions (Phase 0, Phase 1 & Design Prototype Reconciliation)
- `Approved Decision` — **Platform & Module:** Mobile (Flutter), Module 1 (`Authentication & Authorization`), Order 1 of 11.
- `Approved Decision` — **API Contract Handling:** Build abstract `ApiClient` and `AuthRepository` layers plus concrete `DioApiClient` HTTP transport and `mocktail` test doubles **without inventing backend endpoints or fabricating backend contracts**. Live backend endpoint binding is deferred until the Backend team publishes authoritative Auth API contracts.
- `Approved Decision` — **Architecture & Packages:** Follow `AGENTS.md` (`ChangeNotifier`/`ValueNotifier` + `ListenableBuilder`, manual immutable models with `fromJson`/`toJson`/`copyWith`, `package:material_ui/material_ui.dart`) and add only the approved supporting packages: `flutter_localizations` (SDK), `go_router`, `dio`, `flutter_secure_storage`, and dev `mocktail`.
- `Approved Decision` — **Theme, RTL & Fonts:** Align `lib/core/theme/` to `HERAFY_DESIGN_SYSTEM.md` and the official AI Studio prototype (`https://ai.studio/apps/d1ed1e93-51c7-4ce9-b57c-e4cc625d79e7`): Light theme ONLY (Terracotta `#B65D3A`, `#FAF9F7` warm neutral background, `#FFFFFF` cards with 1px `#EAE5DF` borders, zero gradients/heavy shadows), Arabic-only RTL `Locale('ar')`, using system font fallback until `Tajawal` and `IBM Plex Sans Arabic` font assets are bundled.
- `Approved Decision` — **Authentication Identifier (Reconciled with Design Prototype):** Strictly **11-digit Egyptian mobile phone number (`010`, `011`, `012`, `015`)** — NO email login/registration.
- `Approved Decision` — **Registration Scope (Reconciled with Design Prototype):** Mutually exclusive role selection (`حساب عميل` vs `حساب مقدم خدمة`) + Egyptian phone number + Password (`>= 8` characters containing letters and numbers) + Confirm Password. Full Name and Service Provider subtype selection (`حرفي مستقل` vs `مقاول / مكتب تشطيب`) are explicitly deferred to **Module 2 (User Management, Onboarding & Profiles)** per the official prototype.
- `Approved Decision` — **Unified Mobile Auth Elements:** Combine Android mobile layout with the complete elements from prototype section `02 المصادقة`: 6-digit LTR OTP boxes, 60-second resend countdown timer, all 7 approved Auth error states, Reset Password + Password Change Success screen (`تم تغيير كلمة المرور بنجاح`), and an Admin-blocked mobile notice screen adapted from the prototype's `403 غير مصرح` screen. Client/Provider Onboarding screens remain deferred to Module 2.
- `Approved Decision` — **Platform Configuration:** Update `android:label` in `AndroidManifest.xml` to `حرفي` and add `INTERNET` permission.
- `Approved Decision` — **Documentation Path:** `agent-docs/Module 01 - Authentication & Authorization/`.

---

## 2. Scope and Exclusions

### 2.1 In Scope
- Aligning mobile theme tokens (`AppColors`, `AppTextStyles`, `AppTheme`) to `HERAFY_DESIGN_SYSTEM.md` Light Theme baseline and Arabic RTL root configuration (`Locale('ar')`, `Directionality`, `flutter_localizations`).
- Implementing shared core widgets (`AppTextField`, `AppAlertBanner`, `HerafyLogo`, aligning `PrimaryButton` radius to `8px`).
- Implementing transport & secure storage foundations:
  - Extending `ApiClient` / `ApiException` for typed error categories (mapping cleanly to the 7 approved Auth error scenarios), optional headers, and field-level validation errors.
  - Concrete `DioApiClient` (timeouts, bearer token hook, 401 unauthorized callback, safe logging with zero secret leakage).
  - Concrete `SecureStorageService` wrapping `flutter_secure_storage` for auth session/token storage.
- Implementing `features/auth/` models, `AuthRepository` contract (+ contract-pending `RemoteAuthRepository` adapter without fabricated endpoints), and `AuthController` (`ChangeNotifier`).
- Implementing all Module 1 screens and widgets:
  - `SplashScreen` (session restoration)
  - `LoginScreen`
  - `RegisterScreen` (mutually exclusive Client vs Service Provider radio cards)
  - `OtpVerificationScreen` (6 LTR digit boxes, 60s countdown resend timer, Registration & Password Reset contexts)
  - `ForgotPasswordScreen`
  - `ResetPasswordScreen`
  - `PasswordResetSuccessScreen`
  - `AdminUnsupportedScreen` (Web-only notice adapted from `403` pattern with Sign Out)
- Implementing declarative routing (`GoRouter`), Protected Routes, and Role-Based Navigation into minimal placeholder shells for `Client` (`ClientShellScreen`) and `Service Provider` (`ProviderShellScreen`) matching the prototype's 5-tab Android bottom navigation (`64px` height).
- Comprehensive unit, widget, and navigation/guard tests using `flutter_test` and `mocktail`.

### 2.2 Out of Scope (`Out of Scope`)
- Implementing actual backend Auth endpoints or modifying `backend/` code.
- Fabricating real Backend Auth URLs, final DTO JSON keys, or backend-owned business rules.
- Client/Provider onboarding screens (`التعريف بالتطبيق`, `اختيار نوع مقدم الخدمة`, `إعداد حرفي/مقاول`, `حالة التوثيق`), in-app Change Password, and any feature screens belonging to Modules 2–11.
- Bundling custom `.ttf` font files (`Tajawal` / `IBM Plex Sans Arabic`) or adding `google_fonts`.
- Dark theme or theme switcher.
- Email auth, "Remember me" checkbox (omitted per approved selection), biometric login, or social OAuth.
- Deleting or refactoring existing `lib/features/home/**`.

### 2.3 Relevant Roles and Permissions
- **Guest (Unauthenticated):** Access to `/login`, `/register`, `/otp-verification`, `/forgot-password`, `/reset-password`, `/reset-password-success`. Redirected to `/login` when attempting to access protected routes.
- **Client (`UserRole.client`):** Access to `/client`. Redirected away from guest auth routes and from `/provider` or `/admin-unsupported`.
- **Service Provider (`UserRole.serviceProvider`):** Access to `/provider`. Redirected away from guest auth routes and from `/client` or `/admin-unsupported`.
- **Administrator (`UserRole.administrator`):** Directed to `/admin-unsupported` (Web-only notice with Logout); cannot access `/client` or `/provider`.
- *Reminder:* Mobile route guards and role-based UI are presentation controls only — Backend authorization remains authoritative.

### 2.4 Affected Screens and User Journeys
1. **App Startup -> Session Restore:** `/splash` checks `StorageService` -> routes to `/login` (if unauthenticated) or role destination (`/client`, `/provider`, `/admin-unsupported`).
2. **Registration Journey:** `/login` -> `/register` -> select role (`Client` or `Service Provider`) + Egyptian phone + password + confirm password -> submit -> `/otp-verification` (`OtpPurpose.registration`) -> verify 6-digit OTP -> authenticated -> role destination.
3. **Login Journey:** `/login` -> Egyptian phone + password -> submit -> authenticated -> role destination (or `/otp-verification` if backend returns phone-not-verified status).
4. **Forgot Password Journey:** `/login` -> `/forgot-password` -> Egyptian phone -> submit -> `/otp-verification` (`OtpPurpose.passwordReset`) -> verify 6-digit OTP -> `/reset-password` -> new password + confirm password -> `/reset-password-success` -> `/login`.
5. **Protected Route & Session Expiry Journey:** Unauthenticated navigation to protected route -> redirect `/login`. Session expiry (401) or Logout -> clear `StorageService` -> state `unauthenticated` -> redirect `/login` (displaying Session Expired banner when triggered by 401).

---

## 3. Dependencies

### 3.1 Module Dependencies
- Preceding implementation modules: **None** (Module 1 of 11).
- Shared references: `HERAFY_FLUTTER_ARCHITECTURE_DESIGN.md`, `HERAFY_DESIGN_SYSTEM.md`, `AGENTS.md`, AI Studio Design Prototype (`https://ai.studio/apps/d1ed1e93-51c7-4ce9-b57c-e4cc625d79e7`).

### 3.2 Approved Package Dependencies (To Be Added in Phase 4)
- `flutter_localizations` (SDK)
- `go_router`
- `dio`
- `flutter_secure_storage`
- `mocktail` (`dev_dependencies`)

### 3.3 External / Backend Dependencies
- **Deferred / Blocked:** Live `Herafy.API` Auth endpoints and DTO contracts are not yet implemented in `backend/`.

---

## 4. Task Breakdown and Implementation Sequence

| ID | Task | Dependencies | Expected Output | Acceptance Summary |
|---|---|---|---|---|
| `T1` | **Dependencies, Android Manifest & Core Theme/RTL Alignment** | Approved Design | Updated `pubspec.yaml`, `AndroidManifest.xml` (`INTERNET` + `حرفي`), `AppColors`, `AppTextStyles`, `AppTheme` (light-only flat Terracotta), `AppConstants`. | `flutter pub get` succeeds; theme matches `HERAFY_DESIGN_SYSTEM.md` & prototype verbatim; zero `darkTheme`; Arabic RTL configured. |
| `T2` | **Core Reusable UI Widgets & Egyptian Phone/Auth Validators** | `T1` | Updated `PrimaryButton` (`8px` radius), updated `Validators` (Egyptian 11-digit phone `010/011/012/015`, password `>= 8` chars w/ letters & digits, confirm password, 6-digit OTP), new `AppTextField`, `AppAlertBanner` (with optional action button for the 7 error states), `HerafyLogo`. | All widgets match prototype styling (`1px #EAE5DF` borders, `8px`/`12px` radii, flat light surfaces), preserve LTR for phone/OTP/password, and pass tests. |
| `T3` | **API Client, Secure Storage & Auth Data Layer** | `T1` | Extended `ApiClient`/`ApiException` (including auth error codes for the 7 approved error states), `DioApiClient`, `SecureStorageService`, `core/routing/app_routes.dart`, `features/auth/models/*` (`UserRole`, `AuthUser`, `AuthSession`, `AuthRequests`, `AuthErrorType`, `AuthState`), `features/auth/data/auth_repository.dart`. | Immutable models serialize/copy cleanly; tokens redacted from `toString()` & never logged; `DioApiClient` maps failures cleanly; `AuthRepository` decouples backend contracts cleanly without fabricated URLs. |
| `T4` | **Authentication State Management (`AuthController`)** | `T3` | `features/auth/controllers/auth_controller.dart` (`ChangeNotifier`) handling session restore, login, register, verify OTP, resend OTP (60s timer), forgot password, reset password, logout, and 401 session-expired handling. | All transitions verified by unit tests; prevents duplicate submissions; maps all 7 auth error scenarios; disposes timers cleanly. |
| `T5` | **Protected Routes & Role-Based Navigation Shells** | `T2`, `T4` | `lib/app/app_router.dart` (`GoRouter` with `refreshListenable` + `redirect` guards), `SplashScreen`, `ClientShellScreen`, `ProviderShellScreen`, `AdminUnsupportedScreen`, updated `main.dart`. | Unauthenticated access redirects to `/login`; authenticated guest-route access redirects to role home; cross-role access blocked; Android back navigation works cleanly. |
| `T6` | **Auth Screens & Feature Widgets** | `T2`, `T4`, `T5` | `AuthHeader`, `RoleSelector`, `OtpCodeInput` (6 LTR boxes), `LoginScreen`, `RegisterScreen`, `OtpVerificationScreen`, `ForgotPasswordScreen`, `ResetPasswordScreen`, `PasswordResetSuccessScreen`. | All screens match Phase 3 `design.md` copy, layout, tokens, validation, and 7 error states in Arabic RTL. |
| `T7` | **Verification & Automated Testing (Phase 5)** | `T1`–`T6` | Unit, widget, and router integration tests (`test/core/**`, `test/features/auth/**`, updated `test/widget_test.dart`), responsive/RTL/accessibility checks, `flutter analyze`, `flutter test`. | All testable acceptance criteria verified with real command output; zero analyzer issues; existing `HomeState`/`HomeController` tests preserved. |

---

## 5. File Impact Analysis (Confirmed Against Prototype; Finalized in Phase 3 Design)

| Path (relative to `frontend/mob/`) | Category | Reason & Expected Change |
|---|---|---|
| `AGENTS.md`, `analysis_options.yaml`, `agent-docs/Module 00 - Design/*` | `Read` | Architecture, lint, and Design System references. |
| `pubspec.yaml` | `Modify` | Add `flutter_localizations`, `go_router`, `dio`, `flutter_secure_storage`, dev `mocktail`. |
| `android/app/src/main/AndroidManifest.xml` | `Modify` | Add `INTERNET` permission and update `android:label` to `حرفي`. |
| `lib/main.dart` | `Modify` | Wire `AuthController`, `AppRouter`, `MaterialApp.router`, `Locale('ar')`, `flutter_localizations`, light-only `AppTheme.light`. |
| `lib/core/constants/app_constants.dart` | `Modify` | Update app name (`حرفي`), add Design System radius constants (`8px`/`12px`/`6px`), `otpLength = 6`, `otpResendCooldownSeconds = 60`, `minPasswordLength = 8`. |
| `lib/core/constants/api_endpoints.dart` | `Modify` | Configurable `baseUrl` (`String.fromEnvironment`) without inventing backend Auth paths. |
| `lib/core/theme/app_colors.dart` | `Modify` | Exact `HERAFY_DESIGN_SYSTEM.md` §3.1 semantic color tokens. |
| `lib/core/theme/app_text_styles.dart` | `Modify` | Exact Design System §4 type scale (36/28/22/18/16/14/13/12) with system Arabic fallback & tabular figures helper. |
| `lib/core/theme/app_theme.dart` | `Modify` | Flat light-only Herafy `ThemeData` (`#FAF9F7` bg, `#FFFFFF` surface, `1px #EAE5DF` borders, `8px` buttons/inputs, `12px` cards). |
| `lib/core/services/api_client.dart` | `Modify` | Add `ApiErrorType`, `fieldErrors`, optional `headers`, and error code support to `ApiClient`/`ApiException`. |
| `lib/core/services/dio_api_client.dart` | `Create` | Concrete `Dio` implementation of `ApiClient` with timeouts, bearer token hook, 401 callback, safe error mapping. |
| `lib/core/services/storage_service.dart`, `logger_service.dart` | `Read` | Reuse existing contracts (`InMemoryStorageService` kept for tests). |
| `lib/core/services/secure_storage_service.dart` | `Create` | `flutter_secure_storage` implementation of `StorageService`. |
| `lib/core/utils/validators.dart` | `Modify` | Add Egyptian phone (`010/011/012/015`, 11 digits), password (`>= 8` chars w/ letters & digits), confirm password, and 6-digit OTP validators with Arabic messages matching prototype. |
| `lib/core/widgets/primary_button.dart` | `Modify` | Align to `8px` radius, `#B65D3A` primary fill, disabled/loading states, `>= 48px` height. |
| `lib/core/widgets/app_text_field.dart` | `Create` | Flat `1px #EAE5DF` input (`8px` radius), label with optional required `*`, helper text, inline error, password visibility toggle, LTR isolation option. |
| `lib/core/widgets/app_alert_banner.dart` | `Create` | Soft-tinted `12px`-radius alert card (`error`, `warning`, `success`, `info`) with semantic icon, title, body, and optional inline action button. |
| `lib/core/widgets/herafy_logo.dart` | `Create` | Native Flutter Herafy logo (terracotta square `#B65D3A` with white `ح` + bold `حرفي`). |
| `lib/core/routing/app_routes.dart` | `Create` | Pure route path constants (zero imports from `features/`). |
| `lib/app/app_router.dart` | `Create` | `GoRouter` setup, protected route & role-based redirect guards. |
| `lib/features/auth/models/user_role.dart` | `Create` | `UserRole` (`client`, `serviceProvider`, `administrator`) — mutually exclusive top-level roles. |
| `lib/features/auth/models/auth_user.dart` | `Create` | Immutable `AuthUser` (`id`, `phone`, `role`, `isPhoneVerified`, optional `displayName`) with `fromJson`/`toJson`/`copyWith`. |
| `lib/features/auth/models/auth_session.dart` | `Create` | Immutable `AuthSession` (`accessToken`, `refreshToken`, `user`) with token-redacted `toString()`. |
| `lib/features/auth/models/auth_error.dart` | `Create` | Typed `AuthErrorKind` covering all 7 approved Auth error states + Arabic titles/descriptions/actions. |
| `lib/features/auth/models/auth_requests.dart` | `Create` | Typed request/context models (`LoginRequest`, `RegisterRequest`, `OtpPurpose`, `OtpVerifyRequest`, `ForgotPasswordRequest`, `ResetPasswordRequest`). |
| `lib/features/auth/models/auth_state.dart` | `Create` | Immutable `AuthState` and `AuthStatus` enum. |
| `lib/features/auth/data/auth_repository.dart` | `Create` | Abstract `AuthRepository` contract + guarded `RemoteAuthRepository` adapter (no fabricated endpoints). |
| `lib/features/auth/controllers/auth_controller.dart` | `Create` | `ChangeNotifier` managing full auth lifecycle, 60s OTP resend timer, and session persistence. |
| `lib/features/auth/widgets/auth_header.dart` | `Create` | Auth screen header (`HerafyLogo` / icon badge + title + subtitle). |
| `lib/features/auth/widgets/role_selector.dart` | `Create` | Mutually exclusive Client vs Service Provider stacked radio cards (`#FBF5F1` / `#B65D3A` selected styling). |
| `lib/features/auth/widgets/otp_code_input.dart` | `Create` | 6 separate LTR bordered digit boxes with auto-advance, backspace, and paste handling. |
| `lib/features/auth/views/splash_screen.dart` | `Create` | Session restoration screen matching `شاشة البداية`. |
| `lib/features/auth/views/login_screen.dart` | `Create` | Login screen (`تسجيل الدخول إلى حرفي`). |
| `lib/features/auth/views/register_screen.dart` | `Create` | Registration screen (`إنشاء حساب جديد`). |
| `lib/features/auth/views/otp_verification_screen.dart` | `Create` | OTP Verification screen (`تأكيد رقم الهاتف (SMS)`). |
| `lib/features/auth/views/forgot_password_screen.dart` | `Create` | Forgot Password screen (`استعادة كلمة المرور`). |
| `lib/features/auth/views/reset_password_screen.dart` | `Create` | Reset Password screen (`تعيين كلمة مرور جديدة`). |
| `lib/features/auth/views/password_reset_success_screen.dart` | `Create` | Password Change Success screen (`تم تغيير كلمة المرور بنجاح`). |
| `lib/features/auth/views/admin_unsupported_screen.dart` | `Create` | Mobile Admin-blocked screen adapted from `403 غير مصرح` with Logout. |
| `lib/features/shell/views/client_shell_screen.dart` | `Create` | Minimal Client role placeholder shell (5-tab `64px` bottom nav + Logout). |
| `lib/features/shell/views/provider_shell_screen.dart` | `Create` | Minimal Provider role placeholder shell (5-tab `64px` bottom nav + Logout). |
| `lib/features/home/**`, `backend/**` | `Avoid` | Untouched. |
| `test/widget_test.dart` | `Modify` | Preserve `HomeState`/`HomeController` tests; align `MyApp()` smoke test to auth-guarded startup. |
| `test/core/**`, `test/features/auth/**` | `Create` | Comprehensive unit, widget, and router integration test suites. |

---

## 6. Acceptance Criteria

- **AC-01 (Login):** Valid 11-digit Egyptian phone (`010/011/012/015`) + password calls `AuthController.login`, persists `AuthSession`, transitions to `authenticated`, and routes to role destination.
- **AC-02 (Registration):** Selecting one role (`Client` or `Service Provider`), entering valid Egyptian phone, password (`>= 8` chars with letters & numbers), and matching confirm password calls `AuthController.register` and navigates to `/otp-verification` (`OtpPurpose.registration`).
- **AC-03 (OTP Verification & Resend Timer):** Entering 6 digits in LTR boxes calls `AuthController.verifyOtp`; registration OTP authenticates & routes to role home; password-reset OTP navigates to `/reset-password`. Resend button is disabled during 60s countdown (`يمكنك إعادة الإرسال خلال 00:XX`) and re-enabled at `00:00` (`انتهى وقت الرمز الحالي`).
- **AC-04 (Forgot Password, Reset Password & Success):** Submitting valid Egyptian phone on `/forgot-password` transitions to `/otp-verification` (`OtpPurpose.passwordReset`); after OTP verification, submitting matching valid new password on `/reset-password` transitions to `/reset-password-success` (`تم تغيير كلمة المرور بنجاح`), whose CTA returns to `/login`.
- **AC-05 (Session Restoration & Logout):** Stored session restores authenticated state and opens role shell on startup; Logout clears `StorageService` and redirects to `/login`.
- **AC-06 (Egyptian Phone & Auth UX Validation):** Invalid phone shows `يرجى إدخال رقم هاتف مصري صحيح يبدأ بـ 010 أو 011 أو 012 أو 015`; weak password, mismatch, missing role, and incomplete OTP show clear Arabic errors and block submission.
- **AC-07 (Input Preservation & 7 Approved Error States):** Recoverable errors preserve entered phone/role state and render the matching semantic `AppAlertBanner` (Invalid Credentials, Phone Not Verified with send-OTP action, Expired OTP with resend action, Rate Limit, Account Banned, Network Error with retry, Session Expired with login CTA).
- **AC-08 (Loading & Duplicate-Submit Prevention):** In-flight requests disable the primary button with loading spinner and reject concurrent submissions.
- **AC-09 (Mutually Exclusive Roles):** Registration strictly selects either Client OR Service Provider (never both).
- **AC-10 (Protected Routes & Role-Based Navigation):** Unauthenticated access to `/client`, `/provider`, `/admin-unsupported` redirects to `/login`; authenticated access to guest auth routes redirects to role destination; Client, Service Provider, and Administrator cannot cross into each other's routes.
- **AC-11 (Android Back Navigation):** Back navigation across auth flows works predictably and clears stale error states without trapping the user.
- **AC-12 (Arabic RTL, Bidirectional Inputs & Overflow Safety):** All screens render cleanly in Arabic RTL with zero overflow at `375×667` and `412×915` (and keyboard-inset height); phone, password, OTP boxes, and countdown render cleanly in LTR.
- **AC-13 (Accessibility):** Touch targets `>= 44×44px` (buttons `48px`, bottom nav `64px`), Arabic semantic labels/tooltips on icon-only buttons, status communicated via icon + text (never color alone).
- **AC-14 (Security & Honest API Boundary):** Zero fabricated backend URLs; tokens stored via `StorageService`, redacted in `toString()`, and never logged.

---

## 7. Testing Strategy (Executed in Phase 5 — Testing)

1. **Unit Tests (`flutter_test` + `mocktail`):** Models, `Validators`, `DioApiClient`, `AuthController` (all flows, 7 error states, 60s countdown, duplicate-submit protection, session restore/expiry).
2. **Widget Tests (`flutter_test` + `mocktail`):** Every auth screen, `RoleSelector`, `OtpCodeInput`, `AppAlertBanner`, `ClientShellScreen`, `ProviderShellScreen`, `AdminUnsupportedScreen`.
3. **Router / Integration Tests (`GoRouter`):** Protected route redirects, guest redirects, cross-role isolation, full Login / Register->OTP / Forgot->OTP->Reset->Success journeys.
4. **Responsive, RTL & Accessibility Verification:** Viewport tests at `375×667` and `412×915`, semantics & touch target verification.
5. **Static Checks & Regression:** `flutter analyze`, `dart format`, full `flutter test` including `HomeState`/`HomeController`.
6. **Deferred Tests:** Live HTTP E2E against real `Herafy.API` Auth endpoints will be documented as `Blocked / Not Run` until Backend contracts exist.

---

## 8. Risks and Mitigations

| Risk | Severity | Mitigation |
|---|---|---|
| Backend Auth API Contract Missing | High | Isolate behind `AuthRepository` + typed models; no fabricated endpoints; clear drop-in documentation. |
| Package Compatibility (`material_ui: ^1.1.0`, Dart `^3.14.0`) | Medium | Verify `flutter pub get` & `flutter analyze` immediately in `T1`; use Change Control if any conflict appears. |
| Scope Creep Into Module 2 | Medium | Defer Onboarding, Full Name, Provider Subtype, and full tab bodies strictly to Module 2+. |
| Existing `widget_test.dart` Smoke Test | Low | Keep `HomeState`/`HomeController` tests verbatim; align `MyApp()` test to auth-guarded boot. |

---

## 9. Open Questions

- All Phase 2 planning open questions resolved and approved by the user.
- UI, screen layout, and interaction details are now specified in `design.md` (Phase 3 — Design).

---

## 10. Approval State

- **Phase 2 — Planning Status:** `Approved`
- **Approved By:** User (explicitly approved with prototype conflict resolutions & assumptions)
- **Next Phase:** Phase 3 — Design (`design.md`)
