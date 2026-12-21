# Backend–Frontend Integration (Web): Module 01 — Authentication & Authorization — Phase 2: Integration Planning

**Platform:** Web (`frontend/web` — Next.js `16.4.6`, React `19.3.0`, TypeScript `^5`)  
**Backend:** `backend/Herafy.API` (.NET 10, ASP.NET Core Identity, EF Core SQL Server, JWT Bearer)  
**Module:** Authentication & Authorization (Order: 1 of 11)  
**Branch:** `dev`  
**Approval State:** Draft — Pending User Approval to Proceed to Phase 3 (Environment Setup & Execution)  
**Date:** 2026-12-14  

---

## 1. Scope and Exclusions

### 1.1 Approved Integration Decisions (from Phase 1 Awareness)
1. **Align Web UI & Flows to Backend (`Approved Decision`):** Update Web `/register` (`الاسم الكامل` + `البريد الإلكتروني` + `رقم الهاتف المصري`), `/verify-otp` (Email 6-digit OTP confirmation), `/login` (`البريد الإلكتروني` + `كلمة المرور`), and `/forgot-password` (`البريد الإلكتروني` + Email OTP) to match Backend as the single source of truth.
2. **Admin Login (`/admin/login`) (`Approved Decision`):** Keep `/admin/login` as a dedicated Admin login page calling `POST /api/auth/login` with `{ email, password }` and verifying `roles.includes("Admin")`.
3. **Forgot Password Step 2 (`Approved Decision`):** Collect the 6-digit OTP in Step 2 and submit `{ email, code, newPassword, confirmPassword }` to `POST /api/auth/reset-password` in Step 3 (returning to Step 2 with clear error feedback if Backend rejects the code).
4. **CORS Configuration (`Approved Decision`):** Add an explicit CORS policy in `Herafy.API` allowing the local Web origin (`http://localhost:3000`).

### 1.2 In Scope
- Aligning Backend CORS (`Herafy.API/Program.cs` & `appsettings*.json`) for Web local development.
- Updating Web API endpoints, DTOs, role mapper (`Customer` ↔ `Client`, `Craftsman` ↔ `ServiceProvider`, `Admin` ↔ `Administrator`), `ProblemDetails` / `ValidationProblemDetails` error mapper, Zod schemas, `AuthProvider` (`/api/auth/me` hydration + stateless JWT logout), and auth UI forms/copy.
- Local environment setup (SQL Server DB readiness/migrations, `Herafy.API` + `Next.js` startup, `NEXT_PUBLIC_API_BASE_URL` configuration).
- Direct Backend endpoint testing of all 7 `/api/auth/*` endpoints.
- Real end-to-end Web ↔ `Herafy.API` ↔ SQL Server functional integration testing and UI/UX verification across all auth journeys and role dashboards.
- Fixing confirmed in-scope defects and running regression checks (`typecheck`, `lint`, `build`, Vitest, Playwright).

### 1.3 Out of Scope (`Out of Scope`)
- Mobile (`frontend/mob`) integration (separate track).
- Module 02+ features inside dashboards (profiles/KYC, services, requests, AI calculator, admin user management).
- Inventing Backend refresh-token or SMS endpoints not present in `Herafy.API`.
- Modifying unrelated Backend domain entities or migrations.

---

## 2. Module & Platform Context

- **Module Order:** 1 of 11 (`Authentication & Authorization`); no preceding modules.
- **Role Mapping:**
  - Backend `"Customer"` → Web `"Client"` → `/client/dashboard`
  - Backend `"Craftsman"` → Web `"ServiceProvider"` → `/provider/dashboard`
  - Backend `"Admin"` → Web `"Administrator"` → `/admin/dashboard`
  - Client (`Customer`) and Service Provider (`Craftsman`) remain mutually exclusive.

---

## 3. Business Journey Map

