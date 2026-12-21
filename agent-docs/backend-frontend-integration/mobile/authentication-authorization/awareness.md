# Module 01 — Authentication & Authorization: Mobile Integration Awareness

**Platform:** Mobile (Flutter — `frontend/mob`)  
**Module:** 1. Authentication & Authorization (`Module Order: 1 of 11`)  
**Phase:** Phase 1 — Project and Module Awareness  
**Date:** 2026-12-21  
**Approval State:** `Approved` *(Approved by user on 2026-12-21; unified `ResetPasswordScreen` UX and real-SMTP + process-level `ConsoleEmailSender` automated OTP testing strategy approved)*

---

## 1. Repository and `dev` Branch Verification (`Confirmed`)

- **Repository Root:** `d:\harfey_dev\Herafy-Platform`
- **Checked-out Branch:** `dev` (`fe30897` — `Merge pull request #14 from helnagar123/mobile`, synchronized with `origin/dev`).
- **Recent `dev` Commits Verified:**
  - `fe30897` — Merge pull request `#14` from `helnagar123/mobile` (Flutter Mobile Module 1 auth + shell + tests)
  - `a8fcdde` — Update authentication UI, integration, and email delivery
  - `e6f043c` — Merge pull request `#13` from `helnagar123/backend`
  - `e9a7428` — Merge pull request `#12` from `helnagar123/fix/registration`
  - `5f57e78` — Merge pull request `#11` from `helnagar123/backend`
  - `1426313` — Merge pull request `#10` from `helnagar123/fix/password-reset-token-provider`
  - `66e2f0f` — Merge pull request `#9` from `helnagar123/feature/password-reset-api`
- **Working Tree State:** Clean on tracked files; two untracked nested directories (`Herafy-Platform-dev/`, `Herafy-Platform/`) exist in the repository root and are preserved untouched per Integration Skill §2.2 & §3.5.
- **Strict User Constraint (`Approved Decision`):** **Zero modifications to Backend (`backend/**`)** are permitted during this integration run. Backend is strictly read-only (inspected and tested as the authoritative source of truth); any confirmed Backend defect will be documented and reported without editing Backend code.
- **User-Requested Local Secret Configuration:** User requested configuring local `dotnet user-secrets` (`EmailSettings:Username` and `EmailSettings:Password` for `UserSecretsId: e15d6b2b-cb7b-459d-b2ec-c31b5c2fd57d`, outside source control — no Backend files modified) during Phase 3 — Environment Setup. Secret values are intentionally redacted from all documentation.

---

## 2. Selected Module, Order, and Preceding-Module Status (`Confirmed`)

- **Selected Module:** Module 1 — **Authentication & Authorization** (`Module Order: 1 of 11`).
- **Preceding Modules:** None (`Module 1` is the first implementation module; `Module 00 - Design` provides approved Design System and Flutter Architecture references).
- **Current Frontend Module 1 Status (`frontend/mob/agent-docs/Module 01 - Authentication & Authorization/AUTHENTICATION-AUTHORIZATION.md`):** `In Progress` (intentionally kept `In Progress` pending live Backend Auth integration and verification).

---

## 3. Selected Platform and Architecture (`Confirmed`)

- **Selected Platform:** `Mobile` (Flutter / Dart, `frontend/mob`).
- **Architecture Reference (`frontend/mob/AGENTS.md`, `HERAFY_FLUTTER_ARCHITECTURE_DESIGN.md`):**
  - Feature-based architecture (`lib/core/`, `lib/app/`, `lib/features/{auth,shell,home}/`).
  - `package:material_ui/material_ui.dart` (Flutter `>=3.47.0`, Dart `^3.14.0`; legacy `flutter/material.dart` isolated only inside `otp_code_input.dart` for `pinput 5.0.2`).
  - State management: `ChangeNotifier` + `ListenableBuilder`.
  - Routing: `go_router: ^14.8.1` (`lib/app/app_router.dart`).
  - Networking & Persistence: `dio: ^5.8.0+1`, `flutter_secure_storage: ^9.2.4`.
  - UI & Motion: `flutter_animate: ^4.5.2`, `pinput: ^5.0.1` (`5.0.2`), Arabic RTL (`Locale('ar')`), Light + Warm Dark `HerafyColors` `ThemeExtension`, Silk Arch Curtain transitions.
  - Strict isolation boundaries: `lib/core/` has zero imports from `lib/features/`; `lib/features/shell/` has zero imports from `lib/features/auth/`; `lib/features/home/**` untouched.

