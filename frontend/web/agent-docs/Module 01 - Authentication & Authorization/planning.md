# Module 01 — Authentication & Authorization: Phase 2 — Planning

**Platform:** Web (`frontend/web` — Next.js `16.4.6`, React `19.3.0`, TypeScript `^5`)  
**Module:** Authentication & Authorization  
**Module Order:** 1 of 11  
**Task Type:** Full Module Implementation from scratch  
**Approval State:** Approved — Proceed to Phase 3 — Design  
**Date:** 2026-12-01  

---

## 1. Task Context

Implement **Module 01 — Authentication & Authorization** for **Herafy Web** from the existing fresh Next.js scaffold in `frontend/web/`, covering all 9 checklist items from the task reference while aligning the scaffold with `HERAFY_DESIGN_SYSTEM.md`, `HERAFY_WEB_ARCHITECTURE_DESIGN.md`, and Next.js 16 conventions.

**Checklist Scope:**
1. Registration Page (Client & Service Provider)
2. OTP Verification Page
3. Login Page (Client & Service Provider) + Separate Administrator Login Page
4. Forgot Password Page
5. Input validation and error states
6. Authentication State Management (JWT-based)
7. Protected Routes
8. Role-Based Navigation (with dedicated Client, Service Provider, and Administrator Dashboard shells)
9. API Integration & Testing (plus Vitest / React Testing Library / Playwright setup)

---

## 2. Scope and Exclusions

### 2.1 In Scope (`Confirmed` + `Approved Decision`)
- **Foundation & Design System Alignment (`Approved Decision`):**
  - Update root HTML (`lang="ar"`, `dir="rtl"`), Arabic fonts (`IBM Plex Sans Arabic` + `Tajawal` via `next/font/google`), and Herafy metadata in `src/app/layout.tsx`.
  - Align `src/app/globals.css` with `HERAFY_DESIGN_SYSTEM.md` semantic light-theme tokens (`#FAF9F7` background, `#FFFFFF` surface, `#B65D3A` primary, semantic text/border/status tokens) and remove unapproved `.dark` default showcase dependencies.
  - Update `components.json` (`"rtl": true`) and scaffold required base UI primitives via `shadcn` (`@base-ui/react`) + Herafy reusable auth/brand components (`HerafyLogo`, form inputs, password input, OTP input, alerts).
  - Configure `src/config/app.config.ts`, `src/providers/app-providers.tsx` (TanStack Query + Sonner Toaster + Auth provider), `src/lib/api/api-client.ts`, `src/lib/api/api-endpoints.ts`, and `src/types/api.types.ts` / `common.types.ts`.
- **Authentication Flows & Pages:**
  - **Registration Page:** Public registration for **Client** and **Service Provider** (mutually exclusive roles). No Administrator self-registration.
  - **OTP Verification Page:** Verification code entry, resend flow, validation, loading/error/success states.
  - **Client & Service Provider Login Page:** Separate from Administrator login.
  - **Administrator Login Page (`Approved Decision`):** Dedicated standalone login page at `/admin/login` and flow, isolated from Client/Service Provider login. Administrators cannot self-register publicly; Administrator accounts are created through an authorized process.
  - **Forgot Password Page:** Password recovery flow (exact step sequence pending Backend contract).
- **Validation & Error States:**
  - Client-side form state & usability validation via `react-hook-form` + `zod` + `@hookform/resolvers`.
  - Backend validation error mapping, network/server error handling, loading/disabled submission guards, and accessible Arabic error messages.
- **Authentication State Management (JWT) & Route Protection:**
  - Contract-ready JWT authentication state management, authenticated user/session context, logout, and refresh hooks (token storage, transport, refresh, and session management details remain coordinated with the Backend team).
  - Protected route enforcement via Next.js 16 `src/proxy.ts` (for optimistic/cookie-backed redirects where applicable) and layout/DAL/client guards compatible with `cacheComponents: true`, plus `/unauthorized` route for cross-role access attempts (`Approved Decision`).
- **Role-Based Navigation & Dashboard Shells (`Approved Decision`):**
  - Dedicated dashboard layout, navigation shell, and initial Module 01 landing view for each of the three mutually exclusive roles:
    - **Client Dashboard** (`/client/dashboard`)
    - **Service Provider Dashboard** (`/provider/dashboard`)
    - **Administrator Dashboard** (`/admin/dashboard`)
  - Role-aware navigation links, post-login redirects, and `/unauthorized` access handling.
