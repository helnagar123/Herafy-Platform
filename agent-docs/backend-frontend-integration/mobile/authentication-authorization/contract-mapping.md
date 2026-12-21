# Module 01 — Authentication & Authorization: Mobile API Contract & Business Logic Mapping

**Platform:** Mobile (Flutter — `frontend/mob`)  
**Module:** 1. Authentication & Authorization (`Module Order: 1 of 11`)  
**Phase:** Phase 4 — API Contract and Business Logic Mapping  
**Date:** 2026-12-21  
**Constraint:** Backend (`backend/**`) is strictly read-only and authoritative (`مع عدم تغيير أي جزء في الباك`).

---

## 1. Full In-Scope Backend Endpoint Inventory (7 Endpoints)

| ID | Method & Route | Auth | Request Schema | Success Response | Error Responses & Rules |
|---|---|---|---|---|---|
| **EP-01** | `POST /api/auth/register` | Anonymous | `RegisterDto { fullName: string (req, <=150), email: string (req, email, <=256), phoneNumber: string (req, Egyptian 010/011/012/015), password: string (req, >=8, upper, lower, digit), role: "Customer" \| "Craftsman" }` | `200 OK` `{ message: string, email: string }` | `400` (`ValidationProblemDetails` / `ProblemDetails`: `"Invalid phone number"`, `"Invalid role"`, Identity password/user errors), `409` (`"Email already exists"` / `"Phone number already exists"`), `429` + `Retry-After` header (`CooldownActive`, 60s). Replaces unconfirmed conflicting account if cooldown elapsed. Sends 6-digit Email OTP (`EmailConfirmation`). |
| **EP-02** | `POST /api/auth/confirm-email` | Anonymous | `ConfirmEmailDto { email: string (req, email, <=256), code: string (req, ^\d{6}$) }` | `200 OK` `{ message: "Email confirmed successfully." }` *(no JWT returned)* | `400` (`ProblemDetails`: `"Invalid or expired code."` or `ValidationProblemDetails`), `429` (`ProblemDetails`: `"Too many failed confirmation attempts. Please request a new code."` after 5 failed attempts). |
| **EP-03** | `POST /api/auth/resend-confirmation` | Anonymous | `ResendConfirmationDto { email: string (req, email, <=256) }` | `200 OK` `{ message: "Confirmation code sent.", email: string }` | `400` (`"No pending account"` if unknown or already confirmed), `429` + `Retry-After` header (`CooldownActive`). |
| **EP-04** | `POST /api/auth/login` | Anonymous | `LoginRequest { email: string (req, email), password: string (req) }` | `200 OK` `AuthResponse { token: string, expiresAt: ISO8601 DateTime, userId: string, fullName: string, email: string, roles: string[] }` | `400` (`ValidationProblemDetails`), `401` (`ProblemDetails`): `detail = "Invalid email or password."` OR `detail = "Email is not confirmed. Please confirm your email before logging in."`. |
| **EP-05** | `GET /api/auth/me` | Bearer JWT (`[Authorize]`) | Header: `Authorization: Bearer <token>` | `200 OK` `CurrentUserResponse { userId: string, fullName: string, email: string, roles: string[] }` | `401` (Missing, invalid, or expired JWT; `ClockSkew = Zero`, `ExpiryMinutes = 60`). |
| **EP-06** | `POST /api/auth/forgot-password` | Anonymous | `ForgotPasswordDto { email: string (req, email) }` | `200 OK` `{ message: "If the account exists, the password reset request has been received." }` | `400` (`ValidationProblemDetails` / `ProblemDetails`). Anti-enumeration: returns `200` for unknown, unconfirmed, or cooldown accounts; issues 6-digit `PasswordReset` Email OTP for confirmed users outside 60s cooldown. |
| **EP-07** | `POST /api/auth/reset-password` | Anonymous | `ResetPasswordDto { email: string (req, email), code: string (req, ^\d{6}$), newPassword: string (req, >=8 + Identity policy), confirmPassword: string (req, == newPassword) }` | `200 OK` `{ message: "Password has been reset successfully." }` | `400` (`ValidationProblemDetails` or `ProblemDetails`: `"Invalid email or reset code."`, `"Invalid or expired reset code."`, or Identity password errors joined by `; `). Verifies OTP and updates password atomically. |

---

## 2. Frontend Consumer Mapping (Flutter Mobile)

