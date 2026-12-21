# Module 01 — Authentication & Authorization: Mobile Integration Plan

**Platform:** Mobile (Flutter — `frontend/mob`)  
**Module:** 1. Authentication & Authorization (`Module Order: 1 of 11`)  
**Phase:** Phase 2 — Integration Planning  
**Date:** 2026-12-21  
**Approval State:** `Approved` *(Approved by user on 2026-12-21)*

---

## 1. Scope and Exclusions

### In Scope
- Configuring local `dotnet user-secrets` for `EmailSettings:Username` and `EmailSettings:Password` (stored outside the repository in Windows user-secrets storage; zero changes to Backend source files).
- Verifying the local ASP.NET Core `.NET 10` Backend (`Herafy.API`), SQL Server `HerafyDb` connectivity/migrations, and `SmtpEmailSender` activation without modifying any Backend file.
- Direct endpoint testing of all **7** in-scope Backend Auth endpoints (`/api/auth/register`, `/api/auth/confirm-email`, `/api/auth/resend-confirmation`, `/api/auth/login`, `/api/auth/me`, `/api/auth/forgot-password`, `/api/auth/reset-password`).
- Adapting and wiring **Flutter Mobile (`frontend/mob`)** to match the authoritative Backend Auth API contract (`M1`–`M8` from [awareness.md](./awareness.md)):
  - Models, DTOs, `UserRole` (`Customer` / `Craftsman` / `Admin`), flat `AuthResponse` + `CurrentUserResponse` parsing, `AuthFailure` error mapping (`409`, `401` unconfirmed email vs invalid credentials, `429` + `Retry-After`).
  - `DioApiClient` (`409` conflict mapping, `Retry-After` header extraction, guarded `401` handling so unauthenticated login failures never falsely fire session-expired events).
  - `RemoteAuthRepository` wired to real `/api/auth/*` endpoints + `GET /api/auth/me` session verification + local-only `logout()`.
  - `AuthController` updated for email-based login/OTP/password-reset, post-confirm-email login notice, `GET /api/auth/me` live session validation on `restoreSession()`, and `Retry-After` cooldown sync.
  - Validators aligned with ASP.NET Identity password policy (`>= 8` chars, uppercase, lowercase, digit) + Full Name + Email + Egyptian Phone.
  - UI/UX updates across `LoginScreen`, `RegisterScreen`, `OtpVerificationScreen`, `ForgotPasswordScreen`, unified `ResetPasswordScreen` (6-digit waving-box `Pinput` + New Password + Confirm Password + Resend cooldown), `PasswordResetSuccessScreen`, `RoleShellScaffold` (`userEmail` + `userDisplayName`), and Android debug cleartext HTTP permission for `10.0.2.2:5094`.
- End-to-end functional integration tests connecting Flutter's real `DioApiClient` + `RemoteAuthRepository` + `AuthController` + `AppRouter` + screens to the live running local `Herafy.API`.
- UI/UX verification across Light & Warm Dark Mode, Silk Arch Curtain transitions, waving-box `Pinput`, RTL/BiDi layout, and Android viewports (`375×667`, `412×915`, `375×420`).
- Regression testing (`dart format`, `dart analyze`, full `flutter test`, and untouched `HomeState`/`HomeController` tests) and platform-specific integration documentation under `agent-docs/backend-frontend-integration/mobile/authentication-authorization/`.

### Strictly Excluded (`Out of Scope` / Protected)
- **Zero modifications to `backend/**`** (explicit user constraint: `مع عدم تغيير أي جزء في الباك`). Any Backend defect discovered will be logged in `bug-fixing.md` and reported without editing Backend code.
- **Zero modifications to `frontend/web/**`** or Web integration records (`agent-docs/backend-frontend-integration/web/**`).
- **Zero modifications to `frontend/mob/lib/features/home/**`** or untracked nested folders (`Herafy-Platform-dev/`, `Herafy-Platform/`).
- No Git branch switches, merges, pulls, rebases, resets, or pushes.
- Module 2+ features (Onboarding, Provider Subtypes, Profile Editing, Services, Bookings, etc.) and bundling custom `.ttf` font files.
- No new Flutter/Dart dependencies or test frameworks added.

---

## 2. Module and Platform Context

