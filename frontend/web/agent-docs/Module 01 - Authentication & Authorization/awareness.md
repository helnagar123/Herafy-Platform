# Module 01 — Authentication & Authorization: Phase 1 — Awareness Report

**Platform:** Web (Next.js, React, TypeScript)  
**Module:** Authentication & Authorization  
**Module Order:** 1 of 11 (first implementation module in the mandatory sequence)  
**Task Type:** Full Module Implementation from scratch  
**Status:** Awareness Completed — Approved to Proceed to Planning  
**Date:** 2026-12-01  

---

## 1. Platform & Module Confirmation

- **Target Platform (`Confirmed`):** Web (`frontend/web`), using Next.js `16.4.6`, React `19.3.0`, TypeScript `^5`, Tailwind CSS `4.3.3` (`@tailwindcss/turbopack`), and npm.
- **Module (`Confirmed`):** Authentication & Authorization — Implementation Module **1 of 11** per `frontend/herafy-frontend-development-SKILL.md`.
- **Documentation Folder (`Approved Decision`):** `frontend/web/agent-docs/Module 01 - Authentication & Authorization/`.
- **In-Scope Checklist Items (`Confirmed`):**
  1. Registration Page
  2. OTP Verification Page
  3. Login Page (plus separate Administrator Login Page per User Decision #3)
  4. Forgot Password Page
  5. Input validation and error states
  6. Authentication State Management
  7. Protected Routes
  8. Role-Based Navigation
  9. API Integration & Testing

---

## 2. Module Order & Preceding-Module Status Verification

- **Preceding Implementation Modules (`Confirmed`):** None. Authentication & Authorization is module 1 of 11, so no preceding implementation module blocks it.
- **Shared Design Reference (`Confirmed`):** `frontend/web/agent-docs/Module 00 - Design/` exists as a shared reference area (not an implementation module):
  - `HERAFY_WEB_ARCHITECTURE_DESIGN.md`
  - `HERAFY_DESIGN_SYSTEM.md`
  - `HERAFY_FLUTTER_ARCHITECTURE_DESIGN.md`

---

## 3. Relevant Completed-Module History

- **Confirmed:** No preceding implementation modules or cumulative module records exist yet in `frontend/web/agent-docs/`.
- Inspected `frontend/mob/agent-docs/` as well; it only contains the shared Design Module documents (`HERAFY_DESIGN_SYSTEM.md` and `HERAFY_FLUTTER_ARCHITECTURE_DESIGN.md`).

---

## 4. Architecture & Design System Findings

Inspected `HERAFY_WEB_ARCHITECTURE_DESIGN.md`, `HERAFY_DESIGN_SYSTEM.md`, `frontend/web/AGENTS.md`, `frontend/web/package.json`, `frontend/web/components.json`, `frontend/web/next.config.ts`, `frontend/web/tsconfig.json`, and `frontend/web/node_modules/next/dist/docs/`.

### 4.1 Next.js 16 & App Router Constraints (`Confirmed`)
- `AGENTS.md` mandates consulting `node_modules/next/dist/docs/` before writing framework code due to Next.js 16 changes.
- `next.config.ts` enables `cacheComponents: true` and `partialPrefetching: true`.
  - Per `node_modules/next/dist/docs/01-app/02-guides/authentication-with-cache-components.md`, request-time session reads (`cookies()` / `headers()`) cannot be prerendered into the static shell, must not be awaited at the top level of a layout, and must sit behind `<Suspense>` boundaries (using `'use cache: private'` where caching per-session server reads).
- Next.js 16 replaces `middleware.ts` with `proxy.ts` (`node_modules/next/dist/docs/01-app/01-getting-started/16-proxy.md`). Proxy is intended for lightweight optimistic redirects, not full database/API session validation or authorization.

### 4.2 Technology Stack Baseline (`Confirmed`)
From `frontend/web/package.json`:
- **Core:** `next` `16.4.6`, `react` `19.3.0`, `react-dom` `19.3.0`, `typescript` `^5`.
- **Styling & UI:** `tailwindcss` `4.3.3`, `@tailwindcss/turbopack` `4.3.3`, `tw-animate-css` `^1.4.0`, `shadcn` `^4.23.1` (`components.json`: `style: "base-nova"`, `baseColor: "taupe"`, `iconLibrary: "lucide"`, `rtl: false`), `@base-ui/react` `^1.9.0`, `lucide-react` `^1.84.0`, `sonner` `^2.0.8`, `class-variance-authority` `^0.7.1`, `cn` `^0.5.2`.
- **Forms & Validation:** `react-hook-form` `^7.92.0`, `zod` `^4.6.7`, `@hookform/resolvers` `^7.0.10`.
- **State Management:** `@tanstack/react-query` `^5.108.4` (server state), `zustand` `^5.1.0` (shared client/UI state only — never duplicate server entities).
- **Testing & Linting (installed, unconfigured):** `vitest` `^5.1.2`, `@testing-library/react` `^16.3.3`, `@testing-library/jest-dom` `^8.0.0`, `@testing-library/user-event` `^14.6.13`, `jsdom` `^29.1.1`, `@playwright/test` `^1.65.1`, `eslint` `^9`, `eslint-config-next` `16.4.6`.
- **Testing Script Gap (`Confirmed`):** `package.json` only defines `dev`, `build`, `start`, and `lint`. No `test`, `test:e2e`, or `typecheck` scripts, and no `vitest.config.*` or `playwright.config.*` files exist yet.

### 4.3 Account Roles & Authorization Model (`Confirmed` + `Approved Decision`)
- Three mutually exclusive top-level roles: `Client`, `Service Provider`, `Administrator`.
- A user cannot simultaneously hold both `Client` and `Service Provider` roles.
- Service Provider subtypes (`Craftsman`, `Company` in `backend/Herafy.Domain/Enums/Enums.cs`; referred to as `Individual Craftsman` and `Contractor` in Design docs) are subtypes, not separate primary roles.
- **Administrator Login (`Approved Decision`):** Administrator must have a separate Login page, not combined with the Client and Service Provider login flow.
- **Role-Based Dashboards (`Approved Decision`):** Each role (`Client`, `Service Provider`, `Administrator`) must have its own dedicated dashboard and role-appropriate navigation experience.
- Role-aware UI/routes are presentation and navigation flows only; Backend authorization remains authoritative.

### 4.4 Design System vs Current Scaffold (`Conflict` → `Approved Decision` to Align)
- `HERAFY_DESIGN_SYSTEM.md` mandates:
  - **Arabic-only** product interface and **RTL** default direction.
  - **Light theme only** (`.dark` CSS variables in the scaffold are not an approved dark theme).
  - Fonts: **IBM Plex Sans Arabic** (body) and **Tajawal** (headings and logo wordmark Bold).
  - Semantic light palette: `#FAF9F7` background, `#FFFFFF` surface, `#F5F2EE` muted surface, `#B65D3A` primary (`#8F452C` hover, `#7A3923` active, `#F5E9E3` light, `#FBF5F1` tint), `#292521` primary text, `#77716B` secondary text, `#A19A93` muted text, `#EAE5DF` border, `#F0ECE7` divider, plus semantic `success`, `warning`, `error`, and `info` tokens.
  - Radii baseline: Button `8px`, Card `12px`, Badge/tag `6px`.
- Current scaffold conflicts (`Confirmed`):
  - `src/app/layout.tsx` uses `lang="en"` (no `dir="rtl"`), Latin-only fonts (`Geist`, `Geist_Mono`, `IBM_Plex_Sans`, `Noto_Sans` with `subsets: ['latin']`), and starter `Create Next App` metadata.
  - `components.json` has `"rtl": false`.
  - `src/app/globals.css` contains default shadcn/taupe `oklch` variables and `.dark` rules instead of the Herafy Design System palette.
- **Resolution (`Approved Decision`):** Include the necessary Design System alignment (`layout.tsx`, `globals.css`, `components.json`, shared UI primitives/Herafy components) and testing setup in Module 01 planning.

---

## 5. Current Implementation Findings

### 5.1 Frontend Web (`frontend/web`) (`Confirmed`)
- The project is a fresh Next.js scaffold with empty folder placeholders:
  - Empty route directories: `src/app/(auth)/login/`, `src/app/(auth)/register/`, `src/app/(auth)/verify-otp/`, and `src/app/(public)/` (zero files inside). No `forgot-password`, `admin/login`, or role-dashboard directories exist yet.
  - Empty feature directories: `src/features/authentication/{components,hooks,schemas,services,types}` and 0-byte `src/features/authentication/index.ts`.
  - 0-byte placeholder files: `src/config/app.config.ts`, `src/lib/api/api-client.ts`, `src/lib/api/api-endpoints.ts`, `src/providers/app-providers.tsx`, `src/stores/ui.store.ts`, `src/types/api.types.ts`, `src/types/common.types.ts`.
  - `src/lib/utils.ts` contains only `export { cn } from "cn"`.
  - `src/app/page.tsx` is the default Next.js starter page.
  - `src/components/ui/` is empty; `src/components/layouts/` and `src/components/shared/` contain only `.gitkeep`.
  - `tests/e2e/` and `tests/integration/` are empty.

### 5.2 Backend (`backend/`) & Mobile (`frontend/mob/`) (`Confirmed` — External Dependency)
- `backend/Herafy.API/Program.cs` is a minimal .NET 10 Web API template (`AddControllers`, `AddOpenApi`, `UseHttpsRedirection`, `UseAuthorization`, `MapControllers`).
- `backend/Herafy.API/Controllers/` and `Middlewares/` are empty; `Herafy.API.http` only contains `/weatherforecast/`.
- `backend/Herafy.Domain/Enums/Enums.cs` defines domain enums (`ProviderType { Craftsman = 1, Company }`, `VerificationStatus`, etc.), with no authentication entities, endpoints, or DTOs implemented yet.
- `frontend/mob/lib/core/constants/api_endpoints.dart` only contains placeholder `https://api.example.com/v1` and `/health`.

---

## 6. Reusable Components and Patterns

- **Confirmed:** No reusable UI components, hooks, API clients, or providers are implemented yet in `frontend/web`.
- **Confirmed Architectural Skeleton:** Feature-Based Architecture directories (`src/features/authentication/*`), shared directories (`src/components/{ui,shared,layouts}`, `src/lib/api`, `src/providers`, `src/stores`, `src/types`, `src/config`), and approved dependencies are already established in the scaffold.

---

## 7. Dependencies and Integration Points

- **Internal Foundation Dependencies (to establish in Module 01):**
  - Root RTL/Arabic layout (`src/app/layout.tsx`), Herafy Design System tokens (`src/app/globals.css`), `components.json` RTL setting.
  - App providers (`src/providers/app-providers.tsx`: TanStack Query + Sonner Toaster + Auth hydration/context).
  - Centralized API client & endpoint registry (`src/lib/api/api-client.ts`, `src/lib/api/api-endpoints.ts`, `src/types/api.types.ts`, `src/config/app.config.ts`).
  - Shared UI primitives (`src/components/ui/*` via shadcn + Base UI) and Herafy brand/form/feedback components (`HerafyLogo`, form controls, password field, OTP input, alerts).
  - Route protection (`src/proxy.ts` + server-side/client-side auth guard utilities).
  - Role-based dashboard shells and navigation layouts (`src/components/layouts/*`).
- **External Dependency (`Approved Decision`):**
  - **Herafy Backend API (`Herafy.API`):** Owns all authentication/authorization endpoints, JWT issuance/validation/refresh, OTP generation/verification, password reset rules, and error/validation contracts. Frontend must not invent endpoints, DTOs, or business rules.

---

## 8. Confirmed User Decisions (from Phase 1 Review)

| Area | Decision (`Approved Decision`) |
|---|---|
| Backend API Contracts | Backend team will define all Authentication API contracts and business rules. Do not invent endpoints, DTOs, payloads, or validation rules. Plan Frontend architecture around contract-driven integration and update once finalized. |
| Authentication Strategy | Use **JWT (JSON Web Tokens)**. Do not assume token storage, refresh-token handling, or session-management details not yet agreed with Backend; document remaining technical decisions in Planning. |
| Administrator Authentication | Administrator uses a **separate Login page**, isolated from Client & Service Provider login. |
| Role-Based Dashboards | Dedicated dashboards and navigation experiences for **Client**, **Service Provider**, and **Administrator**. Propose dashboard routes in Planning for review rather than assuming them. |
| Documentation Folder | `frontend/web/agent-docs/Module 01 - Authentication & Authorization/` |
| Design System & Testing | Align with `HERAFY_DESIGN_SYSTEM.md` and include Design System alignment + testing setup in Module 01 Planning. |

---

## 9. Remaining Unresolved Questions & Backend Dependencies

These unresolved items must be tracked explicitly in `planning.md` and answered before Coding/Integration of the affected contracts:

1. **Authoritative Backend Auth API Contracts (`Open Question` / Backend Dependency):**
   - Exact base URL/versioning, endpoint paths, HTTP methods, request DTOs, response DTOs, and error/validation envelope structure (e.g., RFC 7807 `ProblemDetails` vs custom JSON envelope) for:
     - Client / Service Provider Registration
     - OTP Verification & OTP Resend
     - Client / Service Provider Login
     - Administrator Login
     - Current Authenticated User (`/me` or claims structure)
     - JWT Refresh & Logout / Revocation
     - Forgot Password & Reset Password
2. **JWT Transport, Storage & Refresh Protocol (`Open Question`):**
   - How JWT access and refresh tokens are delivered and stored (Backend `Set-Cookie` HTTP-only cookies vs JSON body tokens handled via Next.js BFF Route Handlers or client memory/cookie bridge), token expiry/refresh rotation rules, and whether Next.js `proxy.ts` / Server Components can inspect session presence/role claims from cookies.
3. **Registration & Provider Subtype Rules (`Open Question`):**
   - Required registration fields (e.g., full name, phone number vs email or both, password rules) and whether `ProviderType` (`Craftsman` vs `Company` / `Contractor`) is selected during Module 01 registration or deferred to Module 02 (Onboarding & Profiles).
4. **OTP Rules & Post-Verification Behavior (`Open Question`):**
   - Delivery channel (SMS/phone vs email vs selectable), code length (e.g., 4 vs 6 digits), expiry and resend cooldown duration, and whether successful OTP verification returns JWT tokens directly (auto-login) or redirects to `/login`.
5. **Forgot Password / Reset Flow (`Open Question`):**
   - Flow shape (OTP-based reset vs email reset link/token, single vs multi-step) and whether Administrator password reset is supported through the same or separate flow / out of scope.
6. **Exact Route Paths & Unauthenticated/Unauthorized Behavior (`Open Question` / To Propose in Planning):**
   - Proposed paths for Admin login, role dashboards, public landing page, and unauthorized/unverified redirects must be reviewed and approved in Planning.
7. **Testing Boundary While Backend Is Unimplemented (`Open Question`):**
   - Confirm whether Phase 5 verification runs against contract-stubbed HTTP mocks (Vitest fetch/MSW + Playwright route interception) until Backend endpoints are live.

---

## 10. Risks and Likely Impact

- **High Risk — Backend Contract Dependency:** Until Backend publishes auth DTOs and endpoints, Frontend service adapters and Zod schemas must remain strictly separated behind typed contract interfaces/placeholders so real contracts drop in cleanly without UI rewrites.
- **High Risk — JWT Storage vs Next.js 16 SSR/Proxy Protection:** If JWTs are stored only in browser memory/`localStorage`, `src/proxy.ts` and Next.js Server Components cannot enforce server-side route protection. Clarifying cookie/BFF vs client-only JWT handling with Backend is critical before Coding.
- **High Risk — Next.js 16 `cacheComponents: true` Constraints:** Reading request cookies/headers in Server Components without `<Suspense>` or inside top-level layouts causes Next.js 16 build/runtime errors.
- **Medium Risk — Arabic/RTL & Design System Drift:** Keeping scaffold defaults (`lang="en"`, `rtl: false`, Latin fonts, default `oklch`/`.dark` tokens) would break Design System compliance; resolving them upfront in Module 01 avoids rework across all 11 modules.
- **Medium Risk — Provider Subtype Naming Mismatch:** `Enums.cs` uses `Craftsman` / `Company`, whereas Design docs mention `Individual Craftsman` / `Contractor`. Aligning enum/display mapping on Backend contracts prevents mismatches.
