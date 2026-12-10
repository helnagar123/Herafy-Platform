# Module 01 — Authentication & Authorization: Phase 3 — Design Specification

**Platform:** Web (`frontend/web` — Next.js `16.4.6`, React `19.3.0`, TypeScript `^5`, Tailwind CSS `4.3.3`)  
**Module:** Authentication & Authorization (Module 1 of 11)  
**Approval State:** Approved — Proceed to Phase 4 — Coding  
**Date:** 2026-12-01  

---

## 1. References Received

### 1.1 Visual UI References (User-Supplied Screenshots)
1. **Registration Screen Reference** (`media_1796150533443_12d667fb.png`) — Account type selection, Egyptian phone input, password + confirm password, submit CTA, login link.
2. **Login Screen Reference** (`media_1796150551773_0072355b.png`) — Egyptian phone-only login, password input, remember-me checkbox, forgot-password link, submit CTA, register link.
3. **OTP Verification Screen Reference** (`media_1796150563156_ac89798f.png`) — SMS 6-digit OTP verification card with icon badge, phone subtitle, 6 digit boxes, resend timer/action, verify button, and prototype preview links.
4. **Forgot Password — Step 1 Reference** (`media_1796150571701_645dab80.png`) — Registered phone input, send OTP CTA, return to login link.
5. **Forgot Password — New Password Reference** (`media_1796150581011_f892954c.png`) — New password + confirmation inputs, save CTA.
6. **Forgot Password — Success Reference** (`media_1796150589166_eee3af38.png`) — Green checkmark badge, success heading/subtitle, return to login CTA.
7. **Approved Authentication Error States Reference** (`media_1796150600079_6db35840.png`) — Seven semantic Arabic error/warning/session-expired banners with contextual actions.

### 1.2 Animation & Interaction Requirements (User-Supplied)
- Connected RTL-aware page transitions across Registration → OTP, Login → Dashboard, and Forgot Password steps.
- Animated Registration Progress Indicator (Registration → OTP Verification → Completion).
- Smooth form micro-interactions (focus/blur, role selection, password toggle, validation error entry/exit, button states).
- Animated operation feedback (loading, success, error).
- Auto-advancing, auto-submitting 6-digit OTP experience (no manual Verify button required).
- Smooth consistent Dashboard Entry transition across Client, Service Provider, and Administrator dashboards.