| Journey | Entry & User Action | Frontend Flow & API Call | Backend Behavior & Persistence | Expected UI Outcome |
|---|---|---|---|---|
| **J1: Registration → Email OTP → Login** | Guest on `/register` selects `Customer`/`Craftsman`, enters `fullName`, `email`, `phoneNumber`, `password`, `confirmPassword` | `POST /api/auth/register` → navigates to `/verify-otp?email=...&flow=register`; user enters 6 digits → auto-submits `POST /api/auth/confirm-email` | Creates `ApplicationUser` (`EmailConfirmed=false`), assigns role in `AspNetUserRoles`, issues 6-digit `Otp` (`EmailConfirmation`), sends email; `confirm-email` sets `EmailConfirmed=true` | Animated progress Stage 1 → 2 → 3; success feedback then redirects to `/login?confirmed=1` (since Backend `confirm-email` does not issue JWT) |
| **J2: Resend Confirmation** | User on `/verify-otp` clicks `إعادة إرسال الرمز` after cooldown | `POST /api/auth/resend-confirmation` (`{ email }`) | Issues new 6-digit OTP or returns `429` with `Retry-After` header | Resets OTP boxes, restarts cooldown timer, or shows cooldown warning |
| **J3: Client / Provider Login** | User on `/login` enters `email`, `password`, `rememberMe` | `POST /api/auth/login` → stores JWT + hydrates `GET /api/auth/me` | Validates credentials & `EmailConfirmed`, returns `{ token, expiresAt, userId, fullName, email, roles }` | Redirects to `/client/dashboard` or `/provider/dashboard` (or rejects `Admin` on public `/login` directing to `/admin/login`) |
| **J4: Unconfirmed Email Recovery** | Unconfirmed user attempts `/login` | `POST /api/auth/login` returns `401` (`"Email is not confirmed..."`) | Rejects login without token | Shows warning `FormAlert` with CTA `إرسال رمز التحقق` → calls `resend-confirmation` & navigates to `/verify-otp` |
| **J5: Separate Admin Login** | Admin on `/admin/login` enters `email`, `password` | `POST /api/auth/login` → checks `roles.includes("Admin")` | Returns JWT with `"Admin"` role | Redirects to `/admin/dashboard`; non-admin accounts are rejected and not persisted |
| **J6: Forgot & Reset Password** | User on `/forgot-password` enters `email` → enters 6-digit OTP → enters `newPassword` + `confirmNewPassword` | Step 1: `POST /api/auth/forgot-password`; Step 2: stores 6-digit `code` locally; Step 3: `POST /api/auth/reset-password` | `forgot-password` issues `PasswordReset` OTP; `reset-password` verifies OTP & updates Identity password hash | Step 4 success card → CTA to `/login`; if `reset-password` rejects OTP, returns to Step 2 with error alert |
| **J7: Protected Routes, `/me` & Logout** | Authenticated/unauthenticated user visits `/client/dashboard`, `/provider/dashboard`, `/admin/dashboard` | `src/proxy.ts` + `AuthGuard` + `GET /api/auth/me` on session hydration; `logout()` clears local JWT & role cookie | `GET /api/auth/me` validates Bearer JWT and returns current identity/roles | Unauthenticated → `/login` or `/admin/login`; wrong role → `/unauthorized`; logout → `/login` or `/admin/login` |

---

## 4. Endpoint Coverage Plan

### 4.1 In-Scope Backend Endpoints (7 Endpoints)
1. `POST /api/auth/register` — happy path (`Customer` & `Craftsman`), invalid phone, invalid role, duplicate confirmed email (`409`), duplicate confirmed phone (`409`), unconfirmed resend cooldown (`429`), Identity password validation (`400`).
2. `POST /api/auth/confirm-email` — valid 6-digit code (`200`), invalid/expired code (`400`), too many attempts (`429`), already confirmed (`400`).
3. `POST /api/auth/resend-confirmation` — valid unconfirmed email (`200`), cooldown active (`429` + `Retry-After`), unknown/already-confirmed email (`400`).
4. `POST /api/auth/login` — valid `Customer`, `Craftsman`, `Admin` (`200` + JWT), wrong password/unknown email (`401`), unconfirmed email (`401`), missing/invalid fields (`400`).
5. `GET /api/auth/me` — valid Bearer token (`200` + `{ userId, fullName, email, roles }`), missing/invalid/expired token (`401`).
6. `POST /api/auth/forgot-password` — existing confirmed email (`200` + OTP persisted), unknown/unconfirmed email (`200` non-enumerating), invalid email format (`400`).
7. `POST /api/auth/reset-password` — valid email + OTP + matching password (`200` + password updated, verified by login), invalid/expired OTP (`400`), mismatched passwords (`400`), weak password (`400`).

---

## 5. UI/UX Verification Plan

- Verify all updated auth forms (`/register`, `/verify-otp`, `/login`, `/admin/login`, `/forgot-password`) and dashboards (`/client/dashboard`, `/provider/dashboard`, `/admin/dashboard`, `/unauthorized`) against `HERAFY_DESIGN_SYSTEM.md` and approved Module 01 animations.
- Verify Arabic RTL (`dir="rtl"`), LTR isolation on `email` / `phoneNumber` / 6-digit `OtpInput`, loading/disabled states, Backend `ProblemDetails` / `ValidationProblemDetails` error rendering, and responsive viewports (`375px`, `768px`, `1440px`).

---

## 6. File Impact Analysis (Provisional)

