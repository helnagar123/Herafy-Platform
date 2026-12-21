# Backend–Frontend Integration (Web): Module 01 — Authentication & Authorization — Phase 1: Awareness Report

**Platform:** Web (`frontend/web` — Next.js `16.4.6`, React `19.3.0`, TypeScript `^5`)  
**Module:** Authentication & Authorization (Order: 1 of 11)  
**Branch:** `dev` (latest commit inspected: `5f57e78 Merge pull request #11 from helnagar123/backend`)  
**Status:** Awareness Completed — Awaiting Decisions & Approval for Phase 2 (Integration Planning)  
**Date:** 2026-12-14  

---

## 1. Repository and `dev` Branch Verification

- **Repository Root (`Confirmed`):** `w:\College - Materials\Graduated project\Herafy\Implementation\herafy-platform`
- **Active Branch (`Confirmed`):** `dev`
- **Backend Merge State (`Confirmed`):** Merged (`5f57e78 Merge pull request #11 from helnagar123/backend`, `1426313`, `71019d7`, `66e2f0f`, `ad3abd7`).
- **Working Tree (`Confirmed`):** 1 modified file preserved: `frontend/web/src/features/authentication/components/forgot-password-flow.tsx` (trailing whitespace).

---

## 2. Selected Module, Order, and Preceding-Module Status

- **Module (`Confirmed`):** Authentication & Authorization (**1 of 11**).
- **Preceding Modules (`Confirmed`):** None. No preceding implementation module blocks Module 01.

---

## 3. Selected Platform and Architecture

- **Platform (`Confirmed`):** Web (`frontend/web`), Next.js `16.4.6` App Router, React `19.3.0`, TypeScript `^5`, Tailwind CSS `4.3.3`, TanStack Query `^5.108.4`, React Hook Form + Zod, Zustand `^5.1.0`, Vitest `^5.1.2`, Playwright `^1.65.1`.
- **Architecture:** Feature-Based Architecture (`src/features/authentication/`), `src/proxy.ts` (Next.js 16), `cacheComponents: true` + `partialPrefetching: true`.

---

## 4. Backend Documentation Reviewed

- **Finding (`Confirmed`):** No dedicated Markdown/agent documentation exists under `backend/`. Backend behavior and contracts were established directly by inspecting `Herafy.API`, `Herafy.Application`, and `Herafy.Infrastructure` source code.

---

## 5. Selected Frontend Documentation Reviewed (Web Only)

Reviewed `frontend/web/agent-docs/Module 00 - Design/` (`HERAFY_WEB_ARCHITECTURE_DESIGN.md`, `HERAFY_DESIGN_SYSTEM.md`) and `frontend/web/agent-docs/Module 01 - Authentication & Authorization/` (`awareness.md`, `planning.md`, `design.md`, `coding.md`, `testing.md`, `AUTHENTICATION-AUTHORIZATION.md`).
- **Key Finding:** Web Module 01 was built and verified against mocked HTTP boundaries using provisional endpoints (`/api/v1/auth/*`) and phone/SMS-only UI references while Backend contracts were still pending.

---

## 6. Previous Integration Documentation Reviewed

- **Confirmed:** None existed yet under `agent-docs/backend-frontend-integration/web/authentication-authorization/`. This is the initial integration record.

---

## 7. Relevant Prior-Module Dependencies and Decisions

- **Confirmed:** No prior implementation modules exist. Shared Design System rules (Arabic-only, RTL, light theme, Tajawal + IBM Plex Sans Arabic, terracotta `#B65D3A` palette) and approved Web routes (`/`, `/register`, `/verify-otp`, `/login`, `/forgot-password`, `/admin/login`, `/client/dashboard`, `/provider/dashboard`, `/admin/dashboard`, `/unauthorized`) apply.

---

## 8. Backend Implementation Status (`Confirmed`)

