# Module 01 — Authentication & Authorization: Backend Endpoint Testing Report

**Platform Context:** Mobile (Flutter) Integration Track — Backend Verification  
**Module:** 1. Authentication & Authorization (`Module Order: 1 of 11`)  
**Phase:** Phase 5 — Backend Endpoint Testing  
**Date:** 2026-12-21  
**Backend Source Policy:** Strictly read-only (`0` Backend files modified).

---

## 1. Test Execution Overview

- **Target Host:** `http://localhost:5094` (`Herafy.API.dll`, `ASPNETCORE_ENVIRONMENT=Development`).
- **Database:** Local SQL Server `HerafyDb` (all 3 migrations applied, roles `Admin`/`Craftsman`/`Customer` seeded).
- **Email Delivery Evidence:**
  - Verified `SmtpEmailSender` active with configured `dotnet user-secrets` (`EmailSettings:Username`, `EmailSettings:Password`, redacted), and verified live Gmail SMTP `200 OK` on `POST /api/auth/register`.
  - Executed the complete 42-case automated endpoint test harness (`run_endpoint_tests.ps1`, isolated `@herafy-int.test` synthetic accounts) with process-only `ConsoleEmailSender` override (leaving saved `user-secrets` and Backend source untouched) to capture 6-digit OTPs deterministically without emailing synthetic domains.
- **Test Data Cleanup:** All `@herafy-int.test` rows in `Otps`, `AspNetUserRoles`, and `AspNetUsers` were deleted automatically at teardown; existing/seeded database records were untouched.
- **Summary Result:** **42 / 42 scenarios `Passed`** (`0 Failed`, `0 Blocked`) across all **7** in-scope Backend endpoints.

---

## 2. Per-Endpoint Coverage Matrix

| # | Endpoint | Total Scenarios | Passed | Failed | Overall Status |
|---|---|---:|---:|---:|---|
| 1 | `POST /api/auth/register` | 10 (`R1`–`R10`) | 10 | 0 | `Passed` |
| 2 | `POST /api/auth/confirm-email` | 6 (`CE1`–`CE6`) | 6 | 0 | `Passed` |
| 3 | `POST /api/auth/resend-confirmation` | 4 (`RC1`–`RC4`) | 4 | 0 | `Passed` |
| 4 | `POST /api/auth/login` | 6 (`L1`–`L6`) | 6 | 0 | `Passed` |
| 5 | `GET /api/auth/me` | 4 (`M1`–`M4`) | 4 | 0 | `Passed` |
| 6 | `POST /api/auth/forgot-password` | 5 (`FP1`–`FP5`) | 5 | 0 | `Passed` |
| 7 | `POST /api/auth/reset-password` | 7 (`RP1`–`RP7`) | 7 | 0 | `Passed` |
| **Total** | **7 / 7 Endpoints** | **42** | **42** | **0** | **`Passed`** |

---

## 3. Detailed Scenario Results (Redacted — No Secrets or JWTs Logged)

