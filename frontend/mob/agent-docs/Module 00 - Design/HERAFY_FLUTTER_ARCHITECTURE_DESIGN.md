# Herafy — Flutter Architecture Design

**Document type:** High-level mobile application architecture  
**Application:** Herafy Mobile  
**Framework:** Flutter  
**Status:** Core framework confirmed; supporting package choices are proposals pending team approval

---

## 1. Purpose and Scope

This document defines the high-level technical architecture and technology direction for the Herafy mobile application built with Flutter.

It focuses on mobile application architecture, Flutter/Dart responsibilities, mobile presentation, state, API communication, and platform concerns. It does not define Next.js implementation details or backend internals.

This document is a high-level architecture reference. It does not prescribe individual screens, feature-specific file structures, or detailed implementation steps.

## 2. Application Context

Herafy is a service marketplace connecting clients with service providers.

The platform consists of:

- **Web application:** Next.js.
- **Mobile application:** Flutter.
- **Backend:** Shared APIs, business logic, data management, authentication, authorization, and application services.

The Flutter application and the Next.js application consume the same backend APIs. They must not implement separate copies of core business rules.

## 3. Flutter Technology Stack

### 3.1 Confirmed core technologies

| Technology | Purpose | Status |
|---|---|---|
| Flutter | Cross-platform mobile UI framework | Confirmed |
| Dart | Programming language | Confirmed |
| Android | Initial mobile target referenced by the current Design System | Confirmed target context |
| Shared Herafy Backend APIs | Data and business operations | Confirmed |

### 3.2 Supporting technology recommendations

The following are **proposed defaults**, not previously approved project decisions. The team should confirm them before treating them as mandatory dependencies.

| Technology / Package | Proposed responsibility | Status |
|---|---|---|
| Riverpod (`flutter_riverpod`) | Application and feature state management with dependency injection | Proposed |
| GoRouter | Declarative navigation and route guards | Proposed |
| Dio | HTTP client, interceptors, timeouts, and request configuration | Proposed |
| `freezed` + `json_serializable` | Immutable models and JSON serialization | Proposed |
| `flutter_secure_storage` | Secure storage for sensitive local values such as tokens, subject to backend auth design | Proposed |
| `shared_preferences` | Non-sensitive lightweight local preferences | Proposed |
| `intl` | Localization, date, number, and currency formatting | Proposed |
| `cached_network_image` | Efficient remote image loading and caching | Proposed |
| `image_picker` | Device image selection when required by a feature | Proposed |
| `flutter_test` | Unit and widget testing | Flutter SDK |
| `integration_test` | End-to-end/integration testing on target devices | Flutter SDK |
| `mocktail` | Test doubles and mocking | Proposed |

Do not add every proposed package at project initialization. Adopt only the packages required by approved features and the team's confirmed decisions. If the team already selected alternatives, update this table and the architecture before implementation.

## 4. Architectural Approach

### 4.1 Feature-Oriented Architecture

The mobile application should be organized around product features and user capabilities.

Each feature should keep its related presentation, state handling, domain behavior that is genuinely frontend-specific, and data/API coordination cohesive.

Cross-feature capabilities may be shared when there is a real reuse need, for example:

- Application configuration.
- API transport and common API handling.
- Shared design tokens and UI components.
- Authentication session integration.
- Common error/result handling.
- Shared utilities and common types.

Do not create a large global abstraction layer that makes feature code harder to understand. Keep boundaries proportionate to the size and complexity of the feature.

### 4.2 Layering Within Features

A feature may use a lightweight separation of responsibilities:

- **Presentation:** Flutter widgets, screens, UI state rendering, and user interactions.
- **Application/state:** Coordinating user actions, state transitions, and calls to feature operations.
- **Data:** API requests, DTO/model mapping, and repository implementations when they provide a useful boundary.

A domain layer may be introduced for meaningful frontend-specific rules or complex orchestration. It must not become a place to duplicate backend business logic.