Inspected `Program.cs`, `RegistrationController.cs`, `AuthController.cs`, `PasswordResetController.cs`, `RegistrationService.cs`, `PasswordResetService.cs`, `AuthService.cs`, `JwtTokenGenerator.cs`, `IdentitySeeder.cs`, `DependencyInjection.cs`, `OtpOptions.cs`, `PhoneNumberHelper.cs`, `Roles.cs`, and all Auth DTOs:

- **Database & Identity:** EF Core SQL Server (`ApplicationDbContext`) with ASP.NET Core Identity (`ApplicationUser`, `IdentityRole`: `Admin`, `Customer`, `Craftsman`), `RequireUniqueEmail = true`, password policy (`RequiredLength = 8`, `RequireLowercase = true`, `RequireDigit = true`, `RequireUppercase = false`, `RequireNonAlphanumeric = false`).
- **OTP & Email/SMS Senders:** `OtpOptions` (`CodeLength = 6`, `ExpiryMinutes = 5`, `MaxFailedAttempts = 5`, `ResendCooldownSeconds = 60`). Email confirmation and Password Reset both send 6-digit OTPs via `IEmailSender` (`ConsoleEmailSender` when SMTP is not configured).
- **JWT Authentication:** `JwtBearer` using `JwtSettings` (`Bearer` token in `Authorization` header; role claim type `"role"`). No refresh-token endpoint or cookie session is implemented.
- **CORS:** `Herafy.API/Program.cs` currently has **no CORS policy configured**.
- **Migrations:** `InitialCreate`, `AddOtp`, `OtpDestinationForEmail` exist under `Herafy.Infrastructure/Persistence/Migrations/`.

---

## 9. Selected Frontend Implementation and UI Status (`Confirmed`)

- Web has complete Arabic RTL UI pages, forms, Zod schemas, `apiClient`, `AuthProvider`, `src/proxy.ts`, `AuthGuard`, and role dashboard shells, currently wired to provisional `/api/v1/auth/*` placeholders and phone-only/SMS UI assumptions.

---

## 10. Existing Backend API Endpoints vs Frontend Consumers

| Backend Method & Route | Backend Request DTO | Backend Response DTO / Status | Current Web Consumer Status |
|---|---|---|---|
| `POST /api/auth/register` | `{ fullName, email, phoneNumber, password, role }` (`Customer` \| `Craftsman`) | `200` `{ message, email }` | **Mismatch:** Web calls `/api/v1/auth/register` with `{ role, phoneNumber, password, confirmPassword }` (missing `fullName`, `email`, and sends `Client`/`ServiceProvider`) |
| `POST /api/auth/confirm-email` | `{ email, code }` | `200` `{ message }` | **Mismatch:** Web calls `/api/v1/auth/verify-otp` with `{ phoneNumber, code, purpose }` |
| `POST /api/auth/resend-confirmation` | `{ email }` | `200` `{ message, email }` | **Mismatch:** Web calls `/api/v1/auth/resend-otp` with `{ phoneNumber, purpose }` |
| `POST /api/auth/login` | `{ email, password }` | `200` `{ token, expiresAt, userId, fullName, email, roles }` | **Mismatch:** Web calls `/api/v1/auth/login` with `{ phoneNumber, password, rememberMe }`, expects `{ accessToken, user }` |
| `GET /api/auth/me` | `Authorization: Bearer <token>` | `200` `{ userId, fullName, email, roles }` | **Mismatch:** Web calls `/api/v1/auth/me`, expects `AuthUser` |
| `POST /api/auth/forgot-password` | `{ email }` | `200` `{ message }` | **Mismatch:** Web calls `/api/v1/auth/forgot-password` with `{ phoneNumber }` |
| `POST /api/auth/reset-password` | `{ email, code, newPassword, confirmPassword }` | `200` `{ message }` | **Mismatch:** Web expects intermediate OTP verify step + `resetToken`, calls `/api/v1/auth/reset-password` |
| *(None)* | — | — | Web has provisional `ADMIN_LOGIN`, `REFRESH`, `LOGOUT` endpoints with no Backend routes |

---

## 11. Business Logic Ownership & Conflicts