- **API Integration & Testing Setup (`Approved Decision`):**
  - Contract-driven authentication service layer and endpoint definitions prepared for Backend contract injection (no fabricated endpoints or DTOs).
  - Configure Vitest, React Testing Library, `@testing-library/jest-dom`, Playwright, and npm scripts (`test`, `test:watch`, `test:e2e`, `typecheck`).
  - Unit, component, integration, and E2E tests covering auth forms, validation, state transitions, route protection, and role-based navigation using mocked HTTP boundaries until live Backend API contracts/endpoints are ready, followed by real API integration testing once Backend is available.

### 2.2 Out of Scope (`Out of Scope`)
- Backend .NET implementation (`Herafy.API` controllers, Identity/JWT issuance, OTP delivery, DB persistence).
- Inventing or hardcoding undocumented Backend API URLs, DTO field names, status codes, or business rules.
- Module 02+ features inside the dashboards (profile completion/KYC verification upload, service listings/search, project requests, AI calculator, quotations, notifications, reviews, admin moderation tables) — only initial dashboard shells and navigation placeholders for Module 01 handover.
- Dark mode toggle or unapproved dark theme styling (`HERAFY_DESIGN_SYSTEM.md` §15).
- Dual-role accounts or role-switching between Client and Service Provider.
- English or multi-language i18n switcher (`HERAFY_DESIGN_SYSTEM.md` §1 specifies Arabic-only).

### 2.3 Relevant Roles and Permissions
| Role | Self-Register | Login Page | Dedicated Dashboard | Notes |
|---|---|---|---|---|
| **Guest (Unauthenticated)** | Yes (as Client or Service Provider) | Public `/login`, `/admin/login` | None | Redirected from protected routes to appropriate login |
| **Client** | Yes | Client/Provider Login | Client Dashboard | Mutually exclusive with Service Provider |
| **Service Provider** | Yes | Client/Provider Login | Service Provider Dashboard | Subtypes (`Craftsman` / `Company`) are not top-level roles |
| **Administrator** | No (`Approved Decision` — created via authorized process) | Separate Admin Login (`/admin/login`) | Administrator Dashboard (`/admin/dashboard`) | Isolated login route and navigation |

---

## 3. Dependencies

### 3.1 Preceding Implementation Modules
- **None.** Module 01 is 1 of 11 in the mandatory sequence.
- **Design Module Baseline:** `Module 00 - Design` (`HERAFY_WEB_ARCHITECTURE_DESIGN.md`, `HERAFY_DESIGN_SYSTEM.md`).

### 3.2 External Dependency — Herafy Backend API (`Herafy.API`)
All Backend auth contracts are currently unimplemented in `backend/` and must be supplied by the Backend team before final integration. Frontend planning defines an isolated contract boundary (`types` + `services` + `api-endpoints` + `schemas`) requiring the following contracts:

| Capability | Expected Backend Contract Required | Current Status |
|---|---|---|
| Registration | Endpoint, HTTP method, request DTO (name, phone/email, password, role, optional `ProviderType`), response DTO (userId / verification target / OTP trigger info) | Pending Backend |
| OTP Verification | Endpoint, request DTO (target identifier + code + purpose), response DTO (verified flag and/or JWT tokens) | Pending Backend |
| OTP Resend | Endpoint, request DTO, cooldown/expiry metadata in response | Pending Backend |
| Client / Provider Login | Endpoint, request DTO (email/phone + password), response DTO (JWT access/refresh tokens or `Set-Cookie`, user profile/role) | Pending Backend |
| Administrator Login | Endpoint (same or dedicated admin auth endpoint), request DTO, response DTO (JWT + Admin role claim) | Pending Backend |
| Token Refresh | Endpoint, refresh token transport (cookie vs body), rotation & revocation rules | Pending Backend |
| Logout | Endpoint (revoke refresh token / clear HTTP-only cookie if used) | Pending Backend |
| Current User (`/me`) | Endpoint returning authoritative user id, role, verification status, basic identity for session hydration | Pending Backend |
| Forgot / Reset Password | Request-reset endpoint, optional OTP verification endpoint, confirm-reset endpoint & DTOs | Pending Backend |
| Validation & Error Format | Authoritative HTTP status codes + error/field-validation JSON structure (e.g., `ProblemDetails` vs `{ message, errors }`) | Pending Backend |

