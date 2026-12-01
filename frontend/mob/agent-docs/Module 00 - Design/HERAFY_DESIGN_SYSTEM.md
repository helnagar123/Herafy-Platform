# Herafy Design System — Shared Product UI Reference

**Purpose:** Define the shared visual language and UI behavior for Herafy Web and Flutter applications.  
**Scope:** Shared brand, semantic tokens, typography, layout principles, interaction patterns, and accessibility.  
**Implementation principle:** Share design decisions and token meanings across platforms; implement components natively in React and Flutter.

> **Source baseline:** The original design-system reference was derived from the supplied design-system implementation (`DesignSystemPage.tsx`, `HerafyUI.tsx`, `index.css`, and `App.tsx`). The current Web repository is a separate Next.js scaffold and does not yet fully implement that reference. This document distinguishes existing baseline facts from proposed additions that still require approval.

---

## 1. Design Direction and Brand Foundation

- Product: Herafy (حرفي).
- Design direction: Arabic-first and RTL.
- Current product interface: Arabic-only.
- Visual direction: calm, light, warm-neutral surfaces with terracotta as the current brand/action accent.
- Avoid unrelated colors, distracting gradients, and visual decoration that competes with content.
- The approved logo is a geometric terracotta square containing the Arabic letter **ح**, beside the word **حرفي** in Tajawal Bold.

Do not redraw, reinterpret, or replace the approved brand mark when an existing asset or implementation is available.

The Design System is intended to unify public, Client, Service Provider, Administrator, and Android experiences. Consistency means a shared visual language, not identical layouts or identical component implementations on every platform.

## 2. Design-System Principles

1. **Arabic-first:** Arabic typography, reading order, and RTL behavior are first-class requirements.
2. **Semantic before literal:** Components consume semantic tokens rather than hardcoded color values.
3. **Consistent, not rigid:** Shared rules create familiarity while allowing platform-appropriate layouts.
4. **Accessible by default:** Keyboard, screen-reader, contrast, focus, and touch behavior are part of component quality.
5. **State-complete:** Components should define loading, disabled, error, empty, selected, and success behavior where relevant.
6. **Responsive:** Layouts adapt to content and viewport constraints rather than relying on fixed desktop dimensions.
7. **Maintainable:** Prefer a small, coherent set of tokens and reusable components over many one-off values.
8. **Backend-truthful:** UI feedback must reflect actual backend outcomes; never imply a business operation succeeded when it did not.

## 3. Color System

### 3.1 Existing semantic palette baseline

The following values are documented in the supplied design-system reference. They describe the current visual baseline, not immutable brand colors.

| Semantic token | Current value | Intended use |
|---|---:|---|
| `color.primary` | `#B65D3A` | Primary actions, active states, key links |
| `color.primary.hover` | `#8F452C` | Hover state |
| `color.primary.active` | `#7A3923` | Pressed/active state |
| `color.primary.light` | `#F5E9E3` | Selected surfaces and secondary actions |
| `color.primary.tint` | `#FBF5F1` | Soft warm surfaces and selected cards |
| `color.background` | `#FAF9F7` | Main page background |
| `color.surface` | `#FFFFFF` | Cards, tables, dialogs |
| `color.surface.muted` | `#F5F2EE` | Muted surface |
| `color.text.primary` | `#292521` | Main text and headings |
| `color.text.secondary` | `#77716B` | Supporting text |
| `color.text.muted` | `#A19A93` | Placeholder and low-emphasis text |
| `color.border` | `#EAE5DF` | Main borders and input outlines |
| `color.divider` | `#F0ECE7` | Subtle separators |
| `color.success` | `#1F7A4C` | Success states |
| `color.success.bg` | `#EEF7F2` | Success background |
| `color.warning` | `#B45309` | Pending/review states |
| `color.warning.bg` | `#FEF6E7` | Warning background |
| `color.error` | `#B91C1C` | Validation errors/rejected/expired states |
| `color.error.bg` | `#FDECEC` | Error background |
| `color.info` | `#374151` | Informational text |
| `color.info.bg` | `#F3F4F6` | Informational background |

The original showcase describes a visual distribution guideline of **60% neutral background, 30% surfaces/borders, and 10% terracotta for actions**. Treat this as a visual balance guideline, not a strict calculation.

### 3.2 Mandatory token rules

