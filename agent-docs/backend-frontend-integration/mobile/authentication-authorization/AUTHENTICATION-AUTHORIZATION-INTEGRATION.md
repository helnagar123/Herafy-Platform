# Module 01 — Authentication & Authorization: Mobile Integration Record (Cumulative)

**Module:** 1. Authentication & Authorization (`Module Order: 1 of 11`)  
**Frontend Platform:** Mobile (Flutter — `frontend/mob`)  
**Repository / Branch:** `d:\harfey_dev\Herafy-Platform` (`dev` @ `fe30897`, synchronized with `origin/dev`)  
**Overall Integration Status:** `Passed with Accepted Risks` *(Approved by user on 2026-12-21 — all 7 Backend endpoints, all live Mobile-to-Backend HTTP journeys, UI/UX verification, `dart analyze`, and 56+3 Flutter tests passed; 2 documented limitations accepted)*  
**Backend Source Policy:** Initially read-only (`0` edits in initial run); subsequently updated **strictly for Password Reset ONLY** on 2026-12-21 upon explicit user approval (`POST /api/auth/verify-reset-code` + `BE-OBS-01` OTP consumption fix; zero schema/migration changes, zero changes to Register/Confirm/Login/`/me`).  
**Last Updated:** 2026-12-21

---

## 1. Integration Scope & Exclusions

- **Included:** Local `dotnet user-secrets` configuration for `EmailSettings`, Backend environment & SQL Server `HerafyDb` verification, direct HTTP endpoint testing for all 7 Module 1 Auth endpoints, complete Flutter Mobile contract alignment (models, API client, validators, repository, controller, router, 10 screens, Android debug cleartext manifest), live Flutter-to-Backend E2E testing against `http://localhost:5094`, Light & Warm Dark UI/UX verification, bug fixing (`INT-DEF-01`–`INT-DEF-05`), and regression verification.
- **Excluded / Untouched:** `backend/**` (strict user constraint: zero Backend edits), `frontend/web/**`, `agent-docs/backend-frontend-integration/web/**`, `frontend/mob/lib/features/home/**`, untracked nested folders, Module 2+ features, and Git merge/push operations.

---

## 2. Backend Endpoint Coverage & Mobile Consumer Summary (7 / 7 Verified)

| # | Method & Route | Direct Endpoint Tests | Mobile Consumer | Final Mapping Status |
|---|---|---|---|---|
| 1 | `POST /api/auth/register` | 10 / 10 `Passed` (`R1`–`R10`) | `RegisterScreen` → `AuthController.register` → `RemoteAuthRepository.register` | `Matched and Integrated` |
| 2 | `POST /api/auth/confirm-email` | 6 / 6 `Passed` (`CE1`–`CE6`) | `OtpVerificationScreen` → `AuthController.verifyEmailOtp` → `RemoteAuthRepository.confirmEmail` | `Matched and Integrated` |
| 3 | `POST /api/auth/resend-confirmation` | 4 / 4 `Passed` (`RC1`–`RC4`) | `OtpVerificationScreen` & `LoginScreen` recovery CTA → `RemoteAuthRepository.resendConfirmation` | `Matched and Integrated` |
| 4 | `POST /api/auth/login` | 6 / 6 `Passed` (`L1`–`L6`) | `LoginScreen` → `AuthController.login` → `RemoteAuthRepository.login` | `Matched and Integrated` |
| 5 | `GET /api/auth/me` | 4 / 4 `Passed` (`M1`–`M4`) | `SplashScreen` → `AuthController.restoreSession` → `RemoteAuthRepository.getCurrentUser` | `Matched and Integrated` |
| 6 | `POST /api/auth/forgot-password` | 5 / 5 `Passed` (`FP1`–`FP5`) | `ForgotPasswordScreen` & `ResetPasswordScreen` resend → `RemoteAuthRepository.requestPasswordReset` | `Matched and Integrated` |
| 7 | `POST /api/auth/verify-reset-code` | 7 / 7 `Passed` (`VRC1`–`VRC7`) | `ResetPasswordScreen` Stage 1 (`Pinput` auto-verify) → `AuthController.verifyResetCode` → `RemoteAuthRepository.verifyResetCode` | `Matched and Integrated` |
| 8 | `POST /api/auth/reset-password` | 8 / 8 `Passed` (`RP1`–`RP7`, `RP4B`) | `ResetPasswordScreen` Stage 2 (`PasswordStrengthIndicator` + new password) → `AuthController.resetPassword` → `RemoteAuthRepository.resetPassword` | `Matched and Integrated` |

---

## 3. Approved Business Logic & Contract Decisions

1. **Backend Source of Truth (Zero Backend Edits):** Mobile aligned 100% to authoritative `Herafy.API` email-based authentication, `"Customer"` / `"Craftsman"` / `"Admin"` wire roles, flat `AuthResponse` / `CurrentUserResponse`, stateless local JWT logout, and ASP.NET Identity password policy (`>= 8`, uppercase, lowercase, digit).
2. **Unified `ResetPasswordScreen` (`Approved Decision A2`):** After `ForgotPasswordScreen`, Mobile navigates directly to unified `ResetPasswordScreen` (6-digit waving-box `Pinput` + 60s resend cooldown + New Password + Confirm Password) matching Backend's atomic `POST /api/auth/reset-password` endpoint.
3. **Gmail SMTP `user-secrets` + Automated OTP Isolation (`Approved Decision A3`):** `EmailSettings:Username` and `EmailSettings:Password` configured via `dotnet user-secrets` (outside repo, values redacted); real `SmtpEmailSender` activation & live Gmail SMTP `200 OK` verified; automated synthetic `@herafy-int.test` endpoint and live Flutter integration suites ran with process-local `ConsoleEmailSender` override and full DB cleanup.