---

## 4. Approved Routes & Architecture Overview

### 4.1 Approved Route Map (`Approved Decision`)
Existing empty directories in `src/app/` are preserved where aligned; the full module route map is approved as follows:

| Route Group / Path | URL | Audience | Status |
|---|---|---|---|
| `src/app/(public)/page.tsx` | `/` | Public / Guest | `Approved` (replaces starter `src/app/page.tsx` to avoid `/` route conflict) |
| `src/app/(auth)/login/page.tsx` | `/login` | Guest (Client & Service Provider) | `Approved` |
| `src/app/(auth)/register/page.tsx` | `/register` | Guest (Client & Service Provider) | `Approved` |
| `src/app/(auth)/verify-otp/page.tsx` | `/verify-otp` | Unverified / Pending OTP user | `Approved` |
| `src/app/(auth)/forgot-password/page.tsx` | `/forgot-password` | Guest (Client & Service Provider) | `Approved` |
| `src/app/(admin-auth)/admin/login/page.tsx` | `/admin/login` | Guest (Administrator only) | `Approved` (isolated from `(auth)` layout) |
| `src/app/(client)/client/dashboard/page.tsx` | `/client/dashboard` | Authenticated `Client` | `Approved` |
| `src/app/(provider)/provider/dashboard/page.tsx` | `/provider/dashboard` | Authenticated `Service Provider` | `Approved` |
| `src/app/(admin)/admin/dashboard/page.tsx` | `/admin/dashboard` | Authenticated `Administrator` | `Approved` |
| `src/app/unauthorized/page.tsx` | `/unauthorized` | Authenticated wrong-role dashboard access | `Approved` |

### 4.2 Feature-Based Architecture & Layering
- **Routes (`src/app/`):** Thin App Router pages and layouts; Server Components by default, importing Client Components from `src/features/authentication/components/` or `src/components/layouts/`.
- **Feature Module (`src/features/authentication/`):**
  - `types/` — Contract-agnostic auth domain types & explicit placeholder/contract interfaces (`AuthUser`, `UserRole`, `AuthSessionState`, request/response contract types marked with Backend contract TODOs).
  - `schemas/` — Zod schemas aligned with UI usability rules and mapped cleanly to Backend validation rules once delivered.
  - `services/` — Pure API service functions calling `apiClient` and `API_ENDPOINTS`.
  - `hooks/` — TanStack Query mutations/queries (`useLogin`, `useAdminLogin`, `useRegister`, `useVerifyOtp`, `useResendOtp`, `useForgotPassword`, `useLogout`, `useCurrentUser`) and auth context hook.
  - `components/` — Auth forms, role selector, OTP input flow, protected-route/role guard wrappers.
  - `index.ts` — Public barrel exports for the feature.
- **Shared Application Layer (`src/lib/`, `src/components/`, `src/providers/`, `src/stores/`):**
  - `src/lib/api/` — Centralized `apiClient` (`fetch` wrapper with base URL, JSON parsing, typed error normalization, auth token/cookie attachment, and refresh-on-401 hook) + `api-endpoints.ts` (contract placeholders).
  - `src/lib/auth/` (or inside `features/authentication` + `src/lib/auth/route-config.ts`) — Role route mappings (`CLIENT_HOME`, `PROVIDER_HOME`, `ADMIN_HOME`), public/protected path matchers used by `src/proxy.ts` and client/server guards.
  - `src/components/ui/` — `shadcn` (`base-nova` / `@base-ui/react`) primitives styled with Herafy tokens.
  - `src/components/shared/` — `HerafyLogo`, `FormAlert`, `LoadingSpinner` / skeleton helpers.
  - `src/components/layouts/` — `AuthLayoutShell`, `DashboardShell` (role-based sidebar/header navigation, mobile drawer/menu, logout trigger).
  - `src/providers/app-providers.tsx` — `QueryClientProvider`, Auth session provider, `Toaster` (Sonner, RTL-positioned).
  - `src/stores/ui.store.ts` — Shared UI-only state (e.g., mobile navigation drawer open state) — never storing server-owned user entities or duplicating TanStack Query cache.

### 4.3 Next.js 16 Specific Technical Strategy
- **`cacheComponents: true` & `partialPrefetching: true` (`next.config.ts`):**
  - Any server-side session or cookie read must be wrapped inside `<Suspense>` boundaries (`use cache: private` where cached per-session) and must NOT be awaited at the top level of root/dashboard layouts.