---

## 4. Documentation Sources Reviewed (`Confirmed`)

### A. Backend Documentation
- **Status:** No dedicated Markdown Backend module documentation exists under `backend/` or `agent-docs/`.
- **Authoritative Source Used:** Direct inspection of the complete Backend source code (`Herafy.API`, `Herafy.Application`, `Herafy.Domain`, `Herafy.Infrastructure`), `Herafy.API.http`, `appsettings.json`, `launchSettings.json`, and EF Core migrations.

### B. Selected Frontend Documentation (Mobile Only)
- `frontend/mob/AGENTS.md`
- `frontend/mob/agent-docs/Module 00 - Design/HERAFY_DESIGN_SYSTEM.md`
- `frontend/mob/agent-docs/Module 00 - Design/HERAFY_FLUTTER_ARCHITECTURE_DESIGN.md`
- `frontend/mob/agent-docs/Module 01 - Authentication & Authorization/{planning.md,design.md,coding.md,testing.md,AUTHENTICATION-AUTHORIZATION.md}`

### C. Previous Integration Documentation (Mobile Only)
- **Path Checked:** `agent-docs/backend-frontend-integration/mobile/authentication-authorization/`
- **Status:** Did not exist prior to this run. This document initializes the first Mobile integration record for Module 1.
- *(Note: `agent-docs/backend-frontend-integration/web/authentication-authorization/` exists for the Web track and is intentionally NOT reused as Mobile implementation guidance per Skill §2.3 & §8.3.B/C.)*

---

## 5. Backend Implementation Status (`Confirmed`, Read-Only)

- **Stack:** ASP.NET Core `.NET 10` (`net10.0`), EF Core SQL Server (`Server=.;Database=HerafyDb`), ASP.NET Core Identity (`ApplicationUser`, `IdentityRole`), JWT Bearer authentication (`JwtSettings:ExpiryMinutes = 60`), OpenAPI + Swagger UI (`/openapi/v1.json`, `/swagger`), `UserSecretsId = e15d6b2b-cb7b-459d-b2ec-c31b5c2fd57d`.
- **Migrations Present:** `InitialCreate`, `AddOtp`, `OtpDestinationForEmail`.
- **Database Seeding (`IdentitySeeder`):** Automatically seeds roles `Admin`, `Customer`, `Craftsman` on startup; optionally seeds an Admin user if `SeedAdmin` config section is populated.
- **Email & OTP Delivery (`DependencyInjection.cs`):**
  - Registers `SmtpEmailSender` (Gmail SMTP `smtp.gmail.com:587`, SSL) whenever `EmailSettings:Host`, `EmailSettings:Username`, and `EmailSettings:Password` are non-empty; otherwise registers `ConsoleEmailSender` in `Development`.
  - OTP configuration (`appsettings.json`): `CodeLength = 6`, `ExpiryMinutes = 5`, `MaxFailedAttempts = 5`, `ResendCooldownSeconds = 60`. Codes are stored hashed (`IPasswordHasher`) in `Otps` table (`CodeHash`).