| Category | Path | Reason |
|---|---|---|
| `Read` | `backend/Herafy.API/appsettings*.json`, `Herafy.API/Properties/launchSettings.json`, `Herafy.Infrastructure/Persistence/*` | Inspect local URLs, DB connection, and OTP/JWT settings |
| `Modify` | `backend/Herafy.API/Program.cs` | Add CORS policy for `http://localhost:3000` |
| `Modify` | `frontend/web/src/lib/api/{api-endpoints,api-client}.ts` | Wire real `/api/auth/*` routes, stateless JWT handling, `ProblemDetails` parsing |
| `Modify` | `frontend/web/src/features/authentication/{types,schemas,services,hooks,context,components}/*` | Align DTOs, role mapping (`Customer`/`Craftsman`/`Admin`), Email+FullName+Phone forms, OTP confirm-email flow, Forgot Password 3-step submission |
| `Modify` | `frontend/web/src/app/(auth)/verify-otp/page.tsx` & `frontend/web/src/components/shared/*` | Add `EmailInput` (or shared email input styling) and Email OTP copy |
| `Create` | `frontend/web/.env.local` (gitignored, no secrets) | Set `NEXT_PUBLIC_API_BASE_URL=http://localhost:5094` (verify `.gitignore` covers `.env*`) |
| `Modify` | `frontend/web/src/features/authentication/__tests__/*`, `tests/integration/*`, `tests/e2e/*` | Update unit/component/integration tests to match real Backend DTOs + add real Backend E2E verification |
| `Create` | `agent-docs/backend-frontend-integration/web/authentication-authorization/*.md` | Integration phase documents (`environment-setup.md`, `contract-mapping.md`, `endpoint-testing.md`, `integration-testing.md`, `ui-verification.md`, `bug-fixing.md`, `regression-testing.md`, `AUTHENTICATION-AUTHORIZATION-INTEGRATION.md`) |
| `Avoid` | `frontend/mob/*`, `frontend/web/agent-docs/*` (do not overwrite Frontend source docs), unrelated Backend domain modules | Out of scope / owned by other workflows |

---

## 7. Acceptance Criteria

1. **Backend Endpoints:** All 7 `/api/auth/*` endpoints pass direct HTTP testing for happy path, validation, error statuses, and DB persistence.
2. **Real Registration & Email OTP:** Registering a `Customer` or `Craftsman` on `/register` persists the user in SQL Server, issues an OTP, confirms via `/verify-otp` (`confirm-email`), and allows login afterward.
3. **Real Login & Role Dashboards:** Logging in via `/login` (`Customer` or `Craftsman`) or `/admin/login` (`Admin`) receives a real Backend JWT, hydrates `/api/auth/me`, and navigates to the matching role dashboard (`/client/dashboard`, `/provider/dashboard`, `/admin/dashboard`).
4. **Role Isolation:** `Customer` / `Craftsman` cannot access `/admin/dashboard` (routed to `/unauthorized`), `Admin` cannot log in as `Customer`/`Craftsman` on `/login`, and cross-role dashboard access returns `/unauthorized`.
5. **Real Forgot/Reset Password:** `/forgot-password` sends an OTP via `forgot-password`, resets the password via `reset-password`, and the new password works on `/login`.
6. **UI/UX & Checks:** All updated forms render cleanly in Arabic RTL (`375px`, `768px`, `1440px`) with real Backend validation/error messages; `typecheck`, `lint`, `build`, and Vitest pass.

---

## 8. Test Strategy and Tools

- **Backend Endpoint Testing:** Direct HTTP requests (`Invoke-RestMethod` / PowerShell / `Herafy.API.http`) against running `Herafy.API` + SQL Server, reading dev OTP codes from `Herafy.API` console logs (`ConsoleEmailSender`) without exposing secrets in docs.
- **Web Automated Tests:** Vitest (`npm run test`) for updated schemas, mappers, and components; Playwright (`npm run test:e2e`) and live browser verification against running `Herafy.API` + `Next.js`.
- **Static & Build:** `npm run typecheck`, `npm run lint`, `npm run build`, `dotnet build`.

---

## 9. Risks, Dependencies, and Mitigations

| Risk | Severity | Mitigation |
|---|---|---|
| SQL Server LocalDB/instance or EF migrations not applied locally | High | Verify connection string and `dotnet ef database update` status in Phase 3 Environment Setup (never drop/reset without approval). |
| Reading Email OTP codes during local E2E testing when SMTP is unconfigured | Medium | `DependencyInjection.cs` uses `ConsoleEmailSender` when SMTP is unconfigured; inspect `Herafy.API` stdout logs during local test runs. |
| Working-tree edit in `forgot-password-flow.tsx` | Low | Preserve and incorporate cleanly when updating `forgot-password-flow.tsx`. |

---

## 10. Open Questions & Approval Decisions

- All 4 Phase 1 decisions are **Approved**.
- **Approval Required:** Please approve this Integration Plan to begin **Phase 3 — Environment Setup** and execute Phases 3–9 sequentially.