- **`src/proxy.ts` (replaces deprecated `middleware.ts`):**
  - Used for optimistic request-level redirects based on agreed JWT cookie/session marker (pending decision on JWT transport — see Section 9).
  - Authoritative authorization always remains in Backend APIs, reinforced by Server/Client session verification (`useCurrentUser` / DAL).

---

## 5. Task Breakdown and Order

Ordered strictly by dependency:

| ID | Task | Dependencies | Expected Output | Acceptance Criteria Summary |
|---|---|---|---|---|
| **T1** | **Testing & Tooling Baseline Setup** | None | `vitest.config.ts`, `tests/setup.ts`, `playwright.config.ts`, `package.json` scripts (`test`, `test:watch`, `test:e2e`, `typecheck`) | Vitest, RTL, jsdom, and Playwright run cleanly with a smoke check; `typecheck` and `lint` scripts succeed |
| **T2** | **Design System & RTL Foundation Alignment** | None | Updated `components.json` (`rtl: true`), `src/app/layout.tsx` (`lang="ar"`, `dir="rtl"`, Tajawal + IBM Plex Sans Arabic), `src/app/globals.css` (Herafy semantic light tokens), `src/config/app.config.ts`, `src/lib/utils.ts` | Document renders RTL Arabic with Herafy palette tokens and fonts; no dark-mode toggle or unapproved tokens exposed |
| **T3** | **Shared UI Primitives & Brand Components** | T2 | `src/components/ui/*` (`button`, `input`, `label`, `card`, `checkbox`, `badge`, `separator`, etc. via shadcn Base UI) + `src/components/shared/herafy-logo.tsx`, `form-alert.tsx`, `password-input.tsx`, `otp-input.tsx` | Accessible, RTL-safe components with default/focus/error/disabled/loading states and semantic token usage |
| **T4** | **Core API Client, Types & App Providers** | T2 | `src/types/common.types.ts`, `src/types/api.types.ts`, `src/lib/api/api-endpoints.ts`, `src/lib/api/api-client.ts`, `src/providers/app-providers.tsx`, `src/stores/ui.store.ts` | Centralized `apiClient` handles base URL, normalized API/network errors, 401/refresh hook, and QueryClient + Sonner RTL provider |
| **T5** | **Auth Domain Types, Contract Adapters, Validation Schemas & Services** | T4 + Backend Contract Inputs | `src/features/authentication/types/*`, `schemas/*`, `services/*`, `index.ts` | Typed auth contracts (no invented Backend fields), Zod Arabic validation messages, unit-testable service functions |
| **T6** | **Authentication State Management & Route Protection** | T4, T5 + JWT Storage Decision | Auth hooks (`useAuth`, `useLogin`, `useAdminLogin`, `useRegister`, `useVerifyOtp`, `useForgotPassword`, `useLogout`), session persistence/hydration per agreed JWT strategy, `src/proxy.ts`, role guard components | Login/logout/expiry update auth state reliably; unauthenticated and wrong-role access redirect as approved; no dual-role states |
| **T7** | **Public Auth Pages (Register, OTP, Login, Forgot Password)** | T3, T5, T6 + Phase 3 Design Approval | `(auth)/layout.tsx`, `(auth)/register/page.tsx`, `(auth)/verify-otp/page.tsx`, `(auth)/login/page.tsx`, `(auth)/forgot-password/page.tsx` + feature components | All 4 flows render per approved design, validate inputs, preserve values on error, prevent double submit, handle loading/error/success |
| **T8** | **Separate Administrator Login Page** | T3, T5, T6 + Phase 3 Design Approval | Isolated `(admin-auth)/admin/login/page.tsx` + admin login component/hook | Admin login is separate from Client/Provider login; rejects non-admin roles on this portal if contract enforces or handles Backend response accurately |
| **T9** | **Role-Based Navigation & Dedicated Dashboard Shells** | T3, T6 + Phase 3 Design Approval | `src/components/layouts/dashboard-shell.tsx`, role nav configs, `(client)`, `(provider)`, `(admin)` layouts & initial dashboard pages, `(public)/page.tsx`, `/unauthorized` | Each role sees only its dedicated dashboard shell & role-specific navigation items; `/unauthorized` handles cross-role access; responsive desktop sidebar + mobile drawer in RTL |
| **T10** | **Integration, E2E & Accessibility Verification** | T1–T9 | Unit, component, integration (`tests/integration/`), and Playwright E2E (`tests/e2e/`) suites | All acceptance criteria verified and documented; `lint`, `typecheck`, `build`, Vitest, and Playwright pass |

