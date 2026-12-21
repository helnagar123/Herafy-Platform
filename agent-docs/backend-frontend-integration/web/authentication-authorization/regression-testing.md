# Backend–Frontend Integration (Web): Module 01 — Phase 9: Regression Testing

**Platform:** Web (`frontend/web`) + Backend (`Herafy.API`)  
**Date:** 2026-12-14  

---

## 1. Regression Scope & Commands Executed

| Check | Command | Outcome | Scope |
|---|---|---|---|
| **Backend Build** | `dotnet build .\backend\Herafy.API\Herafy.API.csproj --no-restore` | **Passed** (0 errors) | `Herafy.Domain`, `Herafy.Application`, `Herafy.Infrastructure`, `Herafy.API` (with CORS change) |
| **Web TypeScript** | `npm run typecheck` | **Passed** (0 errors) | All `frontend/web` TypeScript & test files |
| **Web ESLint** | `npm run lint` | **Passed** (0 errors, 0 warnings) | All `frontend/web` files |
| **Web Production Build** | `npm run build` | **Passed** (13/13 static pages, `proxy.ts`, `.env.local`) | Full Next.js 16 production bundle |
| **Vitest Unit/Component/Integration** | `npm run test` | **Passed** (3 files, 16/16 tests) | Schemas, `apiClient`, error mapper, route/role helpers, all auth forms, `AuthGuard`, `DashboardShell` |
| **Playwright Real-Backend E2E** | `npm run test:e2e` | **Passed** (3/3 tests on `msedge`) | Live `Herafy.API` + SQL Server (`Register` → `Confirm Email` → `Login` → `/provider/dashboard` → `/unauthorized` → `Logout` → `Forgot/Reset Password` → `Login` + `375`/`768`/`1440` RTL checks) |

---

## 2. Unexecuted Checks & Remaining Risks

- **Live Admin E2E Login:** Admin login behavior was verified via `AdminLoginForm` component tests (`auth-components.test.tsx`) and `/admin/login` unauthenticated redirect + viewport E2E (`auth.spec.ts`); live `Admin` login against `Herafy.API` depends on local `SeedAdmin` configuration in `appsettings` (no `SeedAdmin` section is present in the default `appsettings.json`).
- **Mobile (`frontend/mob`) Track:** Not executed in this Web-only integration run.