- **Module:** Module 1 — Authentication & Authorization (`1 of 11`).
- **Platform:** Mobile (`Flutter >=3.47.0`, `Dart ^3.14.0`, `material_ui`, `go_router`, `dio`, `flutter_secure_storage`, `flutter_animate`, `pinput`, `mocktail`).
- **Roles (Strictly Mutually Exclusive):**
  - Backend `"Customer"` ↔ Mobile `UserRole.client` → `/client` (`ClientShellScreen`)
  - Backend `"Craftsman"` ↔ Mobile `UserRole.serviceProvider` → `/provider` (`ProviderShellScreen`)
  - Backend `"Admin"` ↔ Mobile `UserRole.administrator` → `/admin-unsupported` (`AdminUnsupportedScreen`)
- **Backend Base URL:** `http://localhost:5094` (`http` launch profile for host/live Dart tests; `http://10.0.2.2:5094` for Android Emulator via `--dart-define=API_BASE_URL=http://10.0.2.2:5094`).

---

## 3. Business Journey Map

| ID | Business Journey | Role | Entry Screen → Actions | Backend Endpoints Invoked | Expected Persisted & Visible Outcome |
|---|---|---|---|---|---|
| **J1** | **Customer Registration + Email OTP Confirmation + Login + Logout** | `Customer` | `RegisterScreen` (select Client + Full Name + Email + Egyptian Phone + Password + Confirm) → `OtpVerificationScreen` (6-digit `Pinput` + `تأكيد الرمز`) → `LoginScreen` (with success banner `تم تأكيد بريدك الإلكتروني بنجاح`) → Login with Email + Password → `ClientShellScreen` (displays Full Name & Email in `حسابي`) → `تسجيل الخروج` → `LoginScreen`. | `POST /api/auth/register`, `POST /api/auth/confirm-email`, `POST /api/auth/login` | User created in `AspNetUsers` with role `Customer` & normalized `+20...` phone; `EmailConfirmed` flips `false -> true`; `Otp.UsedAt` set; JWT stored securely; Client 5-tab shell rendered; Logout clears storage & returns to `/login`. |
| **J2** | **Craftsman Registration + Resend Cooldown + Login** | `Craftsman` | `RegisterScreen` (select Provider + Full Name + Email + Phone + Password) → `OtpVerificationScreen` (countdown blocks early resend; resend triggers after cooldown / 429 `Retry-After` respected) → `POST /api/auth/confirm-email` → Login → `ProviderShellScreen`. | `POST /api/auth/register`, `POST /api/auth/resend-confirmation`, `POST /api/auth/confirm-email`, `POST /api/auth/login` | User created with role `Craftsman`; invalid/duplicate/early-resend handled cleanly; authenticated Provider lands exclusively on `/provider`. |
| **J3** | **Unconfirmed Account Login Recovery** | `Customer` / `Craftsman` | User registers (does not confirm) → attempts Login on `LoginScreen` → receives `401` (`Email is not confirmed...`) → sees warning banner with `إرسال رمز التحقق` CTA → taps CTA → `POST /api/auth/resend-confirmation` (or handles `429` cooldown smoothly) → `OtpVerificationScreen` → confirms email → Login succeeds. | `POST /api/auth/login`, `POST /api/auth/resend-confirmation`, `POST /api/auth/confirm-email`, `POST /api/auth/login` | Banner distinguishes unconfirmed email from invalid credentials; input email preserved; user recovers cleanly into OTP confirmation. |
| **J4** | **Forgot Password → Unified Reset Password → Success → Login** | Confirmed `Customer` | `ForgotPasswordScreen` (Email) → `ResetPasswordScreen` (6-digit waving-box `Pinput` + New Password + Confirm Password + Resend cooldown) → `PasswordResetSuccessScreen` → `LoginScreen` → Login with new password succeeds (old password fails with `401`). | `POST /api/auth/forgot-password`, `POST /api/auth/reset-password`, `POST /api/auth/login` | Reset OTP issued & verified atomically; password hash updated in `AspNetUsers`; invalid code shows clear error on `ResetPasswordScreen` without losing entered email; old password rejected, new password accepted. |
| **J5** | **Session Restoration (`GET /api/auth/me`) & Token Expiry (401)** | Authenticated user | App boots on `/splash` with stored JWT → validates token via `GET /api/auth/me` → refreshes `AuthUser` identity/role and routes to role shell; if token is expired/tampered (`401`), clears secure storage and routes to `/login` with `انتهت جلسة العمل` banner + Silk Arch Curtain. | `GET /api/auth/me` | Valid JWT restores directly to role shell with live user info; invalid/expired JWT is cleared and never grants stale access. |
| **J6** | **Admin Account Web-Only Isolation** | `Admin` | Admin authenticates on `LoginScreen` (if Admin test account available / verified via role routing) → redirected exclusively to `/admin-unsupported` (`403` Web-only notice) → `تسجيل الخروج وتبديل الحساب` returns to `/login`. | `POST /api/auth/login`, `GET /api/auth/me` | Admin cannot access `/client` or `/provider`; sees Arabic Web-only notice and clean logout. |
| **J7** | **Protected Routes, Validation, Conflict (409) & Network Errors** | Guest / Auth | Guest accessing `/client`, `/provider`, `/otp-verification`, `/reset-password`, `/reset-password-success` redirects to `/login`; duplicate email/phone registration shows `409` Arabic error preserving inputs; weak password caught client-side and Backend-side; network failure shows retry banner. | `POST /api/auth/register`, `POST /api/auth/login`, `GET /api/auth/me` | Route guards hold; all error states display accurate Arabic copy without corrupting state or losing entered fields. |