- Use semantic tokens such as `primary`, `background`, `surface`, `text-primary`, `border`, `success`, `warning`, and `error`.
- Keep token definitions centralized.
- Do not scatter raw hex values through components or page styles.
- Do not treat the current terracotta value as a permanent business constant.
- If a required semantic role is missing, propose a token and explain its purpose before adding it.
- When a palette changes, verify text contrast, component states, charts, and status indicators.
- Do not perform broad legacy migrations as part of unrelated feature work.

### 3.3 Proposed semantic token coverage — pending approval

The existing palette does not explicitly define all foreground and interaction roles needed by a complete cross-platform system. The following semantic roles are recommended additions. They define **roles**, not new color values:

| Proposed token role | Purpose |
|---|---|
| `color.primary.foreground` | Text/icon color placed on primary surfaces |
| `color.secondary` / `color.secondary.foreground` | Secondary actions and their content |
| `color.surface.raised` | Raised surfaces such as popovers or floating panels |
| `color.text.inverse` | Text on dark or strongly colored surfaces |
| `color.focus` | Visible keyboard focus ring |
| `color.disabled.foreground` | Disabled text and icons |
| `color.disabled.background` | Disabled control surfaces |
| `color.overlay` | Modal/backdrop overlay |
| `color.link` | Inline links where primary action color is not appropriate |
| `color.chart.*` | Data visualization palette with sufficient distinction |

Do not assign final color values to these roles until the palette is reviewed and contrast is checked.

## 4. Typography

The original design-system reference names **Tajawal** and **IBM Plex Sans Arabic**.

- General Arabic/body font stack: IBM Plex Sans Arabic, then Tajawal, then system fallbacks.
- Headings and display styles: Tajawal, then IBM Plex Sans Arabic.
- Logo wordmark: Tajawal Bold.

### Existing type scale

| Level | Size / weight | Intended use |
|---|---|---|
| Display | 36px / ExtraBold 800 | Main hero/display heading |
| Heading 1 | 28px / Bold 700 | Primary page heading |
| Heading 2 | 22px / Bold 700 | Section heading |
| Heading 3 | 18px / SemiBold 600 | Subsection/card heading |
| Body Large | 16px / Regular 400 | Main body content |
| Body Medium | 14px / Regular 400 | Supporting body content |
| Body Small / Label | 13px / Medium 500 | Labels and compact supporting text |
| Caption / Tabular | 12px / Medium 500 | Captions, metadata, compact numeric data |

### Typography rules

- Prefer the established font families and type scale.
- Keep hierarchy consistent across screens.
- Use tabular numerals for aligned prices, IDs, phone numbers, and other numeric columns where appropriate.
- Ensure Arabic text does not clip or collide with icons at supported widths.
- Use suitable line height for Arabic glyphs and multi-line labels.
- Verify that required Arabic font files/weights are actually available in each app; do not assume a font is bundled because it appears in a design reference.

### Proposed typography additions — pending approval

Define semantic text styles for:
- Button labels.
- Input labels and helper text.
- Form validation messages.
- Navigation labels.
- Table headers and dense data.
- Dialog titles and descriptions.
- Status badges.

These should map to the existing scale rather than introduce arbitrary new font sizes. Exact line-height and letter-spacing values should be confirmed in the visual implementation.

## 5. Language, Direction, and Bidirectional Text

- RTL is the default direction.
- Use Arabic-first layout and verify reading order, alignment, navigation, and directional icon behavior.
- Web: prefer CSS logical properties such as `margin-inline`, `padding-inline`, `inset-inline`, and `border-inline`.
- Flutter: use `Directionality`, localization, and direction-aware layout widgets.
- Mirror icons only when their meaning is directional.
- Do not mirror brand marks or non-directional icons.
- Handle mixed Arabic/Latin strings, URLs, email addresses, phone numbers, IDs, prices, and dates carefully.
- Use LTR isolation only for the specific content that requires it; do not flip the whole interface unnecessarily.

## 6. Layout, Spacing, and Responsive Behavior

### 6.1 Existing reference dimensions

- Web reference viewport: **1440px**.
- Android reference viewport: **375–412px**.
- Button radius: **8px**.
- Card radius: **12px**.
- Badge/tag radius: **6px**.

These are reference values, not fixed application dimensions.

### 6.2 Existing layout rules

- Build fluid layouts.
- Avoid horizontal overflow, clipped controls, and fixed-width assumptions.
- Preserve content hierarchy on small screens.
- Do not shrink desktop layouts mechanically to create mobile screens.
- Reuse repository spacing, container, and responsive conventions when they exist.

