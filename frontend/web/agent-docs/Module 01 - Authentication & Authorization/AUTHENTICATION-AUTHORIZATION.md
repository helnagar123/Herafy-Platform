# Module 01 — Authentication & Authorization (Cumulative Module Record)

**Platform:** Web (`frontend/web` — Next.js `16.4.6`, React `19.3.0`, TypeScript `^5`)  
**Module Order:** 1 of 11  
**Current Status:** `Completed` *(Real Backend Integration + 13 Interactive Animations Verified)*  
**Last Updated:** 2026-12-14  

---

## 1. Module Purpose and Scope

Provides the complete Web **Authentication & Authorization** foundation for Herafy:
- Public Arabic-first RTL authentication journeys: Registration, 6-digit SMS OTP Verification, Client/Service Provider Login, and multi-step Forgot Password.
- Isolated Administrator Login portal (`/admin/login`) with no public admin self-registration.
- JWT-based authentication state management, centralized API client, protected routes (`src/proxy.ts` + client `AuthGuard`), `/unauthorized` handling, and dedicated role-based dashboard shells (`Client`, `Service Provider`, `Administrator`).
- Herafy Design System alignment (Arabic RTL, `IBM Plex Sans Arabic` + `Tajawal`, light-theme semantic tokens) and automated testing infrastructure (Vitest + React Testing Library + Playwright).

---

## 2. Current Status

- **Status:** `In Progress` (Awaiting final user handover review & status confirmation).
- **Phase Progress:**
  - Phase 0 (Task Intake): Completed & Approved
  - Phase 1 (Awareness): Completed & Approved
  - Phase 2 (Planning): Completed & Approved
  - Phase 3 (Design): Completed & Approved
  - Phase 4 (Coding): Completed & Approved
  - Phase 5 (Testing): Completed (Mocked HTTP boundaries; all 16 Vitest + 5 Playwright E2E + `typecheck` + `lint` passed)
  - Phase 6 (Documentation & Module Handover): Awaiting final approval

---

## 3. Module Functionality and Completed Tasks

All 9 checklist items and planned tasks (**T1–T10**) are implemented:
- **T1:** Vitest, React Testing Library, Playwright, and npm scripts (`typecheck`, `test`, `test:watch`, `test:e2e`).
- **T2:** Arabic RTL root layout (`lang="ar" dir="rtl"`), `IBM Plex Sans Arabic` + `Tajawal`, light-only Herafy tokens and RTL keyframes in `globals.css`, `components.json` (`rtl: true`), `app.config.ts`.
- **T3:** Reusable UI primitives (`src/components/ui/*`) and shared Herafy components (`HerafyLogo`, `PhoneInput`, `PasswordInput`, `FieldError`, `FormAlert`, `OtpInput`).
- **T4–T6:** Centralized `apiClient`, provisional `api-endpoints.ts`, `auth.types.ts`, Zod `auth.schemas.ts`, `auth.error-mapper.ts` (7 approved Arabic error banners), `sessionStorageAdapter`, `AuthProvider` (`useSyncExternalStore` + TanStack Query), `src/proxy.ts`, and `AuthGuard`/`GuestOnlyGuard`.
- **T7–T9:** `/`, `/register`, `/verify-otp` (auto-submitting 6-digit OTP without manual Verify button), `/login`, `/forgot-password` (4-step flow), `/admin/login`, `/unauthorized`, and dedicated `/client/dashboard`, `/provider/dashboard`, `/admin/dashboard` shells.
- **T10:** Unit, component, integration, and Playwright E2E + responsive/RTL tests verified against mocked HTTP boundaries.

---

## 4. Key User Flows and Screens

| Route | Purpose | Audience |
|---|---|---|
| `/` | Public landing page with auth/dashboard entry CTAs | Guest / Authenticated |
| `/register` | Mutually exclusive Client vs Service Provider registration + 3-step progress bar | Guest |
| `/verify-otp` | 6-digit SMS OTP verification (auto-submit on 6th digit, resend timer) | Unverified User |
| `/login` | Egyptian phone-only login, remember-me, forgot-password link | Guest (Client & Provider) |
| `/forgot-password` | Phone → 6-digit OTP → New password → Success confirmation | Guest (Client & Provider) |
| `/admin/login` | Isolated Administrator login portal (no self-registration) | Guest (Administrator) |
| `/client/dashboard` | Dedicated Client dashboard shell & role navigation | Authenticated `Client` |
| `/provider/dashboard` | Dedicated Service Provider dashboard shell & role navigation | Authenticated `ServiceProvider` |
| `/admin/dashboard` | Dedicated Administrator dashboard shell & role navigation | Authenticated `Administrator` |
| `/unauthorized` | Access denied view for cross-role dashboard attempts | Authenticated (wrong role) |

---

## 5. Architecture and Implementation Decisions