---

## 4. Endpoint Coverage Plan (All 7 Backend Endpoints)

| # | Endpoint | Direct Endpoint Test Scenarios (Phase 5) | Mobile Consumer (Phase 6) |
|---|---|---|---|
| 1 | `POST /api/auth/register` | Happy path (`Customer` & `Craftsman`); missing fields (`400`); invalid email (`400`); invalid Egyptian phone (`400 InvalidPhone`); invalid role `"Admin"` / `"Client"` (`400 InvalidRole`); weak password missing uppercase/digit (`400 IdentityFailed`); duplicate confirmed email (`409`); duplicate confirmed phone (`409`); unconfirmed re-register during cooldown (`429` + `Retry-After`); DB persistence check (`+20...` normalized phone, `EmailConfirmed = false`, role in `AspNetUserRoles`, `Otps` row created). | `RegisterScreen` → `AuthController.register` → `RemoteAuthRepository.register` |
| 2 | `POST /api/auth/confirm-email` | Valid 6-digit code (`200` + `EmailConfirmed = true` + `Otp.UsedAt != null`); invalid code format (`400`); wrong 6-digit code (`400 InvalidOrExpired`); already-confirmed user (`400`); 5 failed attempts lockout (`429 TooManyAttempts`); code reuse after confirmation (`400`). | `OtpVerificationScreen` → `AuthController.verifyEmailOtp` → `RemoteAuthRepository.confirmEmail` |
| 3 | `POST /api/auth/resend-confirmation` | Unconfirmed user during 60s cooldown (`429` + `Retry-After`); unconfirmed user after cooldown (or clean test user) (`200`); already-confirmed or unknown email (`400 NoPendingAccount`); invalid email (`400`). | `OtpVerificationScreen` & `LoginScreen` unconfirmed CTA → `RemoteAuthRepository.resendConfirmation` |
| 4 | `POST /api/auth/login` | Confirmed `Customer` (`200` JWT + `roles: ["Customer"]`); confirmed `Craftsman` (`200` JWT + `roles: ["Craftsman"]`); unconfirmed user (`401` `"Email is not confirmed..."`); wrong password (`401` `"Invalid email or password."`); unknown email (`401` identical anti-enumeration message); invalid email format (`400`). | `LoginScreen` → `AuthController.login` → `RemoteAuthRepository.login` |
| 5 | `GET /api/auth/me` | Valid Bearer JWT (`200` `{ userId, fullName, email, roles }`); missing Authorization header (`401`); invalid/tampered Bearer token (`401`). | `AuthController.restoreSession` → `RemoteAuthRepository.getCurrentUser` |
| 6 | `POST /api/auth/forgot-password` | Confirmed email (`200` + `PasswordReset` OTP issued); unknown email (`200` anti-enumeration); unconfirmed email (`200` anti-enumeration, no OTP); invalid email (`400`); cooldown silent anti-enumeration (`200`). | `ForgotPasswordScreen` & `ResetPasswordScreen` resend → `RemoteAuthRepository.requestPasswordReset` |
| 7 | `POST /api/auth/reset-password` | Valid `{ email, code, newPassword, confirmPassword }` (`200` + login with new password works & old password fails); mismatched `confirmPassword` (`400`); invalid code format (`400`); wrong code (`400`); weak new password missing uppercase (`400`); unknown/unconfirmed email (`400`); reusing consumed code (`400`). | Unified `ResetPasswordScreen` → `AuthController.resetPassword` → `RemoteAuthRepository.resetPassword` |