---

## 4. Verification Summary

- **Direct Backend Endpoints:** **42 / 42 Passed** (`0 Failed`) across all 7 endpoints + SQL Server DB assertions.
- **Live Flutter-to-Backend Functional & UI Integration (`RUN_LIVE_INTEGRATION=true`):** **3 / 3 Passed** (`J1+J4+J5` Customer full lifecycle + `/me` restore + Forgot/Reset + tampered `401`; `J2+J3` Craftsman + `401` unconfirmed recovery + `429 Retry-After` sync + `409 Conflict`; full live `MyApp` + `GoRouter` + `Pinput` + `ClientShellScreen` UI E2E against `http://localhost:5094`).
- **Offline Flutter Unit / Widget / Router / Responsive / Theme / Regression Suite:** **56 / 56 Passed** (`+56 ~3`, `exit code 0`), including Light & Warm Dark Mode, Silk Arch Curtain, zero-jitter waving-box `Pinput`, `375×667` / `412×915` / `375×420` viewports, and untouched `HomeState`/`HomeController` regression tests.
- **Static Analysis & Formatting:** `dart analyze Herafy-Platform\frontend\mob` → **`No issues found!`**; `dart format` clean; `git diff --stat -- backend` → **`0` files modified**.

---

## 5. Defects Fixed & Remaining Limitations

- **Defects Resolved in Mobile (`5 / 5`):** `INT-DEF-01` (email/OTP/fullName/unified reset alignment), `INT-DEF-02` (`Customer`/`Craftsman`/`Admin` roles, flat `AuthResponse`, live `/api/auth/me` restore), `INT-DEF-03` (`409 Conflict`, `429 Retry-After`, `401` unconfirmed vs invalid, Identity password validator), `INT-DEF-04` (`PopScope` `Router` rebuild re-entrancy & `LoginScreen` prefill listener), `INT-DEF-05` (debug `AndroidManifest.xml` cleartext HTTP for emulator `10.0.2.2:5094`).
- **Read-Only Backend Advisories (Not Modified):** `BE-OBS-01` (`PasswordResetService` consumes OTP before Identity password complexity check — mitigated proactively via Mobile validator), `BE-OBS-02` (`NU1903` warning on `Microsoft.Bcl.Cryptography 10.0.2`).
- **Accepted Risks / Unexecuted Items:**
  1. Physical/emulated Android device manual smoke check (TalkBack, real IME keyboard, Android Keystore, `10.0.2.2:5094`) — `Not Run` in automated host session.
  2. Live `Admin` login — `Not Run` because `SeedAdmin` is not configured in local `appsettings.json` (verified via automated unit & `GoRouter` tests).
- **Module Implementation Status Note:** Passing this Mobile integration run does **not** automatically flip the separate Frontend implementation record (`frontend/mob/agent-docs/Module 01 - Authentication & Authorization/AUTHENTICATION-AUTHORIZATION.md`) to `Completed`; that remains subject to explicit user approval under the development workflow.

---

## 6. Integration Phase Documents

- [awareness.md](./awareness.md) — Phase 1: Repository (`dev`), Backend & Mobile code audit, and mismatch discovery (`M1`–`M8`).
- [planning.md](./planning.md) — Phase 2: Approved integration plan, business journeys (`J1`–`J7`), endpoint coverage, and acceptance criteria (`INT-AC-01`–`INT-AC-12`).
- [environment-setup.md](./environment-setup.md) — Phase 3: SDK versions, redacted `dotnet user-secrets`, `SmtpEmailSender` check, SQL Server `HerafyDb` migrations, and OpenAPI health check.
- [contract-mapping.md](./contract-mapping.md) — Phase 4: Complete 7-endpoint Backend-to-Mobile contract comparison and business logic ownership map.
- [endpoint-testing.md](./endpoint-testing.md) — Phase 5: Direct HTTP testing matrix (**42 / 42 Passed**) with DB persistence assertions.
- [integration-testing.md](./integration-testing.md) — Phase 6: Real Flutter-to-Backend live HTTP integration journeys (**3 / 3 Passed**).
- [ui-verification.md](./ui-verification.md) — Phase 7: All 10 screens verified across Light & Warm Dark Mode, Silk Arch Curtain, waving-box `Pinput`, RTL/LTR, and 3 Android viewports.
- [bug-fixing.md](./bug-fixing.md) — Phase 8: Complete root-cause log for `INT-DEF-01`–`INT-DEF-05` and read-only Backend advisories `BE-OBS-01`–`BE-OBS-02`.
- [regression-testing.md](./regression-testing.md) — Phase 9: Final regression verification (`dart analyze` 0 issues, `56/56` + `3/3` live tests, `0` Backend edits) and final acceptance matrix.

---

## 7. Integration History & Approval State

| Date | Run | Platform | Status | Approval State |
|---|---|---|---|---|
| 2026-12-21 | Initial Post-Merge Integration (Read-Only Backend) | Mobile (Flutter) | `Passed with Accepted Risks` | `Approved` |
| 2026-12-21 | Approved Password-Reset-Only Enhancement (`POST /api/auth/verify-reset-code`, `BE-OBS-01` fix, 2-stage verified Mobile & Web reset, `PasswordStrengthIndicator`, Android 16 `Pinput` paste fix) | Backend + Mobile + Web | `Passed` (`50/50` Backend, `59/59` + `3/3` live Mobile, `21/21` Web + `typecheck`/`lint`) | `Verified Live` |
