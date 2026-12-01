# Herafy — Web Architecture Design (Next.js)

**Document type:** High-level web application architecture  
**Application:** Herafy Web  
**Framework:** Next.js  
**Status:** Architecture baseline for the Web application

---

## 1. Purpose and Scope

This document defines the high-level technical architecture and technology direction for the Herafy Web application.

It is specifically concerned with the Web frontend built with Next.js. It does not define Flutter implementation details or backend internals.

Herafy Web is one of the client applications of the Herafy platform. It provides browser-based experiences for the platform's supported account roles while consuming the shared Herafy Backend APIs.

The document intentionally avoids prescribing individual module implementations, page designs, endpoint details, or task-specific folder structures.

## 2. Application Context

Herafy is a service marketplace connecting clients with service providers.

The platform consists of:

- **Web application:** Next.js.
- **Mobile application:** Flutter.
- **Backend:** Shared APIs, business logic, data management, authentication, authorization, and application services.

The Web application and Flutter application communicate with the same backend. They must not implement separate copies of core business rules.

## 3. Web Technology Stack

The following table reflects the Web repository's current dependency baseline as inspected in the supplied project archive. A dependency being present does not mean it must be used in every feature.

| Technology | Role |
|---|---|
| Next.js 16 | Web application framework; App Router |
| React 19 | UI rendering and component model |
| TypeScript 5 | Static typing |
| Tailwind CSS 4 | Utility-first styling |
| shadcn CLI / shadcn component conventions | Component generation and UI foundation |
| Base UI (`@base-ui/react`) | Accessible low-level component primitives used by the current shadcn Base UI setup |
| Lucide React | Icons |
| TanStack Query | Server state, API data fetching, caching, and synchronization |
| Zustand | Client-side UI/application state where shared client state is needed |
| React Hook Form | Form state and submission |
| Zod | Runtime schema validation and typed input validation |
| `@hookform/resolvers` | Connects Zod schemas to React Hook Form |
| Sonner | Toast notifications |
| date-fns | Date formatting and date utilities |
| TanStack Table | Headless data-table behavior |
| Vitest | Unit and component test runner |
| React Testing Library | Component behavior testing |
| Playwright | Browser end-to-end testing |
| ESLint | Static analysis and code-quality checks |

**Package manager:** npm  
**Runtime:** Node.js

### Stack interpretation

- Use the repository's installed versions and configuration as the implementation baseline.
- Do not introduce a second library for a capability already covered by an approved dependency without a clear technical reason.
- Do not add dependencies merely because they appear in this document; use them when the feature requires them.
- Verify compatibility with the actual installed versions before relying on APIs or examples from older documentation.
- The current repository includes the `shadcn` CLI and `@base-ui/react`. Its `components.json` uses the `base-nova` style. Treat Base UI as the primitive layer selected by the current shadcn setup, not as a separate competing component system.
- Product-level Herafy components should express Herafy visual language and behavior while using the established primitive foundation where appropriate.

## 4. Architectural Approach

### 4.1 Feature-Based Organization

The Web application follows a **Feature-Based Architecture**.

Code should be grouped primarily around product capabilities and features. Related UI, feature-specific state, validation, and API interaction should remain close when that improves cohesion.

Shared application capabilities should remain outside individual features when they are genuinely reused, such as:

- Application-level providers.
- Shared UI primitives and product components.
- API client and endpoint definitions.
- Common types and utilities.
- Global configuration.
- Cross-feature state that has a clear application-wide purpose.

Avoid creating abstractions or shared modules solely for hypothetical future reuse.

### 4.2 Next.js App Router

The application uses the Next.js App Router.

High-level conventions:

- Route and layout composition belongs to the App Router.
- Use Server Components by default when a component does not require browser-only behavior or client-side interactivity.
- Use Client Components only where browser APIs, React client state, event handlers, or client-side libraries are required.
- Keep client boundaries as small and intentional as practical.
- Use Next.js server capabilities where they provide a clear benefit, but do not move backend business rules into the Web application.
- Follow the installed Next.js version's documentation and repository-specific agent instructions before implementing framework APIs.