### 1.3 Baseline Architecture & Design Documents
- [HERAFY_DESIGN_SYSTEM.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/frontend/web/agent-docs/Module%2000%20-%20Design/HERAFY_DESIGN_SYSTEM.md)
- [HERAFY_WEB_ARCHITECTURE_DESIGN.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/frontend/web/agent-docs/Module%2000%20-%20Design/HERAFY_WEB_ARCHITECTURE_DESIGN.md)
- [planning.md](file:///w:/College%20-%20Materials/Graduated%20project/Herafy/Implementation/herafy-platform/frontend/web/agent-docs/Module%2001%20-%20Authentication%20%26%20Authorization/planning.md) (Approved)

---

## 2. Reference Interpretation

### 2.1 Confirmed Visual Elements from Reference Images
- **Page Canvas & Auth Card:**
  - Warm neutral background (`#FAF9F7`), centered white card (`#FFFFFF`), `1px` border (`#EAE5DF`), `12px` border radius, generous inner padding, clean single-column hierarchy.
  - RTL Arabic copy aligned to the right (`text-start`) for headings, labels, and descriptions; centered footer links and success state content.
- **Registration (`/register`):**
  - Title: `إنشاء حساب جديد`; subtitle: `اختر نوع الحساب المناسب. يتم تأكيد الحساب عبر رسالة نصية SMS.`
  - Two mutually exclusive selectable role cards under `نوع الحساب`:
    - `حساب عميل (صاحب شقة / منزل)` — `لطلب خدمات التشطيب ومقارنة عروض الأسعار واستخدام حاسبة التكلفة`
    - `حساب مقدم خدمة (حرفي أو مقاول)` — `لاستقبال الطلبات وتقديم عروض الأسعار وإدارة معرض الأعمال (يتم تحديد التخصص لاحقاً)`
    - Selected card uses warm tinted background (`#FBF5F1`), terracotta border (`#B65D3A`), and filled terracotta radio dot.
    - **Confirmed Scope Detail:** Provider specialty/subtype is deferred (`يتم تحديد التخصص لاحقاً`).
  - Inputs: `رقم الهاتف المصري *`, `كلمة المرور *` (hint: `8 أحرف على الأقل تتضمن أرقاماً وحروفاً`), `تأكيد كلمة المرور *`.
  - Primary CTA: `متابعة وتأكيد رقم الهاتف`; footer: `لديك حساب بالفعل؟ تسجيل الدخول`.
- **Login (`/login`):**
  - Title: `تسجيل الدخول إلى حرفي`; subtitle: `الدخول برقم الهاتف المصري المسجل فقط (لا يُستخدم البريد الإلكتروني للدخول)`.
  - **Confirmed Input Rule:** Egyptian phone number (`11` digits) + password (no email input on Client/Provider login).
  - Row with `تذكرني على هذا الجهاز` checkbox + `نسيت كلمة المرور؟` link.
  - Primary CTA: `تسجيل الدخول`; footer: `ليس لديك حساب بعد؟ إنشاء حساب جديد`.
- **OTP Verification (`/verify-otp`):**
  - Soft terracotta icon badge (`UserCheck`), title `تأكيد رقم الهاتف (SMS)`, subtitle `أرسلنا رمز تحقق مكون من 6 أرقام إلى الرقم {phone}`.
  - 6 individual digit boxes, countdown `يمكنك إعادة الإرسال خلال MM:SS`, and `إعادة إرسال الرمز` action.
- **Forgot Password (`/forgot-password`):**
  - Step 1 (Image 4): Soft terracotta key icon badge (`KeyRound`), title `استعادة كلمة المرور`, subtitle `أدخل رقم الهاتف المسجل في حسابك لإرسال رمز تحقق SMS وإعادة تعيين كلمة المرور.`, input `رقم الهاتف المسجل`, CTA `إرسال رمز التحقق`, footer link `العودة لتسجيل الدخول`.
  - Step 2 (implied between Images 4 & 5): 6-digit SMS OTP verification step using the same OTP interaction pattern for password recovery.
  - Step 3 (Image 5): Title `تعيين كلمة مرور جديدة`, subtitle `اختر كلمة مرور قوية مكونة من 8 أحرف على الأقل مع أرقام.`, inputs `كلمة المرور الجديدة` & `تأكيد كلمة المرور الجديدة`, CTA `حفظ كلمة المرور الجديدة`.
  - Step 4 (Image 6): Centered green icon badge (`#EEF7F2` / `#1F7A4C`), title `تم تغيير كلمة المرور بنجاح`, subtitle `يمكنك الآن تسجيل الدخول باستخدام رقم هاتفك وكلمة المرور الجديدة.`, CTA `الانتقال إلى تسجيل الدخول`.
- **Error Banners (Image 7):**
  - Seven semantic Arabic alert cards covering: invalid credentials, unverified phone, expired OTP, rate limit exceeded, admin-suspended account, network failure, and session expired.

### 2.2 Identified Conflicts (`Conflict` — Requires Confirmation)
1. **OTP Verify Button vs Auto-Submit (`Conflict`):**
   - **Image 3** shows a primary CTA button (`تأكيد الرمز والمتابعة`) and two bottom demo links (`معاينة: رمز خاطئ · معاينة: رمز منتهي`).
   - **Animation Requirement #5** explicitly states: *"When the final required digit is entered, automatically trigger OTP verification. The user must NOT need to press a Verify button manually."*
   - **Recommended Resolution (`Proposal`):** Remove the manual Verify button in production UI and replace that slot with a live verification status indicator (animated spinner + `جاري التحقق من الرمز...` during verification, transitioning to an animated success check before navigating). Also exclude the prototype `معاينة: ...` links from production UI.
2. **OTP Digit Input Direction (`Conflict` / RTL Detail):**
   - In **Image 3**, digits appear visually right-to-left (`0` on the right, `4` on the left). Per `HERAFY_DESIGN_SYSTEM.md` §5 (*"Use LTR isolation only for the specific content that requires it"* for numbers/codes), numeric OTP codes should be entered and read **left-to-right (`dir="ltr"`)** so typing `1-2-3-4-5-6` displays `1 2 3 4 5 6` from left to right.
   - **Recommended Resolution (`Proposal`):** Apply `dir="ltr"` to the 6-box OTP group container so focus auto-advances left-to-right (box 1 → box 6) naturally matching numeric order, while keeping surrounding labels/timers RTL.
3. **Registration Progress Indicator (`Conflict` / Addition):**
   - **Image 1** and **Image 3** do not draw a step progress bar, whereas **Animation Requirement #2** requires an animated progress indicator across Registration → OTP Verification → Completion.
   - **Recommended Resolution (`Proposal`):** Add a compact 3-step `RegistrationProgress` indicator inside the shared auth header/card top for registration & registration-OTP flows without altering the rest of Image 1/3 layout.
4. **Forgot Password Inline Transitions vs Separate Routes:**
   - **Approved `planning.md`** specifies `/forgot-password` as a single route, while **Images 4, 5, 6** show distinct card states (Request Phone → [OTP] → New Password → Success).
   - **Recommended Resolution (`Proposal`):** Implement `/forgot-password` as a multi-step flow within `/forgot-password` (preserving connected slide/fade transitions between steps inside the auth card) rather than inventing extra unapproved URLs.
5. **Hardcoded Durations in Error Copy (Image 7):**
   - Image 7 text mentions `3 دقائق` and `15 دقيقة`. Per Skill §2.1, Frontend must NOT enforce or assume expiry/lockout durations independently. Frontend maps Backend error responses to the approved Arabic banner messages (using Backend-supplied message/duration if returned, or the approved copy when mapped to the corresponding Backend error code).

### 2.3 Screens Not Shown in Reference Images (`Proposal` — Requires Approval)
1. **Shared Auth Header / Brand Mark (`HerafyLogo`):** Place `HerafyLogo` above the auth card on `(auth)` and `(admin-auth)` pages per `HERAFY_DESIGN_SYSTEM.md` §1.
2. **Administrator Login (`/admin/login`):** Dedicated isolated card matching Image 2's visual language with:
   - Distinct administrative badge (`ShieldCheck` icon in `#F5E9E3` / `#B65D3A`), heading `بوابة دخول الإدارة`, subtitle clarifying restricted admin access.
   - Credential input (`Proposal`: support identifier label aligned once Backend confirms whether Admin logs in by email or phone — do not assume until Backend confirms; placeholder contract field in design).
   - Password input with toggle, `تسجيل الدخول إلى لوحة الإدارة` CTA, **no** public registration link, and **no** Client/Provider switching.
3. **Public Landing Page (`/`):** Minimal Arabic RTL welcome screen with `HerafyLogo`, brief Herafy platform description, and two CTAs (`تسجيل الدخول` → `/login`, `إنشاء حساب جديد` → `/register`), plus quick jump to the user's dashboard if already authenticated.
4. **Role-Based Dashboard Shells (`/client/dashboard`, `/provider/dashboard`, `/admin/dashboard`):**
   - Unified responsive `DashboardShell` using `#FAF9F7` background, `#FFFFFF` top bar + right-side RTL sidebar (`260px` desktop, slide-over drawer on mobile `< 1024px`), `#EAE5DF` borders, role badge, user identifier, and `تسجيل الخروج` button.
   - Role-specific navigation items (active overview route + disabled/upcoming Module 02+ indicators clearly labeled so users never hit broken 404 routes):
     - **Client:** الرئيسية (نشط)، الخدمات، طلباتي، حاسبة التكلفة (قادماً في الوحدات التالية).
     - **Service Provider:** الرئيسية (نشط)، الطلبات المتاحة، عروضي، معرض الأعمال، التوثيق (قادماً في الوحدات التالية).
     - **Administrator:** الرئيسية (نشط)، إدارة المستخدمين، توثيق مقدمي الخدمة، البلاغات، الخدمات (قادماً في الوحدات التالية).
5. **Unauthorized Page (`/unauthorized`):** Centered `#FFFFFF` card on `#FAF9F7` background with warning icon badge (`#FEF6E7` / `#B45309`), heading `غير مصرح لك بالوصول إلى هذه الصفحة`, supporting explanation, and primary CTA `العودة إلى لوحتي` (navigating to the user's own role dashboard, or `/login` if session expired).

---

## 3. Screen & Component Inventory

### 3.1 App Router Pages & Layouts
| Path | Type | Responsibility |
|---|---|---|
| `src/app/layout.tsx` | Server Layout | Root `<html lang="ar" dir="rtl">`, Tajawal & IBM Plex Sans Arabic fonts, `AppProviders` |
| `src/app/(public)/page.tsx` | Server/Client Page | Public entry `/` |
| `src/app/(auth)/layout.tsx` | Client/Server Shell | Centered warm-neutral auth shell + `HerafyLogo` + transition wrapper |
| `src/app/(auth)/register/page.tsx` | Page | Renders `RegisterForm` + `RegistrationProgress` |
| `src/app/(auth)/verify-otp/page.tsx` | Page | Renders `OtpVerificationView` (+ `RegistrationProgress` when `flow=register`) |
| `src/app/(auth)/login/page.tsx` | Page | Renders `LoginForm` + contextual auth error banners (e.g. session expired) |
| `src/app/(auth)/forgot-password/page.tsx` | Page | Renders multi-step `ForgotPasswordFlow` |
| `src/app/(admin-auth)/layout.tsx` | Shell | Isolated Admin auth shell (no links to public registration) |
| `src/app/(admin-auth)/admin/login/page.tsx` | Page | Renders `AdminLoginForm` |
| `src/app/(client)/layout.tsx` & `client/dashboard/page.tsx` | Protected Layout + Page | Client `DashboardShell` + `AuthGuard(role="Client")` + overview |
| `src/app/(provider)/layout.tsx` & `provider/dashboard/page.tsx` | Protected Layout + Page | Provider `DashboardShell` + `AuthGuard(role="ServiceProvider")` + overview |
| `src/app/(admin)/layout.tsx` & `admin/dashboard/page.tsx` | Protected Layout + Page | Admin `DashboardShell` + `AuthGuard(role="Administrator")` + overview |
| `src/app/unauthorized/page.tsx` | Page | Access denied view for wrong-role navigation |

### 3.2 Reusable UI & Feature Components
- **Primitives (`src/components/ui/` — Base UI / shadcn styled with Herafy tokens):**
  - `Button` (variants: `primary`, `secondary`, `outline`, `ghost`, `danger`; sizes `sm`, `md`, `lg`; `loading` prop)
  - `Input`, `Label`, `Card`, `Checkbox`, `Badge`, `Separator`
- **Shared Herafy Components (`src/components/shared/`):**
  - `HerafyLogo` — Terracotta rounded square containing `ح` + `حرفي` in Tajawal Bold (`HERAFY_DESIGN_SYSTEM.md` §1)
  - `PhoneInput` — RTL-safe input with phone icon, `dir="ltr"` numeric alignment, `inputMode="tel"`
  - `PasswordInput` — Masked input with accessible eye visibility toggle (`إظهار كلمة المرور` / `إخفاء كلمة المرور`)
  - `OtpInput` — 6-box accessible OTP input with auto-advance, backspace reverse, paste distribution, shake-on-error, and completion callback
  - `FormAlert` — Renders semantic status banners (`error`, `warning`, `info`, `success`) matching Image 7 with optional action button
  - `PageTransition` / `StepTransition` — Reusable RTL-aware transition wrappers
- **Layout Components (`src/components/layouts/`):**
  - `AuthShell` — Warm neutral canvas, brand header, animated card container
  - `DashboardShell` — Responsive RTL header + role-based sidebar + mobile drawer + logout control
- **Feature Components (`src/features/authentication/components/`):**
  - `RoleSelectionCards`, `RegistrationProgress`, `RegisterForm`, `OtpVerificationCard`, `LoginForm`, `AdminLoginForm`, `ForgotPasswordFlow`, `AuthGuard`, `GuestOnlyGuard`

---

## 4. Design System Mapping

### 4.1 Color Tokens (`src/app/globals.css`)
Mapped directly to `HERAFY_DESIGN_SYSTEM.md` §3.1 (light theme only; scaffold `.dark` rules removed/unused):

| CSS Token | Value | Usage |
|---|---|---|
| `--primary` / `--color-primary` | `#B65D3A` | Primary buttons, active links, selected radio border/dot, focus accents |
| `--primary-hover` | `#8F452C` | Button/link hover |
| `--primary-active` | `#7A3923` | Pressed state |
| `--primary-light` | `#F5E9E3` | Icon badges, active nav pill background |
| `--primary-tint` | `#FBF5F1` | Selected role card background |
| `--primary-foreground` | `#FFFFFF` | Text/icons on `#B65D3A` |
| `--background` | `#FAF9F7` | Main page canvas |
| `--surface` / `--card` | `#FFFFFF` | Auth cards, dashboard cards, inputs |
| `--surface-muted` | `#F5F2EE` | Muted panels, skeleton surfaces |
| `--text-primary` / `--foreground` | `#292521` | Headings, primary labels, input values |
| `--text-secondary` | `#77716B` | Subtitles, helper descriptions, secondary labels |
| `--text-muted` | `#A19A93` | Placeholders, disabled timer text |
| `--border` | `#EAE5DF` | Card borders, input outlines |
| `--divider` | `#F0ECE7` | Horizontal dividers inside auth cards |
| `--success` / `--success-bg` | `#1F7A4C` / `#EEF7F2` | Verified OTP badge, password reset success |
| `--warning` / `--warning-bg` | `#B45309` / `#FEF6E7` | Unverified phone banner, network warning |
| `--error` / `--error-bg` | `#B91C1C` / `#FDECEC` | Field errors, invalid credentials, expired OTP, locked/banned |
| `--info` / `--info-bg` | `#374151` / `#F3F4F6` | Session-expired neutral/info banner |
| `--focus-ring` | `#B65D3A` (`2px` outline + `2px` offset or `ring-primary/25`) | Visible keyboard focus (`Proposal` mapped to primary accent) |

### 4.2 Typography & Radii
- **Body font:** `IBM Plex Sans Arabic` (weights 400, 500, 600, 700, `subsets: ['arabic', 'latin']`).
- **Heading & Logo font:** `Tajawal` (weights 500, 700, 800, `subsets: ['arabic', 'latin']`).
- **Type scale:** Matches `HERAFY_DESIGN_SYSTEM.md` §4 (`Heading 1` `28px/700` or `Heading 2` `22px/700` for card titles, `Body Medium` `14px/400` subtitles, `Body Small` `13px/500` labels, `Caption` `12px/500` hints & errors).
- **Radii:** Button & Input `8px`, Card `12px`, Badge/OTP box `8px–10px` (`6px` for small status tags).
- **RTL / LTR Rules:**
  - `<html lang="ar" dir="rtl">` globally; logical CSS properties (`ps-*`, `pe-*`, `ms-*`, `me-*`, `start-*`, `end-*`) everywhere.
  - Phone numbers, OTP digit boxes (`Proposal`), and countdown numerals (`tabular-nums`) use LTR isolation (`dir="ltr"`).

---

## 5. User Flow and Navigation

```mermaid
flowchart TD
    Public["/ (Public Entry)"] -->|تسجيل الدخول| Login["/login"]
    Public -->|إنشاء حساب| Register["/register"]
    AdminLink["/admin/login (Direct Admin URL)"] --> AdminLogin["/admin/login"]

    Register -->|Submit valid Client/Provider| VerifyOTP["/verify-otp?flow=register"]
    VerifyOTP -->|Auto-verify on 6th digit succeeds| RoleRoute{"Authenticated Role?"}
    RoleRoute -->|Client| ClientDash["/client/dashboard"]
    RoleRoute -->|Service Provider| ProviderDash["/provider/dashboard"]
    VerifyOTP -->|If Backend does not auto-login| Login

    Login -->|Valid + Verified| RoleRoute
    Login -->|Unverified phone banner CTA| VerifyOTP
    Login -->|نسيت كلمة المرور؟| Forgot["/forgot-password"]

    Forgot -->|"Step 1: Phone"| ForgotOTP["Step 2: 6-Digit SMS OTP (Auto-verify)"]
    ForgotOTP -->|"Step 3: New Password"| ForgotSuccess["Step 4: Success Card"]
    ForgotSuccess -->|الانتقال إلى تسجيل الدخول| Login

    AdminLogin -->|Valid Admin JWT| AdminDash["/admin/dashboard"]

    ClientDash & ProviderDash & AdminDash -->|Unauthenticated| LoginOrAdmin{"Route Prefix?"}
    LoginOrAdmin -->|/admin/*| AdminLogin
    LoginOrAdmin -->|/client/* or /provider/*| Login
    ClientDash & ProviderDash & AdminDash -->|Wrong Role| Unauthorized["/unauthorized"]
    Unauthorized -->|العودة إلى لوحتي| RoleRoute
    ClientDash & ProviderDash & AdminDash -->|تسجيل الخروج| Login
```

*(Note: Whether `/verify-otp` auto-authenticates via JWT or redirects to `/login` depends on the final Backend OTP verification response contract; both paths are supported cleanly via the service response handler.)*

---

## 6. Interaction & Animation Specification (`Proposal` Timing & Curves)

### 6.1 Implementation Approach (`Proposal — Requires Approval`)
- **Recommended (`Option 1 — Zero New Dependencies`):** CSS `@keyframes` + Tailwind CSS 4 transitions + `tw-animate-css` (already installed) + lightweight React state transition wrappers, with global `@media (prefers-reduced-motion: reduce)` fallback reducing durations to `0.01ms` / disabling transforms.
- **Alternative (`Option 2`):** Install `motion` package if Spring/shared-element `layoutId` transitions are preferred (requires dependency approval).

### 6.2 Reusable Motion Tokens (`Proposal`)
| Token | Duration | Easing | Use |
|---|---|---|---|
| `--motion-fast` | `150ms` | `cubic-bezier(0.2, 0, 0, 1)` | Hover, active press, focus ring, password eye icon swap |
| `--motion-base` | `240ms` | `cubic-bezier(0.22, 1, 0.36, 1)` | Role card selection, error banner enter/exit, progress step fill, OTP digit pop |
| `--motion-page` | `300ms` | `cubic-bezier(0.22, 1, 0.36, 1)` | Connected auth card transitions, Forgot Password step swap, Dashboard entry |
| `--motion-feedback` | `360ms` | `cubic-bezier(0.34, 1.56, 0.64, 1)` (subtle overshoot) | OTP/reset success checkmark reveal (kept subtle; disabled under `prefers-reduced-motion`) |

### 6.3 Mapped Animations by Workflow Stage

| Area | Trigger | Expected RTL Behavior | Duration / Curve |
|---|---|---|---|
| **1. Connected Page Transitions** | Navigating `/register` → `/verify-otp`, `/login` → dashboard, or Forgot Password Steps 1 → 2 → 3 → 4 | Outgoing card/step fades out (`opacity: 1 → 0`, slight inline-end shift `-12px` in RTL); incoming card/step enters from inline-start (`translateX(-16px) → 0` in RTL, `opacity: 0 → 1`) inside the persistent `AuthShell` so brand/background remain stationary | `300ms` `cubic-bezier(0.22, 1, 0.36, 1)` |
| **2. Registration Progress Indicator** | Entering `/register` (Step 1), moving to `/verify-otp?flow=register` (Step 2), OTP verification success (Step 3) | 3-step horizontal RTL progress track (`1. بيانات الحساب` → `2. تأكيد الهاتف` → `3. اكتمال التسجيل`): connector line width animates smoothly (`scaleX` from right/start), active circle pulses softly once, completed step transitions to `#1F7A4C` checkmark | `240ms`–`300ms` ease-out |
| **3. Form Micro-Interactions** | Input focus/blur; Role card click; Eye icon toggle; Validation error appear/clear; Button hover/press/disabled/loading | - Input border & soft focus ring animate (`150ms`).<br>- Role card background (`#FFFFFF` → `#FBF5F1`), border (`#EAE5DF` → `#B65D3A`), and radio dot scale (`0.6 → 1`) transition smoothly (`240ms`).<br>- Validation message expands via smooth grid-row/opacity reveal (`200ms`).<br>- Primary button darkens to `#8F452C` on hover, scales `0.985` on `:active`, shows inline spinner on `loading` (`150ms`). | `150ms`–`240ms` |
| **4. Operation Feedback** | API mutation pending / success / error (`FormAlert`) | - Pending: submit button disabled + inline spinner.<br>- Error (`FormAlert`): slides down slightly + fades in (`240ms`), preserving all entered form fields.<br>- Success: green badge scales in subtly (`360ms`) before smooth transition (`~650ms` brief confirmation pause, non-blocking for screen readers) to next step/dashboard. | `240ms`–`360ms` |
| **5. OTP Input Experience (Special Requirement)** | Digit typed, Backspace pressed, Paste, 6th digit entered, Verifying, Success, Error | - **Digit typed:** Box gets brief scale/border highlight (`150ms`), focus automatically moves to the next box.<br>- **Backspace:** Clears current box if filled, or moves focus backward to previous box and clears it.<br>- **Paste:** Distributes pasted 6 digits across boxes and auto-triggers verification if 6 digits are filled.<br>- **6th digit entered:** **Automatically triggers verification immediately** — no manual Verify button click needed.<br>- **Verifying:** OTP boxes lock (`disabled`/read-only) and show smooth inline loading spinner (`جاري التحقق من الرمز...`).<br>- **Success:** Boxes tint `#EEF7F2` / `#1F7A4C` + animated success checkmark (`360ms`), progress indicator reaches Step 3, then connected transition proceeds to Dashboard (or Login per Backend contract).<br>- **Error:** Horizontal gentle shake (`280ms`, `±6px`), boxes border turns `#B91C1C`, error `FormAlert` appears below, inputs unlock so user can edit or clear and re-enter immediately. | `150ms` focus; `280ms` error shake; `360ms` success reveal |
| **6. Dashboard Entry** | Redirect to `/client/dashboard`, `/provider/dashboard`, or `/admin/dashboard` after successful login/OTP | `DashboardShell` renders cleanly: sidebar slides in gently from inline-start (right in RTL), top bar fades in, and main overview card enters with `opacity: 0 → 1` + `translateY(8px → 0)` (`300ms`) so dashboard arrival feels like a continuous step from login. | `300ms` `cubic-bezier(0.22, 1, 0.36, 1)` |

---

## 7. UI States

Every interactive screen defines all 5 standard states:
1. **Default / Idle:** Clean form controls with semantic `#EAE5DF` borders and placeholder formatting hints (e.g., `01019482731`).
2. **Focus / Active:** Visible `2px` primary focus ring (`#B65D3A`), active role card `#FBF5F1` tint.
3. **Loading / Submitting:** Disabled controls/buttons to prevent duplicate submissions, inline spinner on active CTA or OTP verification status row, `<Suspense>` skeleton fallback inside protected dashboard layouts (`cacheComponents: true` compliance).
4. **Error (Field + Banner):**
   - Field-level: red border `#B91C1C`, concise Arabic message below input, `aria-invalid="true"`.
   - Operation-level (`FormAlert` matching Image 7): invalid credentials, unverified phone (with `إرسال رمز التحقق` CTA), expired OTP (with `إعادة إرسال الرمز` CTA), rate limit exceeded, admin-banned account, network disconnection (with `إعادة المحاولة` CTA), session expired (with `تسجيل الدخول` CTA).
5. **Success:** Brief non-jarring confirmation state (e.g., green OTP verification feedback, Image 6 password-reset success card, toast confirmation via Sonner RTL) followed by expected transition.

---

## 8. Responsive & Platform Behavior

- **Breakpoints (`HERAFY_DESIGN_SYSTEM.md` §6.4):**
  - **Mobile (`375px` – `639px`):** Full-width auth cards (`max-w-md` with `16px` horizontal viewport padding), OTP 6-digit boxes sized fluidly (`w-11 h-12` to `w-12 h-13`, `gap-2`) so 6 boxes fit cleanly within `375px` without horizontal overflow; `DashboardShell` uses top bar + slide-over RTL drawer.
  - **Tablet (`768px` – `1023px`):** Centered auth card (`440px–480px`), collapsible/drawer dashboard navigation.
  - **Desktop (`1024px+` / `1440px`):** Centered auth card on `#FAF9F7` canvas; `DashboardShell` displays fixed right-side RTL sidebar (`260px`) + fluid main content area (`max-w-6xl`).
- **Next.js 16 Architecture Boundaries:**
  - Server Components for route shells/metadata; Client Components (`'use client'`) scoped strictly to interactive forms, `OtpInput`, `AuthGuard`, `DashboardShell` drawer state, and `AppProviders`.
  - Dynamic auth/cookie reads wrapped in `<Suspense>` boundaries per `cacheComponents: true`.

---

## 9. Accessibility Considerations

- **Target:** WCAG 2.2 Level AA (`Proposal` from `HERAFY_DESIGN_SYSTEM.md` §12).
- **Forms:** Every `<input>` has a programmatically associated `<label>`, `aria-invalid`, and `aria-describedby` linking hint + error messages; required fields use clear visual `*` and `aria-required="true"`.
- **OTP Group:** Container uses `role="group"` with `aria-label="رمز التحقق المكون من 6 أرقام"`, each box has `aria-label="الرقم 1 من 6"` … `6 من 6`, `inputMode="numeric"`, `autoComplete="one-time-code"` on the first box.
- **Role Cards:** Implemented with native semantic `<input type="radio">` inside `<fieldset>` / `<legend>` (or Base UI Radio Group) for full keyboard Arrow/Space/Tab support.
- **Dynamic Feedback:** `FormAlert` and OTP verification status use `role="alert"` / `aria-live="polite"` so screen readers announce errors, loading, and success without stealing focus unexpectedly.
- **Buttons & Icons:** Password visibility toggles and mobile menu toggles have explicit Arabic `aria-label`s; decorative icons use `aria-hidden="true"`.
- **Reduced Motion:** Global `@media (prefers-reduced-motion: reduce)` disables slide/shake/scale transforms while keeping instant state visibility.

---

## 10. Open Questions & Items Requiring Design Approval

Please review and confirm the following before moving to **Phase 4 — Coding**:

1. **Conflict — OTP Auto-Verify vs Image 3 Verify Button:** Confirm removing the manual `تأكيد الرمز والمتابعة` button in favor of automatic verification on the 6th digit (with inline loading, success reveal, and retry/resend on error) and excluding the prototype `معاينة: ...` links.
2. **Conflict — OTP Digit Direction (`dir="ltr"`):** Confirm laying out the 6 OTP boxes left-to-right (`dir="ltr"`) so `1-2-3-4-5-6` reads naturally left-to-right while keeping labels and timers RTL.
3. **Animation Implementation (`Option 1` vs `Option 2`):** Confirm **Option 1** (zero new dependencies: CSS keyframes + Tailwind CSS 4 + `tw-animate-css` + `prefers-reduced-motion`) vs **Option 2** (adding the `motion` package).
4. **Registration Progress Indicator Placement:** Confirm adding the 3-step `RegistrationProgress` bar at the top of the `/register` and registration `/verify-otp` cards.
5. **Unshown Screens (`Proposal`):** Confirm the proposed designs for `/admin/login` (separate Admin portal card), `/` public entry page, `/unauthorized` card, and the initial Client / Service Provider / Administrator `DashboardShell` layouts.
6. **Backend Contract Dependencies (Carried from `planning.md`):** Confirm proceeding to Coding once Design is approved using isolated contract-ready service/schema adapters (with JWT transport/storage and exact endpoint DTOs wired when Backend publishes them).
