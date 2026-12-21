# Backend–Frontend Integration (Web): Module 01 — Phase 4: Contract & Business Logic Mapping

**Platform:** Web (`frontend/web`)  
**Backend:** `backend/Herafy.API`  
**Date:** 2026-12-14  

---

## 1. Backend Endpoint Inventory & Web Consumer Mapping

| # | Backend Endpoint | Auth | Request DTO | Response / Status | Web Consumer | Mapping Status |
|---|---|---|---|---|---|---|
| **1** | `POST /api/auth/register` | `[AllowAnonymous]` | `RegisterDto` `{ fullName, email, phoneNumber, password, role }` (`"Customer"` \| `"Craftsman"`) | `200` `{ message, email }`; `400` `ProblemDetails`/`ValidationProblemDetails`; `409` Conflict; `429` + `Retry-After` | `RegisterForm` → `useRegisterMutation` → `authService.register` | `Matched and Integrated` |
| **2** | `POST /api/auth/confirm-email` | `[AllowAnonymous]` | `ConfirmEmailDto` `{ email, code }` (`^\d{6}$`) | `200` `{ message }`; `400` Invalid/Expired; `429` TooManyAttempts | `OtpVerificationCard` (`purpose="registration"`) → `useConfirmEmailMutation` → `authService.confirmEmail` | `Matched and Integrated` |
| **3** | `POST /api/auth/resend-confirmation` | `[AllowAnonymous]` | `ResendConfirmationDto` `{ email }` | `200` `{ message, email }`; `400` NoPendingAccount; `429` + `Retry-After` | `OtpVerificationCard` & `LoginForm` recovery CTA → `useResendConfirmationMutation` → `authService.resendConfirmation` | `Matched and Integrated` |
| **4** | `POST /api/auth/login` | `[AllowAnonymous]` | `LoginRequest` `{ email, password }` | `200` `{ token, expiresAt, userId, fullName, email, roles }`; `401` `ProblemDetails` | `LoginForm` (`useLoginMutation`) & `AdminLoginForm` (`useAdminLoginMutation`) → `authService.login` | `Matched and Integrated` |
| **5** | `GET /api/auth/me` | `[Authorize]` (Bearer JWT) | `Authorization: Bearer <token>` | `200` `{ userId, fullName, email, roles }`; `401` | `AuthProvider` mount verification → `authService.getCurrentUser` | `Matched and Integrated` |
| **6** | `POST /api/auth/forgot-password` | `[AllowAnonymous]` | `ForgotPasswordDto` `{ email }` | `200` `{ message }`; `400` `ProblemDetails`/`ValidationProblemDetails` | `ForgotPasswordFlow` Step 1 & Step 2 resend → `useForgotPasswordMutation` → `authService.forgotPassword` | `Matched and Integrated` |
| **7** | `POST /api/auth/reset-password` | `[AllowAnonymous]` | `ResetPasswordDto` `{ email, code, newPassword, confirmPassword }` | `200` `{ message }`; `400` `ProblemDetails`/`ValidationProblemDetails` | `ForgotPasswordFlow` Step 3 → `useResetPasswordMutation` → `authService.resetPassword` | `Matched and Integrated` |

---

## 2. Role, Error & Validation Mapping

### 2.1 Role Mapping (`route-helpers.ts`)
- `toBackendRole`: `"Client"` → `"Customer"`, `"ServiceProvider"` → `"Craftsman"`.
- `fromBackendRoles`: `"Admin"` → `"Administrator"`, `"Craftsman"` → `"ServiceProvider"`, `"Customer"` → `"Client"`.

### 2.2 Error Response Mapping (`api-client.ts` + `auth.error-mapper.ts`)
- `apiClient` parses both `application/json` and `application/problem+json` (`title`, `detail`, `errors`) and extracts the `Retry-After` header.
- `401` containing `"not confirmed"` → `"PHONE_NOT_VERIFIED"` (renders warning alert + `إرسال رمز التحقق` CTA calling `resend-confirmation`).
- `401` containing `"invalid email or password"` → `"INVALID_CREDENTIALS"`.
- `429` → `"RATE_LIMITED"` (surfaces `retryAfterSeconds` when `Retry-After` is present).
- `400` / `409` containing `"invalid or expired"` → `"OTP_INVALID"`; other `400`/`409` → `"VALIDATION_ERROR"` displaying Backend `detail` and mapping `fieldErrors` onto React Hook Form fields.

---

## 3. Business Logic Ownership Map

| Business Rule | Backend Owner | Frontend Role |
|---|---|---|
| Egyptian phone normalization (`+201XXXXXXXXX`) | `PhoneNumberHelper.TryNormalize` | Client usability check accepting `01X` / `+201X` / `00201X` |
| Password complexity (min 8, lowercase, digit) | ASP.NET Identity (`DependencyInjection.cs`) | Matching Zod usability feedback; Backend remains authoritative |
| Mutually exclusive `Customer` / `Craftsman` registration | `RegistrationService` + `RegisterDto` `[AllowedValues]` | Radio cards; Admin excluded from `/register` |
| Email confirmation OTP (6 digits, 5-min expiry, 5 max attempts, 60s cooldown) | `OtpService` + `OtpOptions` | 6-digit `OtpInput` + countdown display; Backend enforces expiry/attempts |
| JWT generation, expiry, and role claims (`sub`, `role`) | `JwtTokenGenerator` + `AuthService` | Stores JWT via `sessionStorageAdapter`, attaches `Bearer` header, validates via `/api/auth/me` |
| Password reset verification & update | `PasswordResetService` | Collects OTP in Step 2, submits `{ email, code, newPassword, confirmPassword }` in Step 3 |