The supplied repository contains an `AGENTS.md` instruction requiring developers and agents to inspect the installed Next.js documentation under `node_modules/next/dist/docs/` before coding. This is especially important because the installed Next.js version may differ from older conventions.

### 4.3 Role-Specific Experiences

Herafy supports three account roles:

- **Client**
- **Service Provider**
- **Administrator**

Each account has exactly one primary role. Client and Service Provider are mutually exclusive; one account cannot act as both.

Service Provider subtypes include:

- Individual Craftsman.
- Contractor.

These are provider subtypes, not additional account roles.

The Web application provides role-specific dashboard experiences and access to role-appropriate functionality. Separate dashboards are an organizational and user-experience decision; they should not be described as an automatic performance optimization.

The backend remains responsible for enforcing authentication, authorization, and role permissions. Hiding or restricting UI elements in the frontend is not a substitute for backend authorization.

## 5. Frontend Responsibilities and Backend Boundary

### Web frontend responsibilities

The Web application is responsible for:

- Rendering pages, layouts, and interactive user interfaces.
- Managing local UI state and transient interaction state.
- Collecting and presenting user input.
- Performing client-side validation for usability.
- Calling backend APIs and presenting their responses.
- Handling loading, empty, success, and error states.
- Providing role-appropriate navigation and user experiences.
- Applying the approved Herafy Design System.

### Backend responsibilities

The backend is responsible for:

- Core business logic and business rules.
- Data persistence and authoritative data management.
- Final validation and enforcement of business constraints.
- Authentication and authorization enforcement.
- Role and permission enforcement.
- Shared application operations exposed through APIs.

**Single source of truth:** The backend is the source of truth for business behavior and application data. Client-side validation may improve usability, but it must never replace backend validation.

## 6. State and Data Management

Use state according to its responsibility:

- **Server state:** Prefer TanStack Query for client-side API data that needs caching, synchronization, refetching, or mutation lifecycle management.
- **Local component state:** Use React state for state that belongs to a single component or small component subtree.
- **Shared client/UI state:** Use Zustand only when state genuinely needs to be shared across unrelated component branches or application areas.
- **URL state:** Prefer route parameters and search parameters for navigational state that should be shareable, bookmarkable, or preserved by browser navigation.
- **Form state:** Use React Hook Form for non-trivial forms and Zod for schemas where appropriate.

Do not copy server-owned entities into Zustand merely to create another source of truth. Avoid duplicating the same state across multiple state-management systems.

## 7. API Integration

The Web application consumes the shared Backend API.

Architectural rules:

1. Centralize common API transport behavior in the established API client layer.
2. Keep endpoint definitions and request/response types organized and reusable.
3. Treat backend response contracts as authoritative.
4. Handle network failures, unauthorized responses, validation errors, and server errors explicitly.
5. Do not fabricate successful responses or silently replace failed API data with misleading defaults.
6. Do not implement business workflows independently in the browser.
7. Do not expose private server credentials or secrets in client-side code.
8. Keep API-specific concerns separate from presentation components where practical.

The exact API contracts must come from the backend's approved documentation or implementation, not from assumptions in the Web frontend.

## 8. Styling and Design System Integration

The Web application must follow `HERAFY_DESIGN_SYSTEM.md`.

The Design System defines shared product-level visual rules, including:

- Brand identity and visual direction.
- Semantic color tokens.
- Typography.
- Arabic language and RTL behavior.
- Layout and responsive behavior.
- Component patterns and interaction states.
- Accessibility and motion guidance.

Implementation mapping:

- Tailwind CSS and the repository's CSS variables provide the Web styling mechanism.
- shadcn conventions and Base UI provide the current low-level component foundation.
- Herafy-specific reusable components should apply the product's tokens, variants, and interaction conventions.
- Do not treat the shadcn defaults as the Herafy visual specification.
- Do not assume Flutter widgets or React components can be shared as implementation code. Only the design language and platform-neutral tokens/patterns are shared.