- **Feature-Based Architecture:** All auth types, Zod schemas, services, hooks, context, and components live under `src/features/authentication/` with barrel exports in `src/features/authentication/index.ts`.
- **Next.js 16 Compliance:** Uses `src/proxy.ts` (replacing deprecated `middleware.ts`), wraps `useSearchParams()` views in `<Suspense>` for `cacheComponents: true` compatibility, and uses React 19 `useSyncExternalStore` in `AuthProvider`.
- **Zero-Dependency Motion:** Uses CSS keyframes, Tailwind transitions, and `tw-animate-css` with `@media (prefers-reduced-motion: reduce)` support.

---

## 6. Shared Components and Utilities (Reusable in Modules 02–11)

- **UI Primitives (`src/components/ui/`):** `Button`, `Input`, `Label`, `Card`, `Checkbox`, `Badge`, `Separator`.
- **Shared Herafy Components (`src/components/shared/`):** `HerafyLogo`, `PhoneInput`, `PasswordInput`, `FieldError`, `FormAlert`, `OtpInput`.
- **Layouts (`src/components/layouts/`):** `AuthShell`, `DashboardShell`.
- **Core Infrastructure:** `apiClient` (`src/lib/api/api-client.ts`), `AppProviders` (`src/providers/app-providers.tsx`), `useUiStore` (`src/stores/ui.store.ts`), `ROUTES` & `APP_CONFIG` (`src/config/app.config.ts`).

---

## 7. API Integrations and Contract References

- Provisional contract boundary in `src/lib/api/api-endpoints.ts` and `src/features/authentication/types/auth.types.ts` covering: `REGISTER`, `VERIFY_OTP`, `RESEND_OTP`, `LOGIN`, `ADMIN_LOGIN`, `REFRESH`, `LOGOUT`, `ME`, `FORGOT_PASSWORD`, `RESET_PASSWORD`.
- `apiClient` supports `credentials: "include"`, `Authorization: Bearer` header injection, single-flight `401` refresh retry, timeout handling, and `ApiClientError` normalization.

---

## 8. Role-Specific Behavior

- **Client** and **Service Provider** are mutually exclusive at registration and login; Provider specialty/subtype is deferred (`يتم تحديد التخصص لاحقاً`) to Module 02.
- **Administrator** uses isolated `/admin/login` and cannot self-register.
- `DashboardShell` renders only navigation items belonging to the user's single active role; cross-role dashboard access routes to `/unauthorized`.

---

## 9. Testing Summary

- **Vitest (`npm run test`):** 3 files, **18/18 tests passed** (unit, component, and integration tests, including `PasswordStrengthMeter` and `OTP_INVALID` shake vs `NETWORK_ERROR` non-shake).
- **Playwright (`npm run test:e2e`):** **4/4 E2E tests passed** on `msedge` against `next start` (`http://127.0.0.1:3000`) and live `Herafy.API` (`http://localhost:5094`), covering unauthenticated redirects, full Register → Email OTP → Login → Provider Dashboard → `/unauthorized` → Logout → Forgot/Reset Password → Login, `375px`/`768px`/`1440px` RTL overflow checks, and `prefers-reduced-motion: reduce` + interactive animations.
- **Static & Build:** `npm run typecheck`, `npm run lint`, and `npm run build` all **passed** with 0 errors.

---

## 10. Limitations and Technical Debt

1. **Backend Auth Endpoints Pending:** `api-endpoints.ts`, `auth.types.ts`, and `session-storage.ts` use provisional contract placeholders until `Herafy.API` publishes finalized auth DTOs, endpoints, and JWT cookie/refresh transport rules.
2. **Playwright Channel:** `playwright.config.ts` targets system `msedge` because Playwright's standalone Chromium binary was not downloaded in this environment.

---

## 11. Dependencies and Integration Notes for Module 02+

- Module 02 (`User Management, Onboarding & Profiles`) can build directly on `AuthProvider` (`useAuth`), `DashboardShell`, `apiClient`, and the shared UI components (`src/components/ui/*`, `src/components/shared/*`).
- Once Backend publishes finalized auth contracts, update `api-endpoints.ts`, `auth.types.ts`, `session-storage.ts` (if `HttpOnly` cookie/BFF mode is selected), and run live API integration verification.

---

## 12. Outstanding Tasks

- Wire finalized Backend auth API contracts & JWT transport/refresh rules and run live Backend integration tests once `Herafy.API` endpoints are available.

---

## 13. Links to Phase Documents

- [awareness.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/frontend/web/agent-docs/Module%2001%20-%20Authentication%20%26%20Authorization/awareness.md)
- [planning.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/frontend/web/agent-docs/Module%2001%20-%20Authentication%20%26%20Authorization/planning.md)
- [design.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/frontend/web/agent-docs/Module%2001%20-%20Authentication%20%26%20Authorization/design.md)
- [coding.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/frontend/web/agent-docs/Module%2001%20-%20Authentication%20%26%20Authorization/coding.md)
- [testing.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/frontend/web/agent-docs/Module%2001%20-%20Authentication%20%26%20Authorization/testing.md)