---

## 6. File Impact Analysis (Provisional until Design & Contract Confirmation)

| Category | Path | Reason & Expected Change |
|---|---|---|
| `Read` | `frontend/web/AGENTS.md`, `agent-docs/Module 00 - Design/*`, `node_modules/next/dist/docs/*` | Authoritative Next.js 16, architecture, and Design System rules |
| `Read` | `backend/Herafy.Domain/Enums/Enums.cs` | Reference existing domain enums (`ProviderType`, `VerificationStatus`) |
| `Modify` | `frontend/web/package.json` | Add `test`, `test:watch`, `test:e2e`, `typecheck` scripts (no unapproved new runtime packages) |
| `Modify` | `frontend/web/components.json` | Set `"rtl": true` to match Arabic-first RTL design |
| `Modify` | `frontend/web/src/app/layout.tsx` | Set `lang="ar"`, `dir="rtl"`, Tajawal + IBM Plex Sans Arabic fonts, wrap with `AppProviders` |
| `Modify` | `frontend/web/src/app/globals.css` | Replace default starter tokens with Herafy Design System light semantic palette & typography tokens |
| `Modify` | `frontend/web/src/lib/utils.ts` | Verify/align `cn` helper compatibility with shadcn components |
| `Modify` | `frontend/web/src/config/app.config.ts` | App metadata, API base URL env config, route constants |
| `Modify` | `frontend/web/src/lib/api/api-client.ts` | Centralized fetch client, auth token/cookie attachment, normalized `ApiError`, 401/refresh hook |
| `Modify` | `frontend/web/src/lib/api/api-endpoints.ts` | Contract-driven endpoint registry (placeholder/pending until Backend finalizes) |
| `Modify` | `frontend/web/src/providers/app-providers.tsx` | TanStack Query provider, Auth session provider, Sonner RTL Toaster |
| `Modify` | `frontend/web/src/stores/ui.store.ts` | Shared UI state (e.g., dashboard sidebar/drawer toggle) |
| `Modify` | `frontend/web/src/types/api.types.ts` & `common.types.ts` | Shared API response/error types, `UserRole`, `ProviderType` |
| `Modify` | `frontend/web/src/features/authentication/index.ts` | Feature public exports |
| `Create` | `frontend/web/vitest.config.ts`, `playwright.config.ts`, `tests/setup.ts` | Test runner configuration |
| `Create` | `frontend/web/src/proxy.ts` | Next.js 16 request proxy for optimistic route protection & auth redirects |
| `Create` | `frontend/web/src/components/ui/*` | Base UI / shadcn primitives (`button`, `input`, `label`, `card`, `checkbox`, etc.) |
| `Create` | `frontend/web/src/components/shared/*` | `HerafyLogo`, `PasswordInput`, `OtpInput`, `FormAlert` |
| `Create` | `frontend/web/src/components/layouts/*` | `AuthLayoutShell`, `AdminAuthLayoutShell`, `DashboardShell` |
| `Create` | `frontend/web/src/features/authentication/{types,schemas,services,hooks,components}/*` | Full authentication feature implementation |
| `Create` | `frontend/web/src/app/(public)/page.tsx` | Public entry page with links to login/register or active dashboard |
| `Create` | `frontend/web/src/app/(auth)/layout.tsx` & `login`, `register`, `verify-otp`, `forgot-password` pages | Public Client/Provider authentication pages |
| `Create` | `frontend/web/src/app/(admin-auth)/admin/login/page.tsx` | Separate Administrator login page |
| `Create` | `frontend/web/src/app/(client)/client/dashboard/page.tsx`, `(provider)/provider/dashboard/page.tsx`, `(admin)/admin/dashboard/page.tsx` (+ role layouts) | Approved role-based dashboard shells and navigation routes |
| `Create` | `frontend/web/src/app/unauthorized/page.tsx` | Approved unauthorized-access page for cross-role dashboard attempts |
| `Delete` (or relocate) | `frontend/web/src/app/page.tsx` | Move/replace starter page into `src/app/(public)/page.tsx` to prevent duplicate `/` routes |
| `Create` | `frontend/web/tests/integration/*`, `tests/e2e/*`, `src/features/authentication/**/*.test.tsx` | Unit, component, integration, and E2E tests |
| `Avoid` | `backend/*`, `frontend/mob/*`, `next.config.ts` (unless cache/image config change approved), `eslint.config.mjs` | Out of scope or foundational config |

