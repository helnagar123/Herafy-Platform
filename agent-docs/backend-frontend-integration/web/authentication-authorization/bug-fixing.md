# Backend–Frontend Integration (Web): Module 01 — Phase 8: Bug Fixing & Issue Resolution

**Platform:** Web (`frontend/web`) + Backend (`Herafy.API`)  
**Date:** 2026-12-14  

---

## 1. Defect Records

### DEF-01: Missing CORS Policy in `Herafy.API`
- **Category:** `Environment/Configuration` | **Severity:** High (Blocker for Web browser requests)
- **Expected:** `Herafy.API` (`http://localhost:5094`) allows browser requests from `http://localhost:3000` and exposes `Retry-After`.
- **Actual:** `Herafy.API/Program.cs` had no CORS configuration.
- **Root Cause & Owner:** Backend `Program.cs` (`Herafy.API`).
- **Fix:** Added `"WebFrontend"` CORS policy allowing `http://localhost:3000` and `http://127.0.0.1:3000` with `WithExposedHeaders("Retry-After")` and `app.UseCors("WebFrontend")` before authentication.
- **Retest:** `OPTIONS /api/auth/login` returned `204` with `Access-Control-Allow-Origin: http://localhost:3000`; real browser Playwright E2E passed.

### DEF-02: `apiClient` Ignored `application/problem+json` Error Bodies
- **Category:** `Frontend API Integration` | **Severity:** High
- **Expected:** Parse ASP.NET Core `ProblemDetails` / `ValidationProblemDetails` (`application/problem+json`) and `Retry-After` header.
- **Actual:** `apiClient` only parsed `contentType.includes("application/json")`, missing `application/problem+json`.
- **Root Cause & Owner:** Web `src/lib/api/api-client.ts`.
- **Fix:** Updated check to `contentType.includes("json")`, extracted `title`/`detail`/`errors` + `Retry-After`, and mapped Backend messages (`"not confirmed"`, `"invalid email or password"`, `"invalid or expired"`).
- **Retest:** Verified in `auth-unit.test.ts` and `auth-components.test.tsx` (16/16 Vitest passed).

### DEF-03: React 19 `set-state-in-effect` Lint Error in `OtpVerificationCard`
- **Category:** `Frontend State/Data Flow` | **Severity:** Medium
- **Expected:** `npm run lint` passes with 0 errors.
- **Actual:** `useEffect` calling `setServerError` / `setOtpStatus` on `externalError` triggered `react-hooks/set-state-in-effect`.
- **Root Cause & Owner:** Web `src/features/authentication/components/otp-verification-card.tsx`.
- **Fix:** Removed the redundant `useEffect` because `useState` already initializes from `externalError` when `OtpVerificationCard` mounts on step transition.
- **Retest:** `npm run lint` passed with 0 errors, 0 warnings.

### DEF-04: Playwright E2E Log-Read Timing on Real `ConsoleEmailSender` OTP
- **Category:** `Environment/Configuration` (Test Harness) | **Severity:** Low
- **Expected:** E2E test reliably reads the 6-digit OTP written by `ConsoleEmailSender` to the Backend process log.
- **Actual:** Fixed `500ms` sleep occasionally read the log file before the line flushed.
- **Fix:** Updated `tests/e2e/auth.spec.ts` to use `expect.poll(...)` up to 10s.
- **Retest:** `npm run test:e2e` passed 3/3 against live `Herafy.API`.