| Endpoint | Mobile Screen & User Action | Controller Method | Repository Method | Current Status (Pre-Fix) | Target Aligned Status |
|---|---|---|---|---|---|
| `EP-01` `POST /api/auth/register` | `RegisterScreen` → submit registration | `AuthController.register` | `RemoteAuthRepository.register` | `Contract Mismatch` (`endpoints == null`; missing `fullName`/`email`; sends `"Client"`/`"ServiceProvider"`) | `Matched and Integrated` |
| `EP-02` `POST /api/auth/confirm-email` | `OtpVerificationScreen` → submit 6-digit `Pinput` code | `AuthController.verifyEmailOtp` | `RemoteAuthRepository.confirmEmail` | `Contract Mismatch` (sent `phoneNumber`/`otpCode`/`purpose`; expected optional JWT) | `Matched and Integrated` |
| `EP-03` `POST /api/auth/resend-confirmation` | `OtpVerificationScreen` resend button & `LoginScreen` unconfirmed CTA | `AuthController.resendConfirmation` / `initiateEmailVerification` | `RemoteAuthRepository.resendConfirmation` | `Contract Mismatch` (sent `phoneNumber`/`purpose`; ignored `Retry-After`) | `Matched and Integrated` |
| `EP-04` `POST /api/auth/login` | `LoginScreen` → submit email + password | `AuthController.login` | `RemoteAuthRepository.login` | `Contract Mismatch` (sent `phoneNumber`; expected nested `user` & `Client`/`ServiceProvider`; missed `"Craftsman"` & unconfirmed `401` detail) | `Matched and Integrated` |
| `EP-05` `GET /api/auth/me` | `SplashScreen` → `AuthController.restoreSession()` | `AuthController.restoreSession` | `RemoteAuthRepository.getCurrentUser` | `Partially Implemented` (read local storage only; never verified token with `/api/auth/me`) | `Matched and Integrated` |
| `EP-06` `POST /api/auth/forgot-password` | `ForgotPasswordScreen` submit & `ResetPasswordScreen` resend button | `AuthController.requestPasswordReset` | `RemoteAuthRepository.requestPasswordReset` | `Contract Mismatch` (sent `phoneNumber` instead of `email`) | `Matched and Integrated` |
| `EP-07` `POST /api/auth/reset-password` | Unified `ResetPasswordScreen` (6-digit `Pinput` + new password + confirm) | `AuthController.resetPassword` | `RemoteAuthRepository.resetPassword` | `Contract Mismatch` (expected separate OTP verify + `resetToken`, omitted `code` & `confirmPassword`) | `Matched and Integrated` |
| *(None — Stateless JWT)* | `ClientShellScreen` / `ProviderShellScreen` / `AdminUnsupportedScreen` logout | `AuthController.logout` | Local `StorageService.remove` only | `Contract Mismatch` (tried posting to non-existent `logoutPath`) | `Matched and Integrated` (local stateless logout) |

---

## 3. Contract Area Comparison

| Contract Area | Backend Evidence (`backend/**`) | Pre-Fix Mobile Evidence (`frontend/mob/**`) | Result & Mobile Resolution |
|---|---|---|---|
| **Base URL & Paths** | `http://localhost:5094/api/auth/*` (`launchSettings.json`, Controllers) | `ApiEndpoints.baseUrl = http://localhost:5094`, `RemoteAuthRepository` had `endpoints = null` | **Mismatch → Fixed in Mobile:** Configure `AuthEndpointConfig.herafy` with exact `/api/auth/*` paths in `ApiEndpoints` & `main.dart`. |
| **Identifier** | `email` across Login, Confirm, Resend, Forgot, Reset; `fullName + email + phoneNumber` on Register | `phoneNumber` everywhere; no `fullName` or `email` | **Mismatch → Fixed in Mobile:** Update models, validators, controller, and screens to collect/send `email` (and `fullName` + Egyptian `phoneNumber` on Register). |
| **Roles** | `"Customer"`, `"Craftsman"`, `"Admin"` inside `roles: string[]` | Sent `"Client"` / `"ServiceProvider"`, parsed `role` string, failed on `"Craftsman"` | **Mismatch → Fixed in Mobile:** `UserRole.toBackendRole()` sends `"Customer"` / `"Craftsman"`; `UserRole.fromJson` parses `"customer"`, `"craftsman"`, `"admin"` (and legacy aliases); `AuthUser` extracts primary role from `roles[]`. |
| **Auth Response** | Flat `{ token, expiresAt, userId, fullName, email, roles }` | Expected nested `{ accessToken, user: { id, phone, role } }` | **Mismatch → Fixed in Mobile:** Parse flat Backend `AuthResponse` directly into `AuthSession` (`accessToken`, `expiresAt`, `AuthUser { id, fullName, email, phone?, role }`) while preserving backward-compatible local storage JSON parsing. |
| **Confirm Email** | Returns `200 { message }` with no JWT | Assumed optional JWT or silent redirect to Login | **Mismatch → Fixed in Mobile:** Navigate to `/login` with an explicit Arabic success notice (`تم تأكيد بريدك الإلكتروني بنجاح`) and pre-filled email for seamless sign-in. |
| **Password Policy** | Min 8 chars, `>=1` uppercase, `>=1` lowercase, `>=1` digit (`DependencyInjection.cs`) | Min 8 chars, any letter, any digit | **Mismatch → Fixed in Mobile:** Update `Validators.newPassword` & helper copy to check uppercase, lowercase, digit, and min 8 chars. |
| **Error Statuses** | `400` Validation/ProblemDetails, `401` (`"Invalid email or password."` vs `"Email is not confirmed..."`), `409` Conflict, `429` + `Retry-After`, `500` | `409` mapped to `unknown`, `Retry-After` ignored, unconfirmed check looked for `PHONE_NOT_VERIFIED` code | **Mismatch → Fixed in Mobile:** Add `ApiErrorType.conflict` (`409`), parse `Retry-After` integer header on `ApiException`, distinguish `emailNotVerified` from `invalidCredentials` on `401` `detail`, and avoid firing `onUnauthorized` session-expired handler on anonymous `/api/auth/login`. |
| **Session Validation** | `GET /api/auth/me` validates JWT (`ExpiryMinutes = 60`, `ClockSkew = Zero`) | `restoreSession()` only decoded cached storage JSON | **Gap → Fixed in Mobile:** Check local `expiresAt` AND call `GET /api/auth/me` during `restoreSession()`; clear storage & emit `sessionExpired` on `401` (preserve offline cached session only on transient network error if not expired). |