---

## 7. Acceptance Criteria

### 7.1 Functional & Success Behavior
- **AC-01 (Registration):** A guest can complete registration as either **Client** or **Service Provider** (mutually exclusive — never both), submitting valid data to the registration service and transitioning to the OTP verification flow (or Backend-specified next step).
- **AC-02 (OTP Verification):** A user can enter and submit an OTP code, trigger resend (respecting cooldown/error feedback), and upon Backend confirmation transition to the authenticated destination (or login page per Backend contract).
- **AC-03 (Client / Provider Login):** A Client or Service Provider can sign in via `/login`, establish a JWT-authenticated session, and be redirected to their respective role dashboard (`Client Dashboard` or `Service Provider Dashboard`).
- **AC-04 (Separate Administrator Login):** An Administrator signs in exclusively via the dedicated Admin login page (`/admin/login`) and is redirected to `Administrator Dashboard`; Client/Provider login UI does not expose Admin sign-in flows or vice versa.
- **AC-05 (Forgot Password):** A user can initiate password recovery and complete the reset sequence defined by Backend contracts with clear confirmation feedback.
- **AC-06 (Logout):** Any authenticated user can log out from their dashboard navigation, clearing auth state/tokens/session and returning to the appropriate login/public page.

### 7.2 Input Validation & Error States
- **AC-07:** Required fields, format rules (email/phone/password/OTP), and password confirmation mismatches display clear Arabic inline validation messages near the affected field without clearing valid user-entered fields.
- **AC-08:** Backend field errors and general auth failures (e.g., invalid credentials, unverified account, expired/invalid OTP, rate limiting, network failure) render truthful user-friendly Arabic error states without exposing internal stack traces or secrets.

### 7.3 Loading, Empty & Submission Guards
- **AC-09:** All auth forms show explicit loading indicators and disable submit buttons while requests are in flight to prevent duplicate submissions.
- **AC-10:** Protected layouts/pages display appropriate loading states while hydrating/verifying the current session (compatible with Next.js 16 `<Suspense>` boundaries).

### 7.4 Authentication State, Protected Routes & Role-Based Navigation
- **AC-11:** Unauthenticated requests to any protected dashboard route redirect to the appropriate login route (`/login` for client/provider routes, `/admin/login` for admin routes).
- **AC-12:** Authenticated users visiting another role's dashboard route are routed to `/unauthorized`, and role-based navigation renders only items belonging to the user's single active role.
- **AC-13:** Refreshing the browser preserves or cleanly rehydrates the authenticated session according to the agreed JWT storage/refresh mechanism without crashing or leaking protected UI before verification.

### 7.5 Responsive, RTL & Accessibility Behavior
- **AC-14:** All auth pages and role dashboard shells render in Arabic RTL (`dir="rtl"`), using Herafy Design System semantic tokens and fonts, with zero horizontal overflow at `375px` mobile, `768px` tablet, and `1440px` desktop widths.
- **AC-15:** Every input has an associated accessible `<label>` and `aria-describedby` / `aria-invalid` error binding; password visibility toggles and icon-only buttons have Arabic accessible names; keyboard Tab order, Enter submission, and visible focus indicators work across all screens.

---

## 8. Testing Strategy (for Phase 5 Execution)

Per **Approved Decision**, automated tests will run against **mocked HTTP boundaries** until live Backend API contracts and endpoints are available, followed by **real API integration testing** once the Backend is ready.

1. **Unit Tests (Vitest):**
   - Zod validation schemas (valid/invalid Arabic/Latin inputs, phone/email/password/OTP edge cases).
   - `apiClient` error normalization, header/token attachment, and 401/refresh interceptor logic.
   - Role/route helper functions (`getDashboardRouteForRole`, route matcher classification, `canAccessRoute`).
2. **Component Tests (Vitest + React Testing Library + user-event):**
   - Registration form (role exclusivity Client vs Service Provider, inline errors, submit disabled while pending, preserving inputs on failure).
   - OTP verification form (code input behavior, resend cooldown/disabled state, error & success states).
   - Login form & separate Admin Login form (password toggle accessibility, validation, Backend error rendering).
   - Forgot Password form states.
   - `DashboardShell` role-based navigation rendering per role (`Client`, `Service Provider`, `Administrator`) and logout trigger.
