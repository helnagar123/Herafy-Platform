# Backend–Frontend Integration (Web): Module 01 — Authentication & Authorization (Cumulative Record)

**Module:** Authentication & Authorization (Order: 1 of 11)  
**Platform:** Web (`frontend/web` — Next.js `16.4.6`, React `19.3.0`, TypeScript `^5`)  
**Backend:** `backend/Herafy.API` (.NET 10, ASP.NET Core Identity, EF Core SQL Server, JWT Bearer)  
**Branch:** `dev`  
**Overall Integration Status:** `Passed with Accepted Risks` *(Live Admin login depends on local `SeedAdmin` config; awaiting User Handover Approval)*  
**Last Updated:** 2026-12-14  

---

## 1. Integration Scope & Approved Decisions
- Aligned Web Module 01 (`frontend/web`) with the merged `Herafy.API` authentication contracts on `dev`:
  1. Email-centric registration (`fullName`, `email`, `phoneNumber`, `password`, `role`), Email 6-digit OTP confirmation, Email + Password login, and Email Forgot/Reset password.
  2. Isolated `/admin/login` calling `POST /api/auth/login` and enforcing `Admin` role.
  3. Forgot Password Step 2 collects 6-digit OTP locally and submits `{ email, code, newPassword, confirmPassword }` to `POST /api/auth/reset-password`.
  4. Added `"WebFrontend"` CORS policy in `Herafy.API/Program.cs` for `http://localhost:3000`.

## 2. Verified Capabilities & Coverage
- **7/7 Backend Endpoints Verified Directly:** `POST /api/auth/register`, `POST /api/auth/confirm-email`, `POST /api/auth/resend-confirmation`, `POST /api/auth/login`, `GET /api/auth/me`, `POST /api/auth/forgot-password`, `POST /api/auth/reset-password`.
- **Real Web-to-Backend E2E Verified (Playwright `msedge`):** 3/3 suites passed against live `Herafy.API` + SQL Server, including Register → Email OTP auto-verify → Login → `/provider/dashboard` → `/unauthorized` → Logout → Forgot/Reset Password → Login, plus `375px`/`768px`/`1440px` Arabic RTL responsive checks with zero console errors.
- **Vitest & Static Regression:** 16/16 Vitest tests, `npm run typecheck`, `npm run lint`, `npm run build`, and `dotnet build` all passed.

## 3. Role Mapping & Business Logic Ownership
- Backend roles `"Customer"`, `"Craftsman"`, `"Admin"` map cleanly to Web `"Client"`, `"ServiceProvider"`, `"Administrator"` in `route-helpers.ts`.
- Backend remains authoritative for identity, password rules, Egyptian phone normalization, OTP expiry/attempts/cooldown, and JWT validation.

## 4. Defects Fixed & Remaining Limitations
- Fixed CORS in `Herafy.API/Program.cs`, `application/problem+json` parsing + `Retry-After` extraction in `api-client.ts`, `react-hooks/set-state-in-effect` in `otp-verification-card.tsx`, and `expect.poll` OTP log wait in `tests/e2e/auth.spec.ts`.
- **Limitation:** `appsettings.json` has no `SeedAdmin` credentials configured by default, so live `Admin` login was not exercised against `Herafy.API` (Admin UI isolation and non-admin rejection were verified in Vitest + Playwright).
- **Preserved local edit:** `frontend/web/src/features/authentication/components/forgot-password-flow.tsx` was updated in-place as part of aligning `/forgot-password` to Backend.

## 5. Links to Integration Phase Documents
- [awareness.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/agent-docs/backend-frontend-integration/web/authentication-authorization/awareness.md)
- [planning.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/agent-docs/backend-frontend-integration/web/authentication-authorization/planning.md)
- [environment-setup.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/agent-docs/backend-frontend-integration/web/authentication-authorization/environment-setup.md)
- [contract-mapping.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/agent-docs/backend-frontend-integration/web/authentication-authorization/contract-mapping.md)
- [endpoint-testing.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/agent-docs/backend-frontend-integration/web/authentication-authorization/endpoint-testing.md)
- [integration-testing.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/agent-docs/backend-frontend-integration/web/authentication-authorization/integration-testing.md)
- [ui-verification.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/agent-docs/backend-frontend-integration/web/authentication-authorization/ui-verification.md)
- [bug-fixing.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/agent-docs/backend-frontend-integration/web/authentication-authorization/bug-fixing.md)
- [regression-testing.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/agent-docs/backend-frontend-integration/web/authentication-authorization/regression-testing.md)

---

## 6. Post-Integration Addendum (2026-12-21 — Password Reset Only)
- **Approved Cross-Layer Scope:** Added `POST /api/auth/verify-reset-code` in `Herafy.API` (`PasswordResetController`, `PasswordResetService`, `IOtpService.CheckAsync`, `VerifyResetCodeDto`) and resolved `BE-OBS-01` (OTP consumed only after Identity confirms password update).
- **Web Password Reset Wiring:** Added `API_ENDPOINTS.AUTH.VERIFY_RESET_CODE`, `authService.verifyResetCode`, and `useVerifyResetCodeMutation`; updated `OtpVerificationCard` (`purpose === "password_reset"`) to validate the 6-digit OTP against `POST /api/auth/verify-reset-code` before transitioning `ForgotPasswordFlow` to Step 3 (`new_password`), blocking invalid/expired/locked-out codes on Step 2.
- **Verification:** `npm run typecheck` (`0` errors), `npm run lint` (`0` errors), and `npm run test` (`21/21` Vitest tests passed, including new negative test confirming `400` blocks advancing to Step 3). No other Web auth flows were modified.