1. **Email vs Phone/SMS Authentication (`Conflict` — High Impact):**
   - Backend is **Email-centric** (`fullName` + `email` + `phoneNumber` on register; **Email 6-digit OTP** for confirmation; **Email + Password** for login; **Email + 6-digit OTP** for password reset).
   - Web Frontend was built as **Phone + SMS-only** (no `fullName` or `email` on register/login/forgot-password).
2. **Role Identifiers (`Conflict`):**
   - Backend uses `Customer`, `Craftsman`, `Admin` (`Roles.cs`) in `roles: string[]`.
   - Web uses `Client`, `ServiceProvider`, `Administrator` (`UserRole`).
3. **Admin Login (`Conflict` / Missing Endpoint):**
   - Backend uses `POST /api/auth/login` for all roles (including `Admin`). Web `/admin/login` currently calls `/api/v1/auth/admin/login`.
4. **Forgot Password Step Sequence (`Conflict`):**
   - Backend verifies the 6-digit reset OTP inside `POST /api/auth/reset-password` (no standalone verify-reset-otp endpoint). Web `/forgot-password` currently expects a separate OTP verification API call before Step 3 (New Password).
5. **JWT Refresh / Logout (`Confirmed`):**
   - Backend issues a single JWT `Token` (`ExpiresAt`) with no `/refresh` or `/logout` endpoint; `apiClient` 401 refresh hook and `logout()` must handle stateless JWT cleanly without failing on missing endpoints.
6. **Error Envelope (`Conflict`):**
   - Backend returns RFC 7807 `ProblemDetails` / `ValidationProblemDetails` (`title`, `detail`, `errors`) rather than custom `code` fields (`INVALID_CREDENTIALS`, etc.).

---

## 12. Known Bugs, Technical Debt, and Regression Risks

- **CORS Missing in `Herafy.API/Program.cs` (`Confirmed` Blocker for Direct Browser Requests):** No CORS policy is registered for `http://localhost:3000`.
- **OTP Validation Copy Drift:** Backend `OtpOptions` uses `ExpiryMinutes = 5` and `MaxFailedAttempts = 5`, whereas Web error copy mentions `3 دقائق` / `15 دقيقة`.

---

## 13. Missing Documentation, Unclear Contracts, and Open Questions

1. **Email + FullName vs Phone/SMS (`Conflict` — Decision Required):**
   - Since Backend is the source of truth (`Skill §3.1`) and already implements Email confirmation + Email login + Email password reset (`RegisterDto`, `LoginRequest`, `ConfirmEmailDto`, `ForgotPasswordDto`, `ResetPasswordDto`), confirm updating Web UI forms & copy (`/register` adding `الاسم الكامل` + `البريد الإلكتروني` alongside `رقم الهاتف المصري`; `/login`, `/verify-otp`, `/forgot-password` using `البريد الإلكتروني` and Email OTP copy) to match Backend.
2. **Admin Login (`/admin/login`) (`Proposal`):**
   - Confirm having `/admin/login` call `POST /api/auth/login` with `{ email, password }` and verify `roles.includes("Admin")` (rejecting non-admin users on that portal).
3. **Forgot Password Step 2 OTP (`Proposal`):**
   - Since Backend has no standalone verify-reset-otp endpoint, confirm having Step 2 collect the 6-digit OTP locally and pass `{ email, code, newPassword, confirmPassword }` to `POST /api/auth/reset-password` in Step 3 (returning to Step 2 with error feedback if Backend rejects the code).
4. **CORS Configuration (`Proposal`):**
   - Confirm adding an explicit CORS policy in `Herafy.API` for the local Web origin (`http://localhost:3000`, `https://localhost:3000`) rather than leaving `Herafy.API` unreachable from the browser.

---

## 14. Readiness Assessment and Blockers

- **Readiness:** Backend code and Web code are both present on `dev`. Integration cannot proceed to Planning/Coding until the 4 contract/architecture decisions in Section 13 are confirmed and Phase 1 Awareness is approved.