3. **Integration Tests (`tests/integration/`):**
   - Full feature hook + service + mocked HTTP boundary flows (e.g., Register → Verify OTP → Hydrate User → Redirect; Login → 401 → Refresh → Retry; Wrong-role guard behavior).
4. **End-to-End Tests (Playwright):**
   - Browser flows across Client, Service Provider, and Administrator journeys using mocked Backend API responses (via Playwright `page.route`) until live Backend endpoints exist:
     - Unauthenticated redirect from protected dashboard to `/login` or `/admin/login`.
     - Registration + OTP verification happy path & invalid OTP error path.
     - Role-specific login → dashboard redirect & role-based navigation verification.
     - Cross-role access rejection.
5. **Responsive & Accessibility Checks:**
   - Playwright viewport checks (`375x812`, `768x1024`, `1440x900`) verifying RTL layout, no horizontal overflow, keyboard navigation, focus visibility, and semantic form associations.
6. **Static & Build Regression:**
   - `npm run lint`, `npm run typecheck`, `npm run build` (verifying Next.js 16 `cacheComponents` + `proxy.ts` compilation with zero errors).

---

## 9. Risks, Mitigations & Open Questions

### 9.1 Risks and Mitigations
| Risk | Severity | Mitigation |
|---|---|---|
| Backend auth contracts not yet finalized | High | Isolate all DTOs, endpoint paths, and response mappers in `features/authentication/types/` and `services/` + `lib/api/api-endpoints.ts`; do not fabricate contracts; wire final DTOs once Backend publishes them. |
| JWT storage/transport ambiguity impacts `proxy.ts` & SSR protection | High | Document exact options below and obtain Backend + user alignment before Coding Phase; design auth boundary cleanly so `proxy.ts` + `AuthProvider` match the chosen mechanism. |
| Next.js 16 `cacheComponents: true` build errors on `cookies()`/`headers()` | High | Follow `authentication-with-cache-components.md`: isolate dynamic session reads inside `<Suspense>` boundaries and never block top-level layouts. |
| Provider subtype naming mismatch (`Craftsman`/`Company` vs `Individual Craftsman`/`Contractor`) | Medium | Map Backend enum values cleanly to Arabic UI labels once Backend DTOs confirm subtype fields. |
| Testing without live Backend endpoints | Medium | Test against deterministic contract-stubbed HTTP mocks (Vitest fetch/MSW + Playwright route interception) during Phase 5, then re-verify integration once Backend API is live. |

### 9.2 Open Questions Requiring Backend Coordination (Before Coding / Live Integration)

1. **JWT Transport, Storage, Refresh & Session Management (`Open Question` — Pending Backend Team):**
   - Coordinate exact JWT delivery, storage, refresh rotation, and session verification rules with the Backend team:
     - **Option A:** Backend sets `HttpOnly` JWT cookies (`Set-Cookie`), and Next.js forwards cookies (`credentials: "include"`), enabling `src/proxy.ts` + Server Components to check session presence.
     - **Option B:** Backend returns JWT access/refresh tokens in JSON (shared with Flutter), and Next.js uses thin BFF Route Handlers (`/api/auth/*`) to store tokens in `HttpOnly` cookies for Web.
     - **Option C:** Backend returns JWTs in JSON and the browser stores/attaches `Authorization: Bearer <token>` client-side (note: `src/proxy.ts` cannot read `localStorage`/memory tokens, so route protection would be client-guarded unless mirrored in a cookie).
2. **Backend Auth Contract Specifics (`Open Question` — Pending Backend Team):**
   - Exact endpoints, payloads, validation rules, error envelope format, OTP delivery channel/length/post-verify behavior, Forgot Password steps, and whether `ProviderType` (`Craftsman` vs `Company`) is collected during Registration or deferred to Module 02 (Onboarding).

---

## 10. Approval State

- **Phase 1 — Awareness:** Approved (`awareness.md` finalized).
- **Phase 2 — Planning:** **Approved** (`planning.md` finalized with approved routes, separate `/admin/login`, JWT strategy, and mocked-HTTP-until-Backend-ready testing approach).
- **Phase 3 — Design:** **In Progress — Step 8.1 (Requesting Required UI Design & Animation/Workflow References)** before creating `design.md` or proceeding to Coding.