### 6.3 Proposed spacing scale — pending approval

The source reference does not define a complete spacing scale. The following 4px-based scale is a proposal for review, not an already-approved system:

| Token | Proposed value | Typical use |
|---|---:|---|
| `space-1` | 4px | Tight icon/text gap |
| `space-2` | 8px | Compact control spacing |
| `space-3` | 12px | Related elements |
| `space-4` | 16px | Default component spacing |
| `space-5` | 20px | Form groups and card content |
| `space-6` | 24px | Section spacing |
| `space-8` | 32px | Large section spacing |
| `space-10` | 40px | Page section separation |
| `space-12` | 48px | Major layout separation |
| `space-16` | 64px | Large page-level spacing |

Use the nearest semantic token rather than arbitrary values once the scale is approved. Do not force the scale onto dense data layouts where it harms usability.

### 6.4 Proposed responsive breakpoints — pending approval

The source reference does not specify a complete breakpoint table. These are suggested Web starting points only:

| Name | Proposed minimum width | Intended layout behavior |
|---|---:|---|
| Small | 640px | Wider mobile / compact tablet adjustments |
| Medium | 768px | Tablet layout changes |
| Large | 1024px | Desktop navigation and multi-column layouts |
| Extra large | 1280px | Wider desktop content and dashboard layouts |

Do not treat these values as approved until checked against actual page requirements and the current Tailwind configuration. Flutter should respond to available constraints and platform size rather than copy Web breakpoints mechanically.

### 6.5 Proposed container guidance — pending approval

- Use fluid width with a readable maximum content width.
- Keep dashboard navigation and main content visually distinct.
- Use consistent page gutters at each responsive range.
- Avoid fixed heights for text-heavy cards and content sections.
- Define grid columns per page type; do not impose one universal grid on every screen.

Exact max-widths, gutters, and grid columns require design review.

## 7. Shape, Borders, and Elevation

### Existing radius baseline

- Button: 8px.
- Card: 12px.
- Badge/tag: 6px.

### Proposed additions — pending approval

- Define a small radius token set for controls, cards, dialogs, and fully rounded pills.
- Use borders for separation before introducing shadows.
- Use elevation only to communicate layering (menus, dialogs, floating elements), not as decoration.
- Define named shadow levels only after reviewing the actual Web and Flutter rendering.
- Avoid mixing unrelated radius values within the same component family.

The source does not define an approved shadow/elevation scale or full radius scale. Do not claim specific shadow values are approved.

## 8. Component Library and Reuse

### 8.1 Existing Web reference components

The original shared React reference lists the following components/helpers:

**Brand and actions**
- `HerafyLogo`
- `Button`
- `IconButton`

**Forms and input**
- `InputField`
- `PasswordInput`
- `SearchInput`
- `TextArea`
- `SelectDropdown`
- `Checkbox`
- `RadioOption`
- `ToggleSwitch`
- `UploadDropzone`

**Content and identity**
- `ImageWithFallback`
- `Avatar`
- `VerifiedBadge`
- `RatingStars`
- `Card`

**Status and feedback**
- `RequestStatusTag`
- `QuotationStatusTag`
- `Alert`
- `EmptyState`
- `LoadingSkeleton`
- `ToastBanner`

**Navigation and overlays**
- `Breadcrumbs`
- `Tabs`
- `Modal`
- `ConfirmationDialog`
- `Pagination`

**Utility**
- `formatEGP`

These names describe the original reference implementation. The supplied Next.js repository is a separate scaffold and does not currently contain this complete `HerafyUI` component library.

### 8.2 Platform implementation rule

- Web components are implemented with React and the Web component foundation configured in the repository.
- Flutter components are implemented as native Flutter widgets.
- Do not attempt to share React components with Flutter.
- Share semantic token names, design intent, states, and interaction expectations.
- Before creating a new Web primitive, inspect the current shared UI library and the installed shadcn/Base UI setup.
- Do not create duplicate component systems or wrap primitives without adding meaningful Herafy-specific value.

### 8.3 Component behavior contract

Reusable components should document, where relevant:

- Purpose and intended use.
- Variants and sizes.
- Default, hover, pressed, focused, selected, disabled, and loading states.
- Error and validation behavior.
- Keyboard and screen-reader behavior.
- Responsive behavior.
- RTL behavior.
- Whether the component is shared or feature-specific.

Avoid adding large configuration APIs to simple components.

## 9. Component States and Interaction Patterns

The original library/showcase includes:

- Button variants: `primary`, `secondary`, `outline`, `text`, `danger`.
- Button sizes: `sm`, `md`, `lg`.
- Button states: loading and disabled.
- Input states: default, helper text, success, error, and disabled.
- Selection controls: checkbox, radio option, toggle switch.
- Feedback: info, success, warning, and error alerts; toast notifications.
- Data/status presentation: verification badges, request status tags, quotation status tags, rating stars.
- Data/navigation patterns: breadcrumbs, tabs, pagination, tables.
- System states: empty states and loading skeletons.
- Overlays: modal and confirmation dialog.

### Interaction rules

- Every interactive control needs a visible focus state.
- Disabled controls must be visually distinct and semantically disabled.
- Loading controls must prevent accidental duplicate submissions where appropriate.
- Destructive actions should use clear labels and confirmation when the consequence is significant.
- Status must never be communicated by color alone.
- Use consistent feedback for success, validation failure, and network/server failure.
- Do not show success feedback until the operation has actually succeeded.

## 10. Forms and Data Presentation

### Existing guidance

The reference includes reusable form controls, status components, tables, pagination, and a `formatEGP` utility.

### Proposed additions — pending approval

- Every input should have a visible or programmatically associated label.
- Helper text and validation errors should be associated with the relevant input.
- Validation should be understandable and close to the affected field.
- Preserve entered values when recoverable errors occur.
- Use explicit empty, loading, error, and populated states for data-driven views.
- Tables should provide a usable small-screen alternative when a wide table cannot fit.
- Currency and numeric values should use consistent locale-aware formatting.
- Do not hardcode business rules in form validation; backend validation remains authoritative.

The exact form layout, table density, and data visualization patterns should be confirmed through module designs.

## 11. Android-Specific Reference

The original Design System page includes Android bottom-navigation examples:

- Bottom navigation height: **64px**.
- Touch targets: at least **44 × 44px**.
- Active item: primary accent with a soft primary background.
- Client navigation example: Home, Services, My Requests, Cost Calculator, Account.
- Provider navigation example: Home, Requests, Quotations, My Work, Account.

These are reference patterns from the supplied showcase. Apply the relevant pattern to the matching role and approved mobile information architecture. Do not assume every screen or role must use the same navigation items.

## 12. Accessibility and Usability

The source demonstrates focus styles, disabled states, labels, and status feedback.

Requirements:

- Use semantic HTML on Web and semantic/accessibility properties in Flutter.
- Provide accessible names for icon-only buttons.
- Associate labels, hints, and validation feedback with controls.
- Preserve keyboard navigation and visible focus indicators on Web.
- Support screen readers and logical traversal order.
- Do not communicate status by color alone.
- Maintain readable contrast, especially after palette changes.
- Respect reduced-motion preferences for non-essential animation.
- Keep mobile touch targets usable.
- Ensure text scaling does not cause critical content or actions to become inaccessible.
- Verify dialogs, menus, and overlays manage focus and dismissal correctly.

### Proposed accessibility target — pending approval

The source does not define a formal conformance target. **WCAG 2.2 Level AA** is recommended as the Web target for team review. This is a recommendation, not an existing approved project commitment. Mobile accessibility should be checked with Android accessibility services and Flutter semantics.

## 13. Images and Iconography

- The existing Web reference uses `lucide-react`.
- Prefer the established Lucide icon family and consistent size/stroke patterns on Web.
- Flutter should use a consistent icon set and map icons by meaning, not by arbitrary visual similarity.
- Use approved image assets and image helper components where appropriate.
- Do not replace approved logo/artwork or add unrelated stock imagery without approval.
- Preserve image aspect ratio and define intentional crop behavior.
- Provide meaningful alternative text for informative images; decorative images should not create redundant announcements.
- Use placeholders and failure states for unavailable remote images.

A complete icon size/weight specification is not defined by the original source and requires review.

## 14. Motion and Feedback

The original source uses subtle transitions and includes the `motion` package in the original design-system implementation. It does not establish a comprehensive animation language, duration scale, or easing scale.

Rules:

- Use motion only when it communicates state, hierarchy, or continuity.
- Prefer subtle transitions consistent with existing controls.
- Avoid decorative or attention-grabbing animation by default.
- Respect reduced-motion preferences.
- Ensure motion does not delay access to important content or actions.
- For prominent or complex animation patterns, request design/product direction before implementation.

A formal motion duration/easing scale remains undefined and must not be invented as an approved standard.