- **Password Policy (`DependencyInjection.cs`):** `RequiredLength = 8`, `RequireLowercase = true`, `RequireUppercase = true`, `RequireDigit = true`, `RequireNonAlphanumeric = false`.
- **Phone Normalization (`PhoneNumberHelper`):** Accepts `01XXXXXXXXX`, `+201XXXXXXXXX`, `00201XXXXXXXXX`, `201XXXXXXXXX` with Egyptian prefixes `010/011/012/015` and normalizes to `+201XXXXXXXXX`.
- **Backend Automated Test Projects:** None present in `backend/Herafy.slnx` (only `Herafy.API`, `Herafy.Application`, `Herafy.Domain`, `Herafy.Infrastructure`).

### Complete In-Scope Backend Endpoint Inventory (7 Endpoints)

| # | Method | Route | Auth | Request DTO | Success Response | Error Statuses |
|---|---|---|---|---|---|---|
| 1 | `POST` | `/api/auth/register` | Anonymous | `RegisterDto { fullName, email, phoneNumber, password, role ("Customer"\|"Craftsman") }` | `200 OK` `{ message, email }` (sends 6-digit Email OTP) | `400` (`ValidationProblemDetails` / `ProblemDetails` InvalidPhone/InvalidRole), `409` (Email/Phone exists), `429` + `Retry-After` (Cooldown) |
| 2 | `POST` | `/api/auth/confirm-email` | Anonymous | `ConfirmEmailDto { email, code (^\d{6}$) }` | `200 OK` `{ message }` (**no JWT returned**) | `400` (Invalid/Expired/Validation), `429` (Too many failed attempts >= 5) |
| 3 | `POST` | `/api/auth/resend-confirmation` | Anonymous | `ResendConfirmationDto { email }` | `200 OK` `{ message, email }` | `400` (No pending account), `429` + `Retry-After` (Cooldown) |
| 4 | `POST` | `/api/auth/login` | Anonymous | `LoginRequest { email, password }` | `200 OK` `{ token, expiresAt, userId, fullName, email, roles[] }` | `400` (Validation), `401` (`ProblemDetails`: `"Invalid email or password."` OR `"Email is not confirmed. Please confirm your email before logging in."`) |
| 5 | `GET` | `/api/auth/me` | Bearer JWT | — | `200 OK` `{ userId, fullName, email, roles[] }` | `401` (Missing/invalid/expired JWT) |
| 6 | `POST` | `/api/auth/forgot-password` | Anonymous | `ForgotPasswordDto { email }` | `200 OK` `{ message }` (anti-enumeration; sends 6-digit Email OTP if confirmed & not in cooldown) | `400` (Validation / ProblemDetails) |
| 7 | `POST` | `/api/auth/reset-password` | Anonymous | `ResetPasswordDto { email, code (^\d{6}$), newPassword (>=8), confirmPassword }` | `200 OK` `{ message }` | `400` (`"Invalid email or reset code."` / `"Invalid or expired reset code."` / Identity password errors) |

*(Note: Backend has no `/api/auth/logout` or refresh-token endpoint; JWT authentication is stateless with 60-minute expiry.)*

---

## 6. Selected Frontend (Flutter Mobile) Implementation Status (`Confirmed`)

- **Current State:** 10 screens (`SplashScreen`, `LoginScreen`, `RegisterScreen`, `OtpVerificationScreen`, `ForgotPasswordScreen`, `ResetPasswordScreen`, `PasswordResetSuccessScreen`, `AdminUnsupportedScreen`, `ClientShellScreen`, `ProviderShellScreen`), `AuthController`, `AppRouter`, `DioApiClient`, `SecureStorageService`, and 52 passing unit/widget/router tests.
- **Unwired Repository:** `lib/main.dart` currently constructs `RemoteAuthRepository(apiClient: apiClient)` with `endpoints == null`, causing all remote calls to fail intentionally with `ApiErrorType.notConfigured`.
- **Android Manifest:** `frontend/mob/android/app/src/main/AndroidManifest.xml` declares `INTERNET` permission, but does not enable cleartext HTTP (`usesCleartextTraffic`) for local dev `http://10.0.2.2:5094` emulator testing.