| ID | Endpoint | Scenario | Expected | Actual Result & DB / Header Evidence | Status |
|---|---|---|---|---|---|
| `R1` | `POST /api/auth/register` | Valid `Customer` (`010...`) | `200` + `+20` DB phone + `Customer` role + OTP | `200`, `PhoneNumber=+2010...`, `EmailConfirmed=False`, `Role=Customer`, 6-digit OTP issued | `Passed` |
| `R2` | `POST /api/auth/register` | Valid `Craftsman` (`011...`) | `200` + `Craftsman` role + OTP | `200`, `Role=Craftsman`, 6-digit OTP issued | `Passed` |
| `R3` | `POST /api/auth/register` | Invalid role `"Client"` | `400` | `400` (`ValidationProblemDetails`) | `Passed` |
| `R4` | `POST /api/auth/register` | Disallowed role `"Admin"` | `400` | `400` (`ValidationProblemDetails`) | `Passed` |
| `R5` | `POST /api/auth/register` | Invalid Egyptian phone prefix `019...` | `400` | `400` (`Invalid phone number`) | `Passed` |
| `R6` | `POST /api/auth/register` | Weak password (missing uppercase) | `400` | `400` (`IdentityFailed`) | `Passed` |
| `R7` | `POST /api/auth/register` | Missing/invalid required fields | `400` | `400` (`ValidationProblemDetails`) | `Passed` |
| `R8` | `POST /api/auth/register` | Re-register unconfirmed email during cooldown | `429` + `Retry-After` | `429`, `Retry-After=59` | `Passed` |
| `R9` | `POST /api/auth/register` | Duplicate confirmed email | `409 Conflict` | `409` (`Email already exists`) | `Passed` |
| `R10` | `POST /api/auth/register` | Duplicate confirmed phone | `409 Conflict` | `409` (`Phone number already exists`) | `Passed` |
| `RC1` | `POST /api/auth/resend-confirmation` | Resend during 60s cooldown | `429` + `Retry-After` | `429`, `Retry-After=59` | `Passed` |
| `RC2` | `POST /api/auth/resend-confirmation` | Invalid email format | `400` | `400` | `Passed` |
| `RC3` | `POST /api/auth/resend-confirmation` | Unknown email | `400` | `400` (`No pending account`) | `Passed` |
| `RC4` | `POST /api/auth/resend-confirmation` | Resend after 60s cooldown elapsed | `200` + fresh OTP | `200`, fresh 6-digit OTP issued & previous OTP invalidated | `Passed` |
| `CE1` | `POST /api/auth/confirm-email` | Non-6-digit code format (`"12ab"`) | `400` | `400` | `Passed` |
| `CE2` | `POST /api/auth/confirm-email` | Wrong 6-digit code | `400` | `400` (`Invalid or expired code`) | `Passed` |
| `CE3` | `POST /api/auth/confirm-email` | Valid `Customer` OTP | `200` + DB `EmailConfirmed=True` + `UsedAt` | `200`, `EmailConfirmed=True`, `usedOtps=2` | `Passed` |
| `CE4` | `POST /api/auth/confirm-email` | Reuse confirmed code | `400` | `400` | `Passed` |
| `CE5` | `POST /api/auth/confirm-email` | Valid `Craftsman` OTP | `200` | `200` | `Passed` |
| `CE6` | `POST /api/auth/confirm-email` | 5 failed attempts lockout (6th attempt) | `429` | `429` (`Too many failed attempts`) | `Passed` |
| `L1` | `POST /api/auth/login` | Unconfirmed user | `401` with unconfirmed detail | `401`, `detail="Email is not confirmed. Please confirm your email before logging in."` | `Passed` |
| `L2` | `POST /api/auth/login` | Wrong password | `401` | `401`, `detail="Invalid email or password."` | `Passed` |
| `L3` | `POST /api/auth/login` | Unknown email (anti-enumeration) | `401` identical copy | `401`, `detail="Invalid email or password."` | `Passed` |
| `L4` | `POST /api/auth/login` | Invalid email format | `400` | `400` | `Passed` |
| `L5` | `POST /api/auth/login` | Confirmed `Customer` | `200` + JWT + `Customer` | `200`, `roles=Customer`, JWT present | `Passed` |
| `L6` | `POST /api/auth/login` | Confirmed `Craftsman` | `200` + JWT + `Craftsman` | `200`, `roles=Craftsman`, JWT present | `Passed` |
| `M1` | `GET /api/auth/me` | Missing Authorization header | `401` | `401` | `Passed` |
| `M2` | `GET /api/auth/me` | Invalid/tampered Bearer token | `401` | `401` | `Passed` |
| `M3` | `GET /api/auth/me` | Valid `Customer` JWT | `200` + identity & role | `200`, matching email & `roles=Customer` | `Passed` |
| `M4` | `GET /api/auth/me` | Valid `Craftsman` JWT | `200` + identity & role | `200`, matching email & `roles=Craftsman` | `Passed` |
| `FP1` | `POST /api/auth/forgot-password` | Invalid email format | `400` | `400` | `Passed` |
| `FP2` | `POST /api/auth/forgot-password` | Unknown email (anti-enumeration) | `200` | `200` | `Passed` |
| `FP3` | `POST /api/auth/forgot-password` | Unconfirmed email (no `PasswordReset` OTP) | `200` + `0` `Purpose=2` OTP rows | `200`, `resetOtps=0` | `Passed` |
| `FP4` | `POST /api/auth/forgot-password` | Confirmed `Customer` | `200` + reset OTP issued | `200`, 6-digit OTP issued | `Passed` |
| `FP5` | `POST /api/auth/forgot-password` | Repeat during 60s cooldown | `200` + no extra OTP | `200`, OTP row count unchanged (`3 -> 3`) | `Passed` |
| `RP1` | `POST /api/auth/reset-password` | Mismatched `confirmPassword` | `400` | `400` | `Passed` |
| `RP2` | `POST /api/auth/reset-password` | Invalid code format (`"123"`) | `400` | `400` | `Passed` |
| `RP3` | `POST /api/auth/reset-password` | Wrong 6-digit code | `400` | `400` (`Invalid or expired reset code.`) | `Passed` |
| `RP4` | `POST /api/auth/reset-password` | Weak new password (no uppercase) | `400` Identity error | `400` (`Passwords must have at least one uppercase ('A'-'Z').`) | `Passed` |
| `RP5` | `POST /api/auth/reset-password` | Valid reset payload | `200` | `200` | `Passed` |
| `RP6` | `POST /api/auth/reset-password` | Reuse consumed reset code | `400` | `400` | `Passed` |
| `RP7` | `POST /api/auth/reset-password` | Post-reset login verification | Old=`401`, New=`200` | Old=`401`, New=`200` | `Passed` |

---

## 4. Notable Backend Observations (Read-Only — No Backend Changes Made)

1. **`PasswordResetService` OTP Consumption Order (`RP4` Observation):** `PasswordResetService.ResetPasswordAsync` verifies and marks the `PasswordReset` OTP as used (`Otp.UsedAt = now`) *before* `UserManager.ResetPasswordAsync` validates ASP.NET Identity password complexity. Therefore, submitting a valid 6-digit code with a weak password consumes the code. **Mobile Mitigation:** Align `Validators.newPassword` strictly with Backend Identity rules (`>= 8` chars, uppercase, lowercase, digit) in Flutter so weak passwords are caught before sending the request.
2. **Admin Account Verification (`Not Applicable` for unseeded DB):** `SeedAdmin` is not configured in `appsettings.json`, so no seeded `Admin` credentials exist in `HerafyDb`; `Admin` role isolation on Mobile is verified via `AuthUser`/`UserRole` parsing (`"Admin" -> UserRole.administrator`) and `GoRouter` routing (`/admin-unsupported`).
