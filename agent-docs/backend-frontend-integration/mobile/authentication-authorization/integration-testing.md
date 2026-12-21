# Module 01 — Authentication & Authorization: Mobile Functional Integration Testing

**Platform:** Mobile (Flutter — `frontend/mob`)  
**Module:** 1. Authentication & Authorization (`Module Order: 1 of 11`)  
**Phase:** Phase 6 — Frontend–Backend Functional Integration Testing  
**Date:** 2026-12-21  
**Backend Policy:** Strictly read-only (`0` Backend files modified).

---

## 1. Real End-to-End Integration Architecture Tested

All functional integration journeys exercised the **real** Flutter production layers against the **live** local `Herafy.API` (`http://localhost:5094`) and SQL Server `HerafyDb` (zero HTTP mocks):

```text
Flutter Screen / AuthController
    ↓
RemoteAuthRepository (AuthEndpointConfig.herafy)
    ↓
DioApiClient (real dart:io HTTP, Bearer JWT, 401/409/429 Retry-After mapping)
    ↓
Live Herafy.API (/api/auth/*)
    ↓
RegistrationService / AuthService / PasswordResetService / OtpService
    ↓
SQL Server HerafyDb (AspNetUsers, AspNetUserRoles, Otps)
    ↓
AuthSession / AuthUser / AuthFailure -> AuthController -> GoRouter -> UI Screens
```

- **Test Suite Executed:** `frontend/mob/test/integration/auth_live_backend_integration_test.dart`
- **Command:** `flutter test test/integration/auth_live_backend_integration_test.dart --reporter expanded --dart-define=RUN_LIVE_INTEGRATION=true --dart-define=API_BASE_URL=http://localhost:5094 --dart-define=API_LOG_PATH=<scratch-log>`
- **Execution Result:** **`00:06 +3: All tests passed!`** (`exit code 0`), followed by isolated cleanup of `@herafy-int.test` test records.
- **Email Delivery Verification:** Real `SmtpEmailSender` activation & live Gmail SMTP `200 OK` on `POST /api/auth/register` verified separately using configured `dotnet user-secrets` (`EmailSettings:Username`, `EmailSettings:Password`, redacted); automated synthetic `@herafy-int.test` E2E runs used process-local `ConsoleEmailSender` override per Approved Decision A3.

---

## 2. Functional Integration Test Matrix

| Journey | Role / Context | Frontend Path & Action | Live Backend Endpoints Invoked | Expected Persisted & UI Result | Actual Result & Evidence | Status |
|---|---|---|---|---|---|---|
| **J1** | `Customer` | `AuthController.register` (`أحمد حسن`, email, `010...`, `UserRole.client`) → `verifyEmailOtp` → `login` → `logout` | `POST /api/auth/register`, `POST /api/auth/confirm-email`, `POST /api/auth/login` | Account created with role `Customer`, `+20...` phone, `EmailConfirmed = true`; confirmation sets `infoMessage` + `prefilledEmail`; Login returns JWT + `fullName` + `email` + `Customer`; Logout clears storage. | Passed live against `http://localhost:5094` (`auth_live_backend_integration_test.dart` test 1). | `Passed` |
| **J2** | `Craftsman` | `AuthController.register` (`محمد علي`, email, `011...`, `UserRole.serviceProvider`) → duplicate email (`409`) → `login` | `POST /api/auth/register`, `POST /api/auth/confirm-email`, `POST /api/auth/login` | Sends `role: "Craftsman"`; duplicate confirmed email maps to `AuthErrorKind.conflict` (`409`); Login maps `roles: ["Craftsman"]` → `UserRole.serviceProvider`. | Passed live (`auth_live_backend_integration_test.dart` test 2). | `Passed` |
| **J3** | Unconfirmed `Craftsman` | Attempt `login` before confirmation → `initiateEmailVerification` during 60s cooldown → `verifyEmailOtp` → `login` | `POST /api/auth/login` (`401`), `POST /api/auth/resend-confirmation` (`429 Retry-After`), `POST /api/auth/confirm-email`, `POST /api/auth/login` | `401` detail maps to `AuthErrorKind.emailNotVerified` (preserving `emailForAction`); `429` syncs `otpResendSecondsRemaining` to `Retry-After` and opens OTP step; verification succeeds and Login works. | Passed live (`auth_live_backend_integration_test.dart` test 2). | `Passed` |
| **J4** | Confirmed `Customer` | `requestPasswordReset` → wrong 6-digit code (`400`) → valid `resetPassword` (`{ email, code, newPassword, confirmPassword }`) → login with old (`401`) & new (`200`) password | `POST /api/auth/forgot-password`, `POST /api/auth/reset-password`, `POST /api/auth/login` | Wrong code returns `AuthErrorKind.otpInvalid` while keeping `canResetPassword == true`; valid reset sets `passwordResetCompleted = true`; old password fails (`401 invalidCredentials`); new password logs in (`200`). | Passed live (`auth_live_backend_integration_test.dart` test 1). | `Passed` |
| **J5** | Authenticated & Tampered JWT | Cold-boot `restoreSession()` with valid JWT → fresh `AuthUser` via `/me`; tampered JWT → `401` session clear | `GET /api/auth/me` (`200` and `401`) | Valid JWT restores live `Customer` identity from Backend; tampered JWT returns `401`, clears secure storage, and exposes `AuthErrorKind.sessionExpired`. | Passed live (`auth_live_backend_integration_test.dart` test 1). | `Passed` |
| **J6 (UI E2E)** | `Customer` (`سارة محمود`) | Full `MyApp` + `GoRouter` widget journey: `LoginScreen` → `RegisterScreen` → `OtpVerificationScreen` (`Pinput`) → `LoginScreen` (green success banner + prefilled email) → `ClientShellScreen` (`حسابي`) → `Logout` | `POST /api/auth/register`, `POST /api/auth/confirm-email`, `POST /api/auth/login` | All screens render real Backend values (`سارة محمود`, email), waving-box `Pinput` confirms live OTP, `LoginScreen` displays `login_info_banner`, `ClientShellScreen` renders `حسابي`, Logout returns to `/login`. | Passed live (`auth_live_backend_integration_test.dart` test 3). | `Passed` |
| **J7** | `Admin` & Route Guards | `Admin` login routing & protected/cross-role redirects | `AppRouter.computeRedirect` + `app_router_test.dart` (`Admin` not seeded in `HerafyDb`) | `Admin` isolated to `/admin-unsupported` (`403` Web-only notice + Logout); guests blocked from protected routes. | Verified via `app_router_test.dart` & `auth_models_test.dart`; live Admin login `Not Run` (no `SeedAdmin` configured in Backend). | `Passed` *(Router/Model)* / `Not Run` *(Live seeded Admin)* |

---

## 3. Mobile-Specific Integration Checks

- **Base URL Configuration:** `ApiEndpoints.baseUrl` configurable via `--dart-define=API_BASE_URL` (defaults to `http://localhost:5094`; emulator target `http://10.0.2.2:5094`).
- **Android Debug Cleartext HTTP:** Enabled strictly in `frontend/mob/android/app/src/debug/AndroidManifest.xml` (`android:usesCleartextTraffic="true"`), keeping release manifest strict.
- **Physical/Emulated Android Device Interactive Run:** `Not Run` in this automated session (live HTTP integration verified via real `dart:io` `DioApiClient` + full `MyApp` widget tree on Windows host; emulator launch/device inspection was not invoked per session constraints).