---

## 7. Confirmed Mismatches & Conflicts Between Backend (Source of Truth) and Mobile (`Conflict` / `Confirmed`)

Because **Backend is authoritative and must NOT be modified (`مع عدم تغيير أي جزء في الباك`)**, every discrepancy below must be resolved on the **Flutter Mobile** side (models, repository, controller, API client, validators, and Auth UI screens):

| ID | Area | Backend (Authoritative, Read-Only) | Current Flutter Mobile | Label |
|---|---|---|---|---|
| **M1** | **Auth Identifier & OTP Channel** | Login, Email Confirmation, Resend, Forgot Password, and Reset Password all identify users by **`email`** and deliver 6-digit OTPs via **Email** (`SmtpEmailSender`/`ConsoleEmailSender`). Registration requires **`fullName` + `email` + `phoneNumber` + `password` + `role`**. | Built for **Egyptian Phone + SMS OTP only** (no `fullName` on Register; no `email` on Login, Register, OTP, Forgot/Reset Password). | `Conflict` |
| **M2** | **Role Wire Names & Parsing** | `Roles.Customer` (`"Customer"`), `Roles.Craftsman` (`"Craftsman"`), `Roles.Admin` (`"Admin"`). `RegisterDto` strictly rejects `"Client"` / `"ServiceProvider"`. Responses return `roles: string[]`. | `UserRole.toJson()` sends `"Client"` / `"ServiceProvider"`; `UserRole.fromJson()` does not parse `"Craftsman"` (throws `FormatException`). | `Conflict` |
| **M3** | **Auth Response & Session Model** | Flat `AuthResponse { token, expiresAt, userId, fullName, email, roles[] }` and `CurrentUserResponse { userId, fullName, email, roles[] }`. No `refreshToken`, no `phoneNumber` in `AuthResponse`, no `/logout` endpoint. | Expects nested `{ accessToken, user: { id, phone, role } }`; does not store `email` or `expiresAt`; does not validate restored tokens via `GET /api/auth/me`; `RoleShellScaffold` displays `userPhone` (empty after login). | `Conflict` |
| **M4** | **Email Confirmation Result** | `POST /api/auth/confirm-email` returns `200 { message }` **without a JWT**. User must log in after confirming email. | Expects `verifyOtp` to return a session or redirect silently without showing a clear confirmation-succeeded notice on Login. | `Conflict` |
| **M5** | **Password Reset Flow** | **Single-step verification + reset:** `POST /api/auth/forgot-password { email }` -> `POST /api/auth/reset-password { email, code, newPassword, confirmPassword }`. There is **no separate OTP-verify endpoint** returning a `resetToken`. | Expects a separate `verifyOtp` call returning `resetToken`, followed by `resetPassword` without `confirmPassword`. | `Conflict` |
| **M6** | **Password Complexity Rules** | Identity requires: min 8 chars, **>= 1 uppercase**, **>= 1 lowercase**, **>= 1 digit** (non-alphanumeric optional). | `Validators.newPassword` only checks length >= 8, any letter, and any digit (allows all-lowercase passwords that Backend rejects with `400`). | `Conflict` |
| **M7** | **HTTP Error & Status Handling** | Returns `409 Conflict` (duplicate email/phone), `401` with `detail: "Email is not confirmed..."` (same HTTP status as wrong credentials), and `429` with `Retry-After` header. | `DioApiClient` maps `409` to `unknown`, does not parse `Retry-After`, and `AuthFailure` checks `errorCode == 'PHONE_NOT_VERIFIED'` instead of Backend `ProblemDetails.detail`. | `Conflict` |
| **M8** | **Unwired Endpoints & Local Emulator HTTP** | Real routes live under `/api/auth/*` on `http://localhost:5094` (`http` launch profile). | `RemoteAuthRepository` has `endpoints: null`; `AndroidManifest.xml` lacks debug cleartext HTTP configuration for `10.0.2.2:5094`. | `Confirmed` |