---

## 4. Business Logic Ownership Map

| Business Rule | Authoritative Owner | Backend Enforcement | Mobile Presentation / UX Behavior |
|---|---|---|---|
| Unique email & normalized Egyptian phone (`+201XXXXXXXXX`) | **Backend** | `RegistrationService.RegisterAsync` + `PhoneNumberHelper.TryNormalize` (`409` / `400`) | UX regex validation (`010/011/012/015` + `٠-٩` normalization) + displays `409` conflict banner preserving entered inputs. |
| Unconfirmed account overwrite after 60s cooldown | **Backend** | `RegistrationService.RegisterAsync` (`429` + `Retry-After` if cooldown active) | Syncs countdown timer with `Retry-After` when `429` is returned. |
| 6-digit OTP generation, hashing, 5-min expiry, 5-attempt lockout, 60s cooldown | **Backend** | `OtpService` + `OtpOptions` (`400` invalid/expired, `429` lockout/cooldown) | `OtpCodeInput` (`Pinput` 6-digit waving boxes) + local 60s countdown + clear Arabic error banners & resend trigger. |
| Mutually exclusive top-level roles (`Customer`, `Craftsman`, `Admin`) | **Backend** | `RegisterDto` `[AllowedValues]`, `IdentitySeeder`, JWT `role` claim, `AuthorizationPolicies` | `RoleSelector` allows only `Customer` OR `Craftsman`; routes `Customer -> /client`, `Craftsman -> /provider`, `Admin -> /admin-unsupported`. |
| Password complexity (`>=8`, upper, lower, digit) | **Backend** | ASP.NET Identity `PasswordOptions` (`400 IdentityFailed` / `ResetPasswordAsync`) | Immediate UX validation via `Validators.newPassword` + renders Backend `ValidationProblemDetails` if rejected. |
| Anti-enumeration on Login (`401`) & Forgot Password (`200`) | **Backend** | `AuthService.LoginAsync` & `PasswordResetService.ForgotPasswordAsync` | Displays neutral Arabic copy without claiming whether an email exists. |
| JWT expiry (60m) & claim identity | **Backend** | `JwtTokenGenerator` + `JwtBearer` (`ClockSkew = Zero`) + `GET /api/auth/me` | Validates restored token via `GET /api/auth/me`; clears storage & sweeps Silk Arch Curtain on `401`. |

---

## 5. Conflicts & Decisions Summary

- **All mismatches (`M1`–`M8`) are resolved cleanly in Flutter Mobile (`frontend/mob`) without modifying a single file in `backend/**`.**
- **No remaining open contract conflicts.** Ready to complete Phase 3 environment verification and proceed immediately to Phase 5 (Backend Endpoint Testing) and Phase 6–9 (Mobile Contract Alignment, Real Backend Integration Testing, UI Verification, and Regression Testing).