---

## 5. UI/UX Verification Plan (Mobile — Flutter)

- **Approved Visual References:** `HERAFY_DESIGN_SYSTEM.md`, `frontend/mob/agent-docs/Module 01 - Authentication & Authorization/design.md`, Creative Arch Header + Silk Arch Curtain (`flutter_animate`), Warm Dark Mode (`HerafyColors`), and waving-box `Pinput` (`OtpCodeInput`).
- **Screens & Real-Data States to Verify:**
  1. `SplashScreen` — live `restoreSession()` loading and redirect.
  2. `LoginScreen` — Email + Password inputs (LTR inside Arabic RTL), validation errors, loading/disabled state, `401` invalid credentials banner, `401` unconfirmed email warning banner + `إرسال رمز التحقق` CTA, post-confirmation success banner, `401` session-expired banner, network error retry banner.
  3. `RegisterScreen` — Mutually exclusive `RoleSelector` (`حساب عميل` → `Customer`, `حساب مقدم خدمة` → `Craftsman`), Full Name (RTL), Email (LTR), Egyptian Phone (LTR, normalizing `٠-٩`), Password (LTR, helper text updated for uppercase+lowercase+digit+8 chars), Confirm Password, `409` conflict banner (duplicate email/phone), `429` cooldown banner, server `ValidationProblemDetails` field errors.
  4. `OtpVerificationScreen` — Email verification copy showing target email in LTR pill, waving-box `Pinput`, 60s countdown synced with `Retry-After` if 429 occurs, invalid/expired/too-many-attempts banners, transition to `LoginScreen` with success message on `200`.
  5. `ForgotPasswordScreen` — Registered Email input (LTR), validation, loading, transition to unified `ResetPasswordScreen` preserving target email.
  6. `ResetPasswordScreen` (Unified — Approved Decision A2) — Target email pill in header, 6-digit waving-box `Pinput` + 60s resend link calling `POST /api/auth/forgot-password`, New Password + Confirm Password fields, loading/error states (e.g., wrong/expired code keeps inputs intact so user can fix code immediately), transition to `PasswordResetSuccessScreen`.
  7. `PasswordResetSuccessScreen` — Success confirmation and clean return to `/login`.
  8. `ClientShellScreen` & `ProviderShellScreen` — Display real `fullName` + `email` from `AuthResponse`/`GET /api/auth/me` in `حسابي`, 5-tab `64px` navigation, Light↔Warm Dark Silk Arch Curtain toggle, Logout.
  9. `AdminUnsupportedScreen` — `403` Web-only notice + Logout.
- **Responsive, Theme & Accessibility Checks:** Light Mode + Warm Dark Mode at `375×667`, `412×915`, and `375×420` (soft keyboard inset) with zero `RenderFlex` overflow, RTL root + LTR isolation for email/phone/password/OTP/timers, touch targets `>= 48px` / `64px` nav tabs, and reduced-motion (`disableAnimations: true`) fallback.

---

## 6. File Impact Analysis