---

## 8. Business Logic Ownership & Regression Risks (`Confirmed`)

- **Backend-Owned Rules (Must Remain Authoritative):** Unique email & normalized Egyptian phone enforcement, unconfirmed-account replacement after cooldown, 6-digit OTP generation/hashing/5-min expiry/5-attempt lockout/60s cooldown, ASP.NET Identity password rules, JWT signing/expiry, and role authorization (`Customer`, `Craftsman`, `Admin`).
- **Frontend Responsibilities:** Client-side UX validation mirroring Backend rules (email format, full name required, Egyptian phone format, password uppercase+lowercase+digit+8 chars, confirm password match, 6-digit OTP), clean Arabic error/state presentation (loading, disabled, 409 conflict, 401 unconfirmed email -> resend confirmation CTA, 429 cooldown with `Retry-After`), secure token storage, `GET /api/auth/me` session verification, and role-based routing (`Customer -> /client`, `Craftsman -> /provider`, `Admin -> /admin-unsupported`).
- **Regression Risks:**
  - Updating Mobile Auth flows & models will require updating existing unit/widget/router tests (`test/features/auth/*`, `test/core/*`) to match the real Backend contract while preserving Arabic RTL, Light & Warm Dark themes, Silk Arch Curtain transitions, waving-box `Pinput`, responsive viewports (`375×667`, `412×915`, `375×420`), and untouched `lib/features/home/**`.
  - Configuring `EmailSettings:Username` & `EmailSettings:Password` in `dotnet user-secrets` enables **real Gmail SMTP (`SmtpEmailSender`)**. Because `SmtpEmailSender` sends real emails and does NOT print plaintext OTPs to console (and `Otps.CodeHash` is hashed in SQL Server), automated OTP verification tests need a clear strategy (e.g., testing real SMTP delivery to a user-owned inbox AND/OR temporarily running automated endpoint tests with `ConsoleEmailSender` override so OTP codes can be verified deterministically without sending spam emails to fake addresses).

---

## 9. Open Questions & Readiness Assessment

- **Readiness:** Ready to move to **Phase 2 — Integration Planning** once the user approves this Awareness Report and confirms the two open items below:
  1. **`Open Question 1` (Password Reset Screen UX):** Since Backend verifies the 6-digit reset OTP and sets the new password in a single `POST /api/auth/reset-password` call (`{ email, code, newPassword, confirmPassword }`), should Mobile:
     - **Option A (`Recommended`):** Navigate from `ForgotPasswordScreen` (`email`) directly to `ResetPasswordScreen` containing the 6-digit `Pinput` box + New Password + Confirm Password + Resend button (so invalid/expired code errors from Backend can be fixed immediately on the same screen), OR
     - **Option B:** Keep the 2-screen sequence (`ForgotPasswordScreen` → `OtpVerificationScreen` to collect the 6-digit code locally → `ResetPasswordScreen` to submit `{ email, code, newPassword, confirmPassword }` together)?
  2. **`Open Question 2` (OTP Verification with Gmail `user-secrets` Active):** We will configure `dotnet user-secrets` (`EmailSettings:Username` & `EmailSettings:Password`) as you requested without modifying Backend code. During automated Endpoint & Integration Testing, do you prefer:
     - **Option A (`Recommended`):** Verify real Gmail SMTP startup + send 1 real test email to a test inbox you specify, while running the bulk automated endpoint/integration test suite with a temporary process-level `ConsoleEmailSender` env override (leaving your saved `user-secrets` untouched!) so automated tests can read the 6-digit OTP without spamming external addresses, OR
     - **Option B:** Run all tests exclusively through real Gmail SMTP using a real email address you provide and give us the OTP code manually during the test?