This is a responsibility model, not a requirement to create a fixed number of folders or classes for every feature.

### 4.3 Application Shell

The application shell is responsible for app-wide concerns such as:

- Root app configuration.
- Theme and design-system setup.
- Navigation composition.
- Dependency setup.
- Global error and notification presentation.
- Session-aware application behavior.
- Localization and text direction.

Feature-specific screens and workflows should remain owned by their respective features.

## 5. User Roles and Experience

Herafy supports three account roles:

- **Client**
- **Service Provider**
- **Administrator**

Each account has exactly one primary role. Client and Service Provider are mutually exclusive; one account cannot act as both.

Service Provider subtypes include:

- Individual Craftsman.
- Contractor.

These are provider subtypes, not separate account roles.

The mobile application should present role-appropriate navigation and experiences according to approved product requirements. Role visibility in the UI does not replace backend authorization.

If the product requirements define different mobile capabilities for a role, represent those differences through role-aware navigation and feature access while keeping backend permissions authoritative.

## 6. Frontend and Backend Responsibilities

### Flutter application responsibilities

The Flutter application is responsible for:

- Rendering mobile screens and widgets.
- Managing transient UI and client-side state.
- Collecting user input.
- Performing client-side validation for usability.
- Communicating with backend APIs.
- Presenting backend data and operation results.
- Handling loading, empty, success, offline, and error states.
- Integrating with device capabilities when required and approved.
- Following the Herafy Design System's mobile guidance.

### Backend responsibilities

The backend remains responsible for:

- Core business logic and business rules.
- Data persistence and authoritative data management.
- Final validation.
- Authentication and authorization enforcement.
- Role and permission enforcement.
- Shared operations exposed through APIs.

**Single source of truth:** The backend is authoritative for business behavior and application data. Flutter-side validation and state transitions must not be treated as final business enforcement.

## 7. API and Data Integration

The Flutter application consumes the same backend API contracts used by the Web application.

Architectural rules:

1. Centralize common HTTP configuration and transport behavior.
2. Keep API request/response models typed.
3. Separate transport DTOs from presentation models when mapping is useful.
4. Handle timeouts, connectivity failures, unauthorized responses, validation errors, and server errors explicitly.
5. Do not hardcode production secrets in the mobile application.
6. Do not fabricate successful results when the API fails.
7. Do not duplicate business workflows that belong to the backend.
8. Use the backend's approved API documentation as the source for endpoint contracts.

The exact API client and serialization packages remain subject to the supporting-stack approval in Section 3.2.

## 8. State Management

The mobile application should distinguish between:

- **Remote/server state:** Data retrieved from or synchronized with backend APIs.
- **Feature state:** State required to coordinate a feature's user journey.
- **Local widget state:** Temporary state that belongs to a single widget or small widget subtree.
- **Persistent preferences:** Non-sensitive user preferences that must survive app restarts.
- **Sensitive session data:** Values that require secure storage and must follow the backend authentication design.

Do not store the same remote entity independently in several state containers without a clear synchronization strategy. Avoid global state for values that can remain local to a feature.

Riverpod is listed as a proposal, not an approved requirement, until the team confirms the choice.

## 9. Navigation and Role Access

Navigation should:

- Reflect the approved mobile information architecture.
- Support role-appropriate destinations.
- Handle authenticated and unauthenticated application states.
- Handle unknown, expired, or unauthorized sessions safely.
- Preserve expected back-navigation behavior on Android.
- Avoid treating hidden navigation items as security controls.

The backend must enforce access to protected operations and resources.

The exact route tree and navigation destinations belong to module/product documentation, not this high-level architecture.

## 10. Design System Integration

The Flutter application must follow `HERAFY_DESIGN_SYSTEM.md`.

The Design System is shared at the visual-language level and includes:

- Brand identity.
- Semantic color roles.
- Typography.
- Arabic and RTL behavior.
- Spacing and layout guidance.
- Component patterns and interaction states.
- Accessibility and motion principles.

Implementation differs by platform:

- Web uses React components, CSS variables, and Tailwind/shadcn/Base UI conventions.
- Flutter uses Flutter widgets, `ThemeData`, text themes, color schemes, and platform-appropriate interaction patterns.

Do not attempt to share React components with Flutter. Share design decisions and token meanings, then implement them natively for each platform.

## 11. Arabic, RTL, and Mobile Behavior

The current product interface is Arabic-only.

The Flutter application must support:

- Arabic text and suitable Arabic fonts.
- RTL layout direction and reading order.
- Correct alignment and navigation behavior.
- Correct rendering of mixed Arabic and Latin content, phone numbers, identifiers, dates, and prices.
- Platform-appropriate touch interactions and Android back behavior.

Use Flutter's directionality and localization facilities rather than manually reversing every row, icon, or widget. Directional icons should be mirrored only when their meaning requires it.

## 12. Device and Platform Integration

Use device capabilities only when required by approved product features, for example:

- Camera or image selection.
- Location.
- Notifications.
- File access or uploads.
- Deep links.

For each capability:

1. Confirm the feature requirement.
2. Select a maintained package or platform API.
3. Request only the permissions needed.
4. Explain permission purpose in the user experience.
5. Handle denied, restricted, and unavailable states.
6. Keep platform-specific behavior isolated from unrelated feature logic.

Do not add permissions or device integrations speculatively.

## 13. Reliability, Performance, and Security

The mobile application should prioritize:

- Responsive interaction and smooth scrolling.
- Efficient image loading and list rendering.
- Explicit loading, empty, offline, and error states.
- Safe handling of session expiry and unauthorized responses.
- Secure handling of sensitive local values.
- Minimal required permissions.
- Resilient behavior during temporary connectivity loss.
- Avoiding unnecessary background work and dependencies.

The mobile client must not be treated as a trusted environment for enforcing business rules or authorization.

## 14. Testing and Verification

Use Flutter's testing layers according to the change:

- **Unit tests:** State logic, pure functions, and data mapping.
- **Widget tests:** Rendering, interaction, validation, and visible states.
- **Integration tests:** Critical flows across app components and backend integration boundaries.
- **Manual device verification:** RTL, touch targets, keyboard behavior, permissions, lifecycle, and device-specific behavior.

Test important success and failure paths, including loading, empty, validation, connectivity, unauthorized, and role-specific access behavior when relevant.

## 15. Architectural Boundaries

The following rules are mandatory:

1. Flutter and Next.js consume the same backend APIs.
2. Core business logic belongs to the backend.
3. Backend validation and authorization are authoritative.
4. Each account has exactly one primary role.
5. Client and Service Provider are mutually exclusive.
6. Provider subtypes are not separate account roles.
7. Flutter follows the shared Herafy Design System through native Flutter implementation.
8. Do not introduce packages or architecture layers without a justified need.
9. Keep device-specific integrations scoped to the features that require them.
10. Raise significant architectural changes for review before implementation.

## 16. Implementation Flexibility

This document defines high-level direction, not a detailed implementation blueprint.

It does not prescribe:

- Exact feature folder structures.
- Individual screens or route definitions.
- Specific widget trees.
- Backend endpoint payloads.
- Detailed business workflows.
- A mandatory class-per-layer pattern.
- Final approval of the proposed supporting packages in Section 3.2.

These decisions should be made from approved module requirements and confirmed team decisions.

## 17. Related Documents

| Document | Responsibility |
|---|---|
| `HERAFY_WEB_ARCHITECTURE_DESIGN.md` | Next.js Web architecture |
| `HERAFY_FLUTTER_ARCHITECTURE_DESIGN.md` | Flutter mobile architecture |
| `HERAFY_DESIGN_SYSTEM.md` | Shared visual language and platform UI standards |
| `herafy-frontend-development` Skill | Frontend workflow and engineering rules |
| Module documentation | Requirements and implementation context for each module |
| Backend architecture/API documentation | Backend internals and authoritative API contracts |