## 9. Language, Direction, and Responsive Behavior

The current product interface is Arabic-only.

The Web application must support:

- Arabic content and suitable Arabic typography.
- RTL document direction and layout.
- Correct reading order, alignment, navigation, and directional icon behavior.
- Correct rendering of mixed Arabic and Latin content, numbers, identifiers, phone numbers, and prices.
- Responsive layouts that remain usable across supported desktop, tablet, and mobile browser widths.

RTL is an architectural and layout concern, not a final cosmetic adjustment. Use logical CSS properties and verify actual behavior in the browser.

## 10. Quality Attributes

The Web application should prioritize:

- **Maintainability:** Clear feature ownership and understandable code.
- **Separation of concerns:** Distinct responsibilities for presentation, state, and API communication.
- **Reusability:** Shared components only where they provide real value.
- **Type safety:** Use TypeScript and typed API contracts to reduce avoidable errors.
- **Accessibility:** Semantic HTML, keyboard support, visible focus, accessible names, and non-color status cues.
- **Responsive usability:** Layouts must adapt without horizontal overflow or clipped controls.
- **Reliability:** Explicit loading, empty, error, and success handling.
- **Security:** Never rely on frontend-only checks for authorization or trusted validation.
- **Simplicity:** Avoid unnecessary dependencies, layers, abstractions, and overengineering.

## 11. Testing and Verification

Use the repository's testing tools according to the scope of the change:

- **Vitest:** Unit and component-level tests.
- **React Testing Library:** User-observable component behavior.
- **Playwright:** Critical browser journeys and end-to-end flows.
- **ESLint:** Static checks and code-quality validation.
- **Next.js build:** Production compilation and framework validation.

Tests should verify observable behavior rather than implementation details. Feature changes should include appropriate tests for success, failure, loading, empty, validation, and role/access scenarios when relevant.

The current package manifest contains these testing dependencies, but the project scripts currently expose `dev`, `build`, `start`, and `lint`. Test scripts and configuration should be added or verified as part of the relevant setup task; do not assume they are already configured.

## 12. Architectural Boundaries

The following rules are mandatory:

1. The Web application uses the shared Herafy Backend APIs.
2. Core business logic remains in the backend.
3. Backend validation and authorization remain authoritative.
4. Each account has exactly one primary role.
5. Client and Service Provider roles are mutually exclusive.
6. Provider subtypes do not become separate account roles.
7. The Web application follows the approved Design System.
8. Use the installed Next.js and dependency versions as the technical baseline.
9. Do not add overlapping dependencies without a justified need.
10. Raise significant architectural changes for review before implementation.

## 13. Implementation Flexibility

This is a high-level architecture document, not a module implementation guide.

It does not prescribe:

- Individual page or route definitions.
- Detailed component trees.
- Feature-specific folder structures beyond the established architectural direction.
- API endpoint payloads.
- Database models.
- Detailed business workflows.
- Module-specific acceptance criteria.

Those details belong in module documentation and approved backend/API references.

Before changing established architecture, inspect the current repository, identify the impact, explain the reason, and obtain approval for significant changes.

## 14. Related Documents

| Document | Responsibility |
|---|---|
| `HERAFY_WEB_ARCHITECTURE_DESIGN.md` | Next.js Web architecture and Web technology direction |
| `HERAFY_FLUTTER_ARCHITECTURE_DESIGN.md` | Flutter mobile architecture and mobile technology direction |
| `HERAFY_DESIGN_SYSTEM.md` | Shared visual language and platform UI standards |
| `herafy-frontend-development` Skill | Frontend workflow and engineering rules |
| Module documentation | Requirements, decisions, and implementation context for each module |
| Backend architecture/API documentation | Backend internals and authoritative API contracts |