| Category | Paths |
|---|---|
| **`Read`** | `backend/Herafy.API/**`, `backend/Herafy.Application/Modules/Auth/**`, `backend/Herafy.Infrastructure/{Identity,Services,Persistence}/**`, `frontend/mob/AGENTS.md`, `frontend/mob/agent-docs/**` |
| **`Modify`** (Flutter Mobile Only) | `frontend/mob/lib/core/constants/api_endpoints.dart`, `frontend/mob/lib/core/services/{api_client,dio_api_client}.dart`, `frontend/mob/lib/core/utils/validators.dart`, `frontend/mob/lib/features/auth/models/{user_role,auth_user,auth_session,auth_error,auth_requests,auth_state}.dart`, `frontend/mob/lib/features/auth/data/auth_repository.dart`, `frontend/mob/lib/features/auth/controllers/auth_controller.dart`, `frontend/mob/lib/features/auth/widgets/auth_failure_banner.dart`, `frontend/mob/lib/features/auth/views/{login,register,otp_verification,forgot_password,reset_password}_screen.dart`, `frontend/mob/lib/features/shell/widgets/role_shell_scaffold.dart`, `frontend/mob/lib/features/shell/views/{client,provider}_shell_screen.dart`, `frontend/mob/lib/app/app_router.dart`, `frontend/mob/lib/main.dart`, `frontend/mob/android/app/src/debug/AndroidManifest.xml` (cleartext HTTP for local dev emulator only), and existing unit/widget/router tests under `frontend/mob/test/**` |
| **`Create`** | Platform integration docs under `agent-docs/backend-frontend-integration/mobile/authentication-authorization/{planning,environment-setup,contract-mapping,endpoint-testing,integration-testing,ui-verification,bug-fixing,regression-testing,AUTHENTICATION-AUTHORIZATION-INTEGRATION}.md`; live Backend-to-Flutter integration test file under `frontend/mob/test/integration/auth_live_backend_integration_test.dart` (opt-in via `--dart-define=RUN_LIVE_INTEGRATION=true` so offline `flutter test` stays deterministic!) |
| **`Delete`** | None |
| **`Avoid` (Strictly Untouched)** | **`backend/**`** (strict user constraint!), `frontend/web/**`, `agent-docs/backend-frontend-integration/web/**`, `frontend/mob/lib/features/home/**`, `Herafy-Platform-dev/`, `Herafy-Platform/` |

---

## 7. Acceptance Criteria

- **`INT-AC-01` (Environment & Secrets):** `EmailSettings:Username` and `EmailSettings:Password` configured via `dotnet user-secrets` without editing any Backend file; `Herafy.API` boots cleanly on `http://localhost:5094`, logs `Email sender active: SmtpEmailSender`, connects to SQL Server `HerafyDb`, and exposes `/openapi/v1.json`.
- **`INT-AC-02` (All 7 Backend Endpoints Verified):** Every in-scope endpoint (`/register`, `/confirm-email`, `/resend-confirmation`, `/login`, `/me`, `/forgot-password`, `/reset-password`) has documented direct HTTP test results across happy path, validation, error, auth/role, cooldown/lockout, and persistence scenarios.
- **`INT-AC-03` (Zero Backend Edits):** `git status` and `git diff` confirm **zero files modified under `backend/**`**.
- **`INT-AC-04` (Contract Alignment):** Mobile sends exact Backend DTO shapes (`RegisterDto` with `"Customer"`/`"Craftsman"`, `ConfirmEmailDto`, `ResendConfirmationDto`, `LoginRequest`, `ForgotPasswordDto`, `ResetPasswordDto`) and parses flat `AuthResponse`, `CurrentUserResponse`, `409 Conflict`, `401` unconfirmed vs invalid credentials, and `429 Retry-After`.
- **`INT-AC-05` (Live E2E Customer & Craftsman Flows):** Real Flutter `DioApiClient` + `RemoteAuthRepository` + `AuthController` successfully execute Register → Confirm Email → Login → `GET /api/auth/me` → Role Shell → Logout against live `http://localhost:5094` for both `Customer` and `Craftsman`, with DB persistence verified.
- **`INT-AC-06` (Live E2E Unconfirmed Login Recovery):** Unconfirmed user attempting Login receives distinct warning banner + working `إرسال رمز التحقق` recovery flow into `OtpVerificationScreen` and subsequent login.
- **`INT-AC-07` (Live E2E Password Reset Flow):** `ForgotPasswordScreen` → unified `ResetPasswordScreen` (6-digit waving-box `Pinput` + New Password + Confirm Password) → `PasswordResetSuccessScreen` → Login with new password succeeds against live `Herafy.API`, while old password returns `401`.
- **`INT-AC-08` (Live Session Restore & 401 Handling):** `AuthController.restoreSession()` validates persisted JWT via `GET /api/auth/me`; valid tokens restore live user identity, while invalid/expired tokens clear storage and redirect to `/login` with `انتهت جلسة العمل`.
- **`INT-AC-09` (Role Isolation & Protected Routes):** `Customer -> /client`, `Craftsman -> /provider`, `Admin -> /admin-unsupported`; guests blocked from protected/incomplete routes; zero dual-role accounts.
- **`INT-AC-10` (UI/UX, Themes, Motion & Responsive):** All 10 screens render cleanly in Light & Warm Dark Mode at `375×667`, `412×915`, `375×420` with zero overflow, Arabic RTL + LTR field isolation, waving-box `Pinput`, and Silk Arch Curtain transitions preserved.
- **`INT-AC-11` (Automated Regression & Static Analysis):** `dart format --output=none --set-exit-if-changed` (on touched files), `dart analyze` (`No issues found!`), and full `flutter test --reporter expanded` pass 100%, including untouched `HomeState`/`HomeController` regression tests.
- **`INT-AC-12` (Real SMTP Verification & Test Cleanup):** Real `SmtpEmailSender` activation verified via user-secrets; test records created in local `HerafyDb` isolated with `@herafy-int.test` naming and cleaned up safely afterward (never touching shared/seeded records).