## 15. Dark Theme

The original design-system reference does not establish an approved dark theme.

The supplied Next.js scaffold currently contains `.dark` CSS variables, but those values are scaffold/theme configuration and are not proof that a Herafy dark theme has been designed or approved.

Therefore:

- Treat the current product theme as light unless product/design approves otherwise.
- Do not expose a dark-mode toggle or promise complete dark-theme support based only on scaffold variables.
- If dark theme becomes a requirement, define semantic token values, component states, charts, overlays, contrast, and Flutter mapping as a dedicated design task.

## 16. Design Tokens Across Web and Flutter

The same semantic roles should map to each platform, while their technical implementation remains native.

| Design concern | Web implementation | Flutter implementation |
|---|---|---|
| Colors | CSS custom properties / Tailwind theme tokens | `ColorScheme` and theme extensions |
| Typography | CSS font faces and text styles | `TextTheme` and bundled font configuration |
| Spacing | CSS/Tailwind spacing tokens | Shared constants or theme extensions |
| Radius | CSS border-radius tokens | `BorderRadius` constants |
| Elevation | CSS shadows | Material elevation/shadows where appropriate |
| Components | React components | Flutter widgets |
| Direction | `dir`, CSS logical properties | `Directionality` and direction-aware widgets |

Do not duplicate token values manually across many files. Maintain a documented source of truth and update both platform mappings when a shared design decision changes.

## 17. Source of Truth and Repository Alignment

### Original design-system reference files

The original reference identified these files:

| File | Responsibility |
|---|---|
| `src/pages/DesignSystemPage.tsx` | Showcase, color list, typography, layout, Android examples |
| `src/components/ds/HerafyUI.tsx` | Shared reusable UI components and variants |
| `src/index.css` | Font stack, RTL, CSS variables, base styles |
| `src/App.tsx` | Root application shell and RTL wrapper |

These paths belong to the original supplied design-system implementation, not necessarily the current Next.js repository.

### Current Next.js repository snapshot

The inspected Next.js repository currently includes:

- `src/app/globals.css` for global CSS and theme variables.
- `src/app/layout.tsx` for the root document and font setup.
- `components.json` configured with `style: "base-nova"`, Lucide icons, and `rtl: false`.
- `@base-ui/react` and the `shadcn` CLI in `package.json`.

The current scaffold's root layout uses `lang="en"` and the imported font subsets are Latin-only. Its CSS theme values also differ from the original Herafy palette. These are implementation gaps to resolve during the relevant foundation/setup task; this document does not silently claim they are already fixed.

The Flutter repository's actual theme/token source must be inspected when the mobile project is available. Do not invent file paths for it here.

If implementation and this document differ, inspect the current source and approved decisions. Do not silently overwrite newer approved changes with stale reference values.

## 18. Known Gaps and Approval Register

The original source does not fully define the following. Proposed values or targets in this document remain pending approval:

| Area | Current state | Next decision |
|---|---|---|
| Full spacing scale | Not defined | Review proposed 4px-based scale |
| Complete Web breakpoints | Not defined | Validate proposed breakpoints against real layouts |
| Container widths and grid | Not defined | Define per page family |
| Full radius scale | Only button/card/badge examples | Confirm additional radius tokens |
| Shadow/elevation scale | Not defined | Define only if needed by actual UI |
| Semantic foreground/focus tokens | Incomplete | Confirm token roles and palette values |
| Typography line heights | Not fully defined | Validate Arabic text rendering |
| Full component specifications | Component names/states partly documented | Add specs as components are implemented |
| Icon sizing rules | Lucide usage documented, full scale absent | Confirm icon size/stroke guidance |
| Motion timing/easing | Not defined | Keep subtle motion until approved |
| Dark theme | Not approved | Product/design decision required |
| Accessibility conformance | No formal target | Review WCAG 2.2 AA recommendation |
| Flutter theme mapping | Not yet inspected in a Flutter repo | Define when Flutter implementation is available |
| Cross-platform token source | Not defined | Choose and document a single maintenance process |

## 19. Change Management

- Existing approved values and patterns should not be changed casually.
- New token roles, scales, themes, or interaction patterns must be proposed with a clear reason.
- Mark recommendations as proposals until approved.
- When a shared token changes, check both Web and Flutter mappings.
- Avoid broad redesigns or migrations inside unrelated feature tasks.
- Module-specific UI requirements belong in the module's design documentation, provided they do not conflict with this shared system.