---

## 8. Test Strategy and Tools

- **Backend & Environment Tools (Existing):** `dotnet` CLI (`.NET 10`), `dotnet user-secrets`, `dotnet ef` (read-only migration check), PowerShell `Invoke-WebRequest` / `Invoke-RestMethod` HTTP endpoint verification script (stored in scratch dir, never committed), SQL Server (`sqlcmd` / PowerShell `SqlClient`) read-only verification + cleanup of our own isolated test accounts only.
- **OTP Testing Strategy (Approved Decision A3):**
  1. Configure `dotnet user-secrets` (`EmailSettings:Username`, `EmailSettings:Password`) and start `Herafy.API` normally to verify `Email sender active: SmtpEmailSender` (and optionally verify 1 real Gmail SMTP delivery to a user-confirmed test inbox if desired).
  2. For bulk automated endpoint & live Flutter-to-Backend E2E tests using synthetic `@herafy-int.test` accounts, run the test instance of `Herafy.API` with a temporary process-only environment override (`EmailSettings__Password=""`) so `ConsoleEmailSender` logs the 6-digit OTPs locally without modifying Backend files, without overwriting saved `user-secrets`, and without sending spam emails to fake domains.
- **Flutter Mobile Tools (Existing):** `dart format`, `dart analyze`, `flutter test --reporter expanded` (unit, widget, `GoRouter`, Light/Dark responsive & Curtain tests + opt-in live HTTP integration test against `http://localhost:5094`). Physical/emulator smoke check will be attempted only if an Android device/emulator is available and permitted, and transparently marked `Not Run` if unavailable.

---

## 9. Risks, Dependencies, and Mitigations

| Risk | Mitigation |
|---|---|
| SQL Server local instance (`Server=.`) might be stopped or `HerafyDb` might have pending migrations. | Verify SQL Server connectivity and migration status in Phase 3 before running tests; never drop/reset existing data without approval. |
| `SmtpEmailSender` sends real emails to Gmail SMTP when `user-secrets` are set. | Follow Approved Decision A3: verify `SmtpEmailSender` activation cleanly, use process-only `ConsoleEmailSender` override for synthetic test accounts, and never spam external addresses. |
| Android 9+ blocks cleartext HTTP (`http://10.0.2.2:5094`) on emulators unless permitted in debug manifest. | Add `android:usesCleartextTraffic="true"` strictly in `android/app/src/debug/AndroidManifest.xml` (never weaken release manifest!). |
| Updating Mobile Auth models/screens breaks existing 52 unit/widget tests. | Update all affected tests alongside Mobile fixes and re-run full `flutter test` + `dart analyze` + live HTTP integration tests until 100% green. |

---

## 10. Approved Decisions & Gate

- **Approved Decision 1:** Strict zero-modification rule on `backend/**` (`مع عدم تغيير أي جزء في الباك`).
- **Approved Decision 2:** Unified `ResetPasswordScreen` (6-digit waving-box `Pinput` + New Password + Confirm Password + Resend cooldown) after `ForgotPasswordScreen`.
- **Approved Decision 3:** Configure `dotnet user-secrets` for `EmailSettings`, verify real `SmtpEmailSender` startup, and use a temporary process-level `ConsoleEmailSender` override for deterministic automated OTP endpoint/integration tests.
- **Gate:** Awaiting explicit user approval of this Integration Plan to begin **Phase 3 — Environment Setup** and subsequent execution phases (`Phases 3–9`).
