# Module 01 — Authentication & Authorization: UI & Flow Design Specification

**Platform:** Mobile (Flutter)  
**Module:** 1. Authentication & Authorization (`Module Order: 1 of 11`)  
**Document Phase:** Phase 3 — Design  
**Approval State:** `Approved`

---

## 1. References Received

1. **Primary UI & Interactive Workflow Reference (`Confirmed`):**
   - Live interactive Herafy prototype at `https://ai.studio/apps/d1ed1e93-51c7-4ce9-b57c-e4cc625d79e7`, inspected directly via Chrome DevTools across sections:
     - `01 نظام التصميم` (Herafy Design System tokens, button variants, typography, Android bottom nav)
     - `02 المصادقة` (Unified Auth screens: Login, Registration, OTP Verification, Forgot Password, Reset Password, Password Change Success, and 7 Auth Error States)
     - `02 حالات النظام` (`403 غير مصرح` unauthorized screen pattern)
     - `03 العميل (أندرويد)` (Client Android Splash, Auth screens, `AndroidShell` top/bottom bars, 5-tab bottom navigation)
     - `04 مقدم الخدمة (أندرويد)` (Provider Android Splash, Auth screens, `AndroidShell`, 5-tab bottom navigation)
     - `05 لوحة الإدارة` (Confirmed Web-only Admin architecture; no mobile Admin shell)
2. **Shared Project References (`Confirmed`):**
   - `agent-docs/Module 00 - Design/HERAFY_DESIGN_SYSTEM.md`
   - `agent-docs/Module 00 - Design/HERAFY_FLUTTER_ARCHITECTURE_DESIGN.md`
   - `frontend/mob/AGENTS.md`
   - `agent-docs/Module 01 - Authentication & Authorization/planning.md` (Approved)
3. **Animation & Workflow Reference (`Confirmed` from Interactive Prototype):**
   - The interactive prototype explicitly mandates a **flat, restrained visual language**: subtle color/border transitions on interaction, circular loading spinner inside primary buttons, live 1-second OTP countdown tick, password visibility toggle, and inline alert insertion. No heavy motion, slide/bounce transitions, or modal dialogs are used in Auth.

---

## 2. Reference Interpretation & Reconciliation

### 2.1 Visual Language Alignment (`Confirmed`)
The AI Studio prototype and `HERAFY_DESIGN_SYSTEM.md` are **100% consistent** on tokens and visual principles:
- **Light Theme Only:** `#FAF9F7` page background, `#FFFFFF` cards/inputs/bars, `1px solid #EAE5DF` borders, zero gradients, zero heavy shadows.
- **60 / 30 / 10 Visual Balance:** Warm neutral background (60%), crisp white bordered surfaces (30%), terracotta `#B65D3A` strictly for primary CTAs, active nav items, selected borders, and key links (10%).
- **Arabic-Only RTL:** Full RTL layout (`Locale('ar')`, `TextDirection.rtl`) with selective LTR isolation (`TextDirection.ltr`) strictly for Egyptian phone numbers, OTP digit boxes, countdown timer (`00:XX`), and password fields.
- **Typography:** System Arabic fallback configured cleanly to the exact Design System scale (`36/28/22/18/16/14/13/12`), ready for drop-in `Tajawal` and `IBM Plex Sans Arabic` assets later (`Approved Decision`).

### 2.2 Unifying Prototype Sections Into One Flutter App (`Approved Decision`)
Because the prototype separates `02 المصادقة` (complete web-card Auth), `03 العميل (أندرويد)` (streamlined Client phone mockups), and `04 مقدم الخدمة (أندرويد)` (streamlined Provider phone mockups):
- **Confirmed:** Flutter is a single unified mobile app for all users, so mobile Auth screens adopt the clean full-bleed mobile layout (`hideBars = true`, `SafeArea` + scrollable form, no top/bottom navigation chrome) while retaining **all functional elements** from `02 المصادقة`:
  - Role selection radio cards in Registration (`حساب عميل` vs `حساب مقدم خدمة`).
  - 6-digit LTR OTP boxes + 60-second resend timer + `إعادة إرسال الرمز` button.
  - All 7 approved Auth error banners with inline retry/action buttons.
  - Reset Password -> Password Change Success screen (`تم تغيير كلمة المرور بنجاح`).
- **Confirmed:** Login omits the web `"تذكرني على هذا الجهاز"` checkbox (per user's Phase 2 choice and Android prototype mockups).
- **Proposal (Adapting Prototype `403 غير مصرح`):** Because the prototype has no mobile Admin shell, `AdminUnsupportedScreen` adapts the prototype's `403 غير مصرح` layout with a clear Arabic notice directing Administrators to the Web Admin dashboard plus a `تسجيل الخروج` CTA.
- **Proposal (Module 1 Placeholder Role Shells):** `ClientShellScreen` and `ProviderShellScreen` implement the exact `AndroidShell` top bar and 5-tab `64px` bottom navigation from the prototype, while tab bodies remain clean Module 1 placeholders (showing the user's role, phone number, and a working `تسجيل الخروج` button in `حسابي`) so Modules 2–11 are NOT prematurely implemented.

---

## 3. Screen & Component Inventory

### 3.1 Shared Core Widgets (`lib/core/widgets/`)
| Widget | Purpose | Visual & Behavioral Spec |
|---|---|---|
| `HerafyLogo` | Brand mark (`حرفي`) | Row (RTL start-to-end): rounded terracotta square (`#B65D3A`, `36×36px`, `8px` radius) with centered bold white **`ح`**, `10px` gap, bold **`حرفي`** (`22px`, `#292521`). Supports compact/large size variant. Never mirrored. |
| `PrimaryButton` (updated) | Full-width primary/danger/outline CTA | Height `48px`, `8px` corner radius, zero elevation. Supports variants: `primary` (`#B65D3A` fill, `#FFFFFF` text), `secondary` (`#F5E9E3` fill, `#8F452C` text), `outline` (`#FFFFFF` fill, `1px #EAE5DF` border, `#292521` text), `danger` (`#B91C1C` fill, `#FFFFFF` text). Loading state disables tap and shows `20px` circular spinner + optional loading label (`جاري...`). |
| `AppTextField` | Standard Herafy input field | Column: Label (`13px` w500 `#292521` + `#B91C1C` `*` when required) -> `6px` gap -> `TextFormField` with `#FFFFFF` fill, `1px #EAE5DF` border (`8px` radius), `#B65D3A` `1.5px` focused border, `#B91C1C` error border, optional leading icon (`#77716B`), optional password eye toggle (`إظهار كلمة المرور` / `إخفاء كلمة المرور`), optional LTR text direction for phone/password, optional helper text (`12px` `#77716B`), and inline Arabic error text (`12px` `#B91C1C`). |
| `AppAlertBanner` | Semantic feedback & 7 Auth Error states | Full-width `12px`-radius container with `1px` subtle semantic border and soft tinted background (`error: #FDECEC/#B91C1C`, `warning: #FEF6E7/#B45309`, `success: #EEF7F2/#1F7A4C`, `info: #F3F4F6/#374151`). Leading icon (`Icons.error_outline` / `Icons.warning_amber_rounded` / `Icons.check_circle_outline` / `Icons.info_outline`), bold title (`14px`), supporting body (`13px`), and optional compact action button (`outline` or `primary` matching prototype). |

### 3.2 Feature-Local Auth Widgets (`lib/features/auth/widgets/`)
| Widget | Purpose | Visual & Behavioral Spec |
|---|---|---|
| `AuthHeader` | Consistent screen header | Displays either `HerafyLogo` (Login/Register) or a `48×48px` soft terracotta icon badge (`#F5E9E3` fill, `12px` radius, `#B65D3A` icon — e.g., `verified_user_outlined` on OTP, `vpn_key_outlined` on Forgot Password), followed by Heading 1/2 (`24–28px` Bold `#292521`) and supporting subtitle (`14px` `#77716B`). |
| `RoleSelector` | Mutually exclusive role picker | Label `نوع الحساب *` + 2 stacked full-width interactive cards (`12px` radius, `16px` padding, `12px` vertical gap). Selected: `#FBF5F1` fill + `1.5px #B65D3A` border + filled terracotta radio indicator. Unselected: `#FFFFFF` fill + `1px #EAE5DF` border + empty radio ring. Card 1: **`حساب عميل (صاحب شقة / منزل)`** / `لطلب خدمات التشطيب ومقارنة عروض الأسعار واستخدام حاسبة التكلفة`. Card 2: **`حساب مقدم خدمة (حرفي أو مقاول)`** / `لاستقبال الطلبات وتقديم عروض الأسعار وإدارة معرض الأعمال (يتم تحديد التخصص لاحقاً)`. |
| `OtpCodeInput` | 6-digit SMS code input | `Directionality(textDirection: TextDirection.ltr)` row of **6 equal square/rounded input boxes** (`48×52px` min, `8px` radius, `#FFFFFF` fill, `1px #EAE5DF` border, `#B65D3A` focused border, `#B91C1C` error border), centered bold `20px` tabular digits (`TextInputType.number`, digits-only filter). Supports auto-advance on digit entry, backspace move to previous box, and full 6-digit paste distribution. |

### 3.3 Screens Inventory (`lib/features/auth/views/` & `lib/features/shell/views/`)

#### Screen 1: `SplashScreen` (`/splash`)
- **Bars:** Hidden (`hideBars = true`). Background: `#FAF9F7`.
- **Layout:** Centered vertical column inside `SafeArea`:
  - `HerafyLogo` (large).
  - Tagline (`14px` `#77716B`): **`سوق خدمات البناء والتشطيبات في مصر`**
  - Subtle `#B65D3A` `CircularProgressIndicator` (`24px`, `strokeWidth: 2.5`) while `AuthController.restoreSession()` completes.
- **Navigation:** Auto-redirects via `AppRouter` once restoration finishes (`/login` if guest, or role shell if authenticated).

#### Screen 2: `LoginScreen` (`/login`)
- **Bars:** Hidden. Background: `#FAF9F7`. Scrollable `SafeArea` (`padding: 20px`).
- **Structure (top -> bottom):**
  1. `HerafyLogo` aligned to RTL start (right).
  2. Heading: **`تسجيل الدخول إلى حرفي`**
  3. Subtitle (`#77716B`): **`الدخول برقم الهاتف المصري المسجل فقط (لا يُستخدم البريد الإلكتروني للدخول)`**
  4. White form card (`#FFFFFF`, `1px #EAE5DF`, `12px` radius, `20px` padding):
     - Conditional `AppAlertBanner` (if validation summary / API auth error / session expired error is active).
     - `AppTextField` — Label: **`رقم الهاتف`** (required `*`), leading `Icons.phone_outlined`, placeholder `01012345678`, LTR numeric keyboard, max 11 digits.
     - `AppTextField` — Label: **`كلمة المرور`** (required `*`), obscured with eye toggle (`إظهار كلمة المرور` / `إخفاء كلمة المرور`), LTR input.
     - End-aligned (left in RTL) terracotta text button: **`نسيت كلمة المرور؟`** -> pushes `/forgot-password`.
     - Full-width `PrimaryButton`: **`تسجيل الدخول`** (loading label: `جاري تسجيل الدخول...`).
  5. Divider (`#F0ECE7`) + centered footer row: **`ليس لديك حساب بعد؟`** + terracotta link **`إنشاء حساب جديد`** -> goes/pushes `/register`.

#### Screen 3: `RegisterScreen` (`/register`)
- **Bars:** Clean back button (`Icons.arrow_forward` / RTL-aware `BackButton` returning to `/login`) on `#FAF9F7`, no bottom nav.
- **Structure (top -> bottom):**
  1. `HerafyLogo` (RTL start).
  2. Heading: **`إنشاء حساب جديد`**
  3. Subtitle: **`اختر نوع الحساب المناسب. يتم تأكيد الحساب عبر رسالة نصية SMS.`**
  4. White form card (`#FFFFFF`, `1px #EAE5DF`, `12px` radius, `20px` padding):
     - Conditional `AppAlertBanner` for API errors.
     - `RoleSelector` (Client vs Service Provider; mutually exclusive; defaults to unselected or explicitly requires user choice with inline validation error if none selected — see §10).
     - `AppTextField` — Label: **`رقم الهاتف المصري`** (required `*`), leading `Icons.smartphone_outlined`, placeholder `01012345678`, LTR numeric input, max 11 digits.
     - `AppTextField` — Label: **`كلمة المرور`** (required `*`), eye toggle, helper text: **`8 أحرف على الأقل تتضمن أرقاماً وحروفاً`**.
     - `AppTextField` — Label: **`تأكيد كلمة المرور`** (required `*`), eye toggle.
     - Full-width `PrimaryButton`: **`متابعة وتأكيد رقم الهاتف`** (loading: `جاري إنشاء الحساب...`).
  5. Footer row: **`لديك حساب بالفعل؟`** + terracotta link **`تسجيل الدخول`** -> returns to `/login`.

#### Screen 4: `OtpVerificationScreen` (`/otp-verification`)
- **Bars:** Back button (returns to Registration or Forgot Password), no bottom nav.
- **Structure:**
  1. Soft terracotta icon badge (`#F5E9E3` bg, `#B65D3A` `Icons.verified_user_outlined`).
  2. Heading: **`تأكيد رقم الهاتف (SMS)`**
  3. Subtitle: **`أرسلنا رمز تحقق مكون من 6 أرقام إلى الرقم`** + bold LTR phone number (e.g., `01019482731`) with `tabularFigures`.
  4. White card (`#FFFFFF`, `1px #EAE5DF`, `12px` radius, `20px` padding):
     - Conditional `AppAlertBanner` (e.g., wrong OTP: **`رمز التحقق غير صحيح`** / `تأكد من كتابة الأرقام الستة المرسلة في الرسالة النصية.` or expired OTP: **`انتهت صلاحية رمز التحقق (OTP)`** / `يرجى الضغط على إعادة إرسال رمز جديد.`).
     - `OtpCodeInput` (6 LTR digit boxes).
     - Resend Timer Row (`Row(mainAxisAlignment: spaceBetween)`):
       - Start (right): Active countdown **`يمكنك إعادة الإرسال خلال 00:XX`** (`#77716B`, LTR tabular `00:XX`) -> at `00:00` switches to **`انتهى وقت الرمز الحالي`**.
       - End (left): Text button **`إعادة إرسال الرمز`** (muted/disabled `#A19A93` while timer > 0; terracotta `#B65D3A` underlined & enabled at `00:00`).
     - Full-width `PrimaryButton`: **`تأكيد الرمز والمتابعة`** (loading: `جاري التحقق...`).
- **Context Awareness (`OtpPurpose`):**
  - `OtpPurpose.registration` -> on verify success, establishes session and routes to role shell (or `/login` if session is not returned by backend).
  - `OtpPurpose.passwordReset` -> on verify success, stores reset verification token in controller state and routes to `/reset-password`.

#### Screen 5: `ForgotPasswordScreen` (`/forgot-password`)
- **Bars:** Back button to `/login`, no bottom nav.
- **Structure:**
  1. Soft terracotta icon badge (`#F5E9E3` bg, `#B65D3A` `Icons.vpn_key_outlined`).
  2. Heading: **`استعادة كلمة المرور`**
  3. Subtitle: **`أدخل رقم الهاتف المسجل في حسابك لإرسال رمز تحقق SMS وإعادة تعيين كلمة المرور.`**
  4. White card (`#FFFFFF`, `1px #EAE5DF`, `12px` radius, `20px` padding):
     - Conditional `AppAlertBanner` for API/validation errors.
     - `AppTextField` — Label: **`رقم الهاتف المسجل`** (required `*`), leading `Icons.phone_outlined`, placeholder `01012345678`, LTR numeric input.
     - Full-width `PrimaryButton`: **`إرسال رمز التحقق`** (loading: `جاري الإرسال...`).
  5. Centered secondary text button (`#77716B`): **`العودة لتسجيل الدخول`** -> `/login`.

#### Screen 6: `ResetPasswordScreen` (`/reset-password`)
- **Bars:** Back button, no bottom nav.
- **Structure:**
  1. Soft terracotta icon badge (`#F5E9E3`, `Icons.lock_reset_outlined`).
  2. Heading: **`تعيين كلمة مرور جديدة`**
  3. Subtitle: **`اختر كلمة مرور قوية مكونة من 8 أحرف على الأقل مع أرقام وحروف.`**
  4. White card (`#FFFFFF`, `1px #EAE5DF`, `12px` radius, `20px` padding):
     - Conditional `AppAlertBanner` for API errors.
     - `AppTextField` — Label: **`كلمة المرور الجديدة`** (required `*`), eye toggle, helper `8 أحرف على الأقل تتضمن أرقاماً وحروفاً`.
     - `AppTextField` — Label: **`تأكيد كلمة المرور الجديدة`** (required `*`), eye toggle.
     - Full-width `PrimaryButton`: **`حفظ كلمة المرور الجديدة`** (loading: `جاري الحفظ...`).

#### Screen 7: `PasswordResetSuccessScreen` (`/reset-password-success`)
- **Bars:** Hidden (cannot back-navigate into consumed reset token).
- **Structure (centered white card on `#FAF9F7`):**
  1. Centered green icon badge (`56×56px`, `#EEF7F2` bg, `12px` radius, `#1F7A4C` `Icons.check_circle_outline`).
  2. Centered Heading: **`تم تغيير كلمة المرور بنجاح`**
  3. Centered Subtitle (`#77716B`): **`يمكنك الآن تسجيل الدخول باستخدام رقم هاتفك وكلمة المرور الجديدة.`**
  4. Full-width `PrimaryButton`: **`الانتقال إلى تسجيل الدخول`** -> clears reset context & navigates to `/login`.

#### Screen 8: `AdminUnsupportedScreen` (`/admin-unsupported`) (`Proposal` — adapted from prototype `403 غير مصرح`)
- **Bars:** Hidden. Background: `#FAF9F7`.
- **Structure (centered white card on `#FAF9F7`, `1px #EAE5DF`, `12px` radius):**
  1. `HerafyLogo` (centered).
  2. Error/Lock icon badge (`#FDECEC` bg, `#B91C1C` `Icons.admin_panel_settings_outlined`) + subtle `403` badge (`#F5F2EE`, `6px` radius).
  3. Centered Heading: **`لوحة الإدارة متاحة على الويب فقط`**
  4. Centered Body (`#77716B`): **`هذا الحساب يملك صلاحية مدير المنصة. لإدارة النظام والمستخدمين، يرجى تسجيل الدخول عبر لوحة الإدارة على المتصفح، أو تبديل الحساب للدخول كعميل أو مقدم خدمة.`**
  5. Full-width `PrimaryButton` (`danger` or `primary`): **`تسجيل الخروج وتبديل الحساب`** -> calls `AuthController.logout()` -> redirects to `/login`.

#### Screen 9: `ClientShellScreen` (`/client`) (`Proposal` — Module 1 minimal shell matching prototype `AndroidShell`)
- **Top App Bar (`#FFFFFF`, `1px solid #EAE5DF` bottom border):** Active tab title (`#292521`, `18px` SemiBold) + `HerafyLogo` compact mark on Home tab.
- **Bottom Navigation Bar (`#FFFFFF`, `1px solid #EAE5DF` top border, `64px` height, `>= 44×44px` touch targets, `#B65D3A` active icon/label with `#FBF5F1` pill indicator, `#77716B` inactive):**
  1. **`الرئيسية`** (`Icons.home_outlined` / `Icons.home`)
  2. **`الخدمات`** (`Icons.grid_view_outlined` / `Icons.grid_view`)
  3. **`طلباتي`** (`Icons.description_outlined` / `Icons.description`)
  4. **`حاسبة التكلفة`** (`Icons.calculate_outlined` / `Icons.calculate`)
  5. **`حسابي`** (`Icons.person_outline` / `Icons.person`)
- **Tab Bodies (Module 1 Scope Only):**
  - Tabs 1–4: Clean warm-neutral placeholder card showing tab name, role badge (`عميل`), and note that full feature content will be built in its scheduled module.
  - Tab 5 (`حسابي`): Clean identity card displaying authenticated user's LTR phone number, role badge (`حساب عميل`), and full-width `PrimaryButton` (`outline` / `danger` text style) **`تسجيل الخروج`** triggering `AuthController.logout()`.

#### Screen 10: `ProviderShellScreen` (`/provider`) (`Proposal` — Module 1 minimal shell matching prototype `AndroidShell`)
- **Top App Bar & Bottom Navigation (`64px`, identical styling to ClientShellScreen):**
  1. **`الرئيسية`** (`Icons.home_outlined` / `Icons.home`)
  2. **`الطلبات`** (`Icons.work_outline` / `Icons.work`)
  3. **`عروض الأسعار`** (`Icons.description_outlined` / `Icons.description`)
  4. **`أعمالي`** (`Icons.handyman_outlined` / `Icons.handyman`)
  5. **`حسابي`** (`Icons.person_outline` / `Icons.person`)
- **Tab Bodies (Module 1 Scope Only):**
  - Tabs 1–4: Clean placeholder cards labeled for `مقدم خدمة`.
  - Tab 5 (`حسابي`): Identity card showing LTR phone number, role badge (`حساب مقدم خدمة`), and **`تسجيل الخروج`** button.

---

## 4. Design System Mapping (Native Flutter)

| Design Token | Prototype Value | Flutter Mapping (`lib/core/theme/`) |
|---|---|---|
| `color.primary` | `#B65D3A` | `AppColors.primary` / `ColorScheme.primary` |
| `color.primary.hover` | `#8F452C` | `AppColors.primaryHover` |
| `color.primary.active` | `#7A3923` | `AppColors.primaryActive` |
| `color.primary.light` | `#F5E9E3` | `AppColors.primaryLight` / `ColorScheme.primaryContainer` |
| `color.primary.tint` | `#FBF5F1` | `AppColors.primaryTint` |
| `color.background` | `#FAF9F7` | `AppColors.background` / `ThemeData.scaffoldBackgroundColor` |
| `color.surface` | `#FFFFFF` | `AppColors.surface` / `ColorScheme.surface` |
| `color.surface.muted` | `#F5F2EE` | `AppColors.surfaceMuted` |
| `color.text.primary` | `#292521` | `AppColors.textPrimary` / `ColorScheme.onSurface` |
| `color.text.secondary` | `#77716B` | `AppColors.textSecondary` / `ColorScheme.onSurfaceVariant` |
| `color.text.muted` | `#A19A93` | `AppColors.textMuted` |
| `color.border` | `#EAE5DF` | `AppColors.border` / `ColorScheme.outline` |
| `color.divider` | `#F0ECE7` | `AppColors.divider` / `DividerThemeData.color` |
| `color.success` / `bg` | `#1F7A4C` / `#EEF7F2` | `AppColors.success` / `AppColors.successBg` |
| `color.warning` / `bg` | `#B45309` / `#FEF6E7` | `AppColors.warning` / `AppColors.warningBg` |
| `color.error` / `bg` | `#B91C1C` / `#FDECEC` | `AppColors.error` / `AppColors.errorBg` / `ColorScheme.error` |
| `color.info` / `bg` | `#374151` / `#F3F4F6` | `AppColors.info` / `AppColors.infoBg` |
| Button / Input radius | `8px` | `AppConstants.buttonRadius = 8.0` |
| Card / Alert radius | `12px` | `AppConstants.cardRadius = 12.0` |
| Badge / Tag radius | `6px` | `AppConstants.badgeRadius = 6.0` |
| Borders & Elevation | `1px #EAE5DF`, flat | `elevation: 0`, `BorderSide(color: AppColors.border, width: 1)` |
| Theme Mode | Light Only | `AppTheme.light` only in `MaterialApp.router` (`darkTheme` omitted) |
| Typography Scale | `36/28/22/18/16/14/13/12` | `AppTextStyles` + `ThemeData.textTheme` (system Arabic fallback; `FontFeature.tabularFigures()` for phone/OTP/timer) |

---

## 5. User Flow & Navigation Specification

### 5.1 Route Table (`lib/core/routing/app_routes.dart` & `lib/app/app_router.dart`)
| Route Path | Screen | Access Policy |
|---|---|---|
| `/splash` | `SplashScreen` | Shown strictly while `AuthStatus` is `initial` or `restoring` |
| `/login` | `LoginScreen` | Guest-only (authenticated users redirect to role home) |
| `/register` | `RegisterScreen` | Guest-only |
| `/otp-verification` | `OtpVerificationScreen` | Requires active `pendingVerification` in `AuthState` (otherwise redirects to `/login`) |
| `/forgot-password` | `ForgotPasswordScreen` | Guest-only |
| `/reset-password` | `ResetPasswordScreen` | Requires verified password-reset context in `AuthState` (otherwise redirects to `/forgot-password` or `/login`) |
| `/reset-password-success` | `PasswordResetSuccessScreen` | Requires completed reset flag in `AuthState` (otherwise redirects to `/login`) |
| `/client` | `ClientShellScreen` | Protected: `UserRole.client` only |
| `/provider` | `ProviderShellScreen` | Protected: `UserRole.serviceProvider` only |
| `/admin-unsupported` | `AdminUnsupportedScreen` | Protected: `UserRole.administrator` only |

### 5.2 Guard Redirect Matrix (`GoRouter.redirect` with `refreshListenable: authController`)
1. If `status == initial || status == restoring` -> redirect to `/splash`.
2. If `status != authenticated` (unauthenticated / awaitingOtp / error):
   - Attempting `/client`, `/provider`, `/admin-unsupported`, or `/splash` -> redirect to `/login` (unless `awaitingOtp` and heading to `/otp-verification`).
   - Attempting `/otp-verification` without `pendingVerification` -> redirect to `/login`.
   - Attempting `/reset-password` without verified reset context -> redirect to `/login`.
3. If `status == authenticated`:
   - `UserRole.client` -> any route other than `/client` redirects to `/client`.
   - `UserRole.serviceProvider` -> any route other than `/provider` redirects to `/provider`.
   - `UserRole.administrator` -> any route other than `/admin-unsupported` redirects to `/admin-unsupported`.
4. **Back Navigation:**
   - `/login` -> push `/register` or `/forgot-password` -> back returns to `/login` and clears transient auth error banners.
   - `/register` or `/forgot-password` -> push `/otp-verification` -> back cancels OTP step cleanly (keeps entered phone in previous form if popped).
   - `/reset-password-success` replaces stack so back does not re-enter `/reset-password`.
   - Authenticated role shells use root routes (`go`), so Android back cannot return to `/login`.

---

## 6. Interaction & Animation Specification

Strictly aligned with the prototype's restrained visual style (no unapproved complex animations):
- **Button Press & Disabled Feedback:** Standard flat Material ink/color transition (`#B65D3A` -> `#8F452C` / `#7A3923`), disabled opacity when `isLoading` or inactive.
- **Loading State:** Primary button swaps label for compact `20px` white `CircularProgressIndicator` (`strokeWidth: 2`) + loading text; ignores repeated taps.
- **Radio Card Selection (`RoleSelector`):** Instant/subtle border & tint switch (`#FFFFFF` / `#EAE5DF` <-> `#FBF5F1` / `#B65D3A`).
- **Password Visibility Toggle:** Instant obscure toggle with semantic label update (`إظهار كلمة المرور` <-> `إخفاء كلمة المرور`).
- **OTP Input (`OtpCodeInput`):** Entering 1 digit advances focus to next box; backspace on empty box moves focus backward; pasting 6 digits fills all boxes automatically.
- **OTP Resend Timer:** 1-second periodic `Timer` decrementing `60 -> 0` formatted as `00:XX`; disposed safely when leaving OTP flow or disposing `AuthController`.
- **Route Transitions:** Default platform transitions (respecting Android reduced-motion accessibility settings via `MediaQuery.disableAnimationsOf(context)`).

---

## 7. UI States & Approved Auth Error Catalog

### 7.1 Standard View States
- **Default / Idle:** Inputs interactive, primary CTA enabled, zero banners.
- **Validation Error:** Inline Arabic error text below affected field(s) + `#B91C1C` border; entered values preserved.
- **Loading / Submitting:** Primary CTA disabled with spinner; inputs read-only/disabled to prevent mid-request edits; duplicate submission blocked.
- **Success:** Immediate transition to next route (OTP / Reset Success / Role Shell).
- **Empty / Placeholder (Role Shells):** Minimal clean card stating Module 1 placeholder status.

### 7.2 All 7 Approved Auth Error States (`AuthErrorKind` -> `AppAlertBanner`)
| Error Kind | Tone | Exact Arabic Title | Exact Arabic Body | Action Button |
|---|---|---|---|---|
| `invalidCredentials` | `error` (`#FDECEC` / `#B91C1C`) | `بيانات الدخول غير صحيحة` | `رقم الهاتف أو كلمة المرور غير مطابقة. تأكد من إدخال رقم الهاتف المصري المسجل (11 رقماً).` | `إعادة المحاولة` (Outline — clears banner & focuses phone) |
| `phoneNotVerified` | `warning` (`#FEF6E7` / `#B45309`) | `رقم الهاتف غير موثق بعد` | `لم يتم إكمال تأكيد رمز التحقق SMS لهذا الرقم. يجب تأكيد الهاتف قبل الدخول.` | `إرسال رمز التحقق` (Primary — triggers resend & opens `/otp-verification`) |
| `otpInvalid` | `error` (`#FDECEC` / `#B91C1C`) | `رمز التحقق غير صحيح` | `تأكد من كتابة الأرقام الستة المرسلة في الرسالة النصية.` | None (preserves focus to re-enter) |
| `otpExpired` | `error` (`#FDECEC` / `#B91C1C`) | `انتهت صلاحية رمز التحقق (OTP)` | `الرمز المدخل انتهت صلاحيته. اطلب رمزاً جديداً للمتابعة.` | `إعادة إرسال الرمز` (Primary — calls resendOtp) |
| `rateLimited` | `error` (`#FDECEC` / `#B91C1C`) | `تجاوزت الحد المسموح للمحاولات` | `تم إيقاف المحاولات مؤقتاً لحماية حسابك. يمكنك المحاولة لاحقاً أو استعادة كلمة المرور.` | None |
| `accountBanned` | `error` (`#FDECEC` / `#B91C1C`) | `تم حظر الحساب من الإدارة` | `هذا الحساب موقوف حالياً لمخالفة شروط الاستخدام. تواصل مع الدعم الفني للاستفسار.` | None |
| `networkError` | `warning` (`#FEF6E7` / `#B45309`) | `انقطاع الاتصال بالشبكة` | `تعذر الوصول إلى خادم التحقق. تأكد من اتصالك بالإنترنت ثم أعد المحاولة.` | `إعادة المحاولة` (Outline with `Icons.wifi_off_outlined` — retries last action) |
| `sessionExpired` | `warning` (`#FEF6E7` / `#B45309`) | `انتهت جلسة العمل` | `لأسباب أمنية تم تسجيل خروجك بعد انتهاء الجلسة. يرجى تسجيل الدخول مرة أخرى.` | `تسجيل الدخول` (dismisses notice on `/login`) |

*(Note: Backend error messages remain authoritative when provided for unexpected/validation responses; no internal exception text or stack traces are ever shown.)*

---

## 8. Responsive & Platform Behavior (Flutter / Android)

- **Target Viewports:** Verified for `375×667` (compact) and `412×915` (standard Android), plus narrow/landscape heights with soft keyboard open (`resizeToAvoidBottomInset: true`).
- **Safe Areas & Scroll:** Every auth screen wraps content in `SafeArea` + `SingleChildScrollView(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag)` with centered `ConstrainedBox(maxWidth: 480)` so wider phones/tablets keep readable form proportions without stretching awkwardly.
- **RTL & BiDi:** Root `MaterialApp.router` sets `locale: const Locale('ar')`, `supportedLocales: const [Locale('ar')]`, and `localizationsDelegates` (`GlobalMaterialLocalizations`, `GlobalWidgetsLocalizations`, `GlobalCupertinoLocalizations`). Phone inputs, passwords, OTP boxes, and `00:XX` timer wrap specifically in `Directionality(textDirection: TextDirection.ltr)` without flipping labels or surrounding layout.
- **Keyboard Flow:** `TextInputAction.next` between fields, `TextInputAction.done` submitting the active form.

---

## 9. Accessibility Considerations

- **Touch Targets:** Primary/secondary buttons `48px` height (`>= 44px`), icon buttons `48×48px`, bottom nav bar `64px` height, OTP boxes `>= 44×48px`, role cards full-width `>= 72px` height.
- **Semantics & Labels:** Every input has a visible label; icon-only controls expose Arabic tooltips/semantics (`إظهار كلمة المرور`, `إخفاء كلمة المرور`, `رجوع`); `RoleSelector` cards expose `Semantics(inMutuallyExclusiveGroup: true, selected: ...)`; OTP boxes expose box index semantics (`الخانة 1 من 6` ... `الخانة 6 من 6`).
- **Not Color Alone:** Every error/warning/success banner pairs a distinct semantic icon with clear Arabic text; active bottom-nav items combine active icon style + bold label + `#B65D3A` highlight.
- **Text Scaling:** Avoid fixed heights on text-heavy containers (cards, alerts, role cards) so Android large font scales never clip Arabic glyphs.

---

## 10. Confirmed Decisions vs Proposals & Open Questions

### Confirmed Requirements (`Confirmed` / `Approved Decision`)
- Exact Design System tokens, flat light-only `#FAF9F7`/`#FFFFFF`/`#EAE5DF`/`#B65D3A` visual style, `8px`/`12px`/`6px` radii, and system Arabic font fallback.
- Egyptian 11-digit phone (`010/011/012/015`) authentication only; Registration = Role (`Client` / `Service Provider`) + Phone + Password (`>= 8` chars w/ letters & numbers) + Confirm Password.
- 6-digit LTR OTP + 60s countdown + resend; Forgot Password -> OTP -> Reset Password -> Password Reset Success; all 7 approved Auth error states.
- Client & Provider 5-tab Android bottom navigation matching the prototype's exact tab names and icons.

### Proposals Requiring Confirmation in Design Review (`Proposal`)
1. **`AdminUnsupportedScreen`:** Uses the prototype's `403 غير مصرح` visual structure adapted specifically for mobile Admin sign-in (`لوحة الإدارة متاحة على الويب فقط` + `تسجيل الخروج وتبديل الحساب`).
2. **Default Role Selection in `RegisterScreen`:** Keep `حساب عميل` pre-selected by default (matching `02 المصادقة` where Client is selected initially) so the user sees the active `#FBF5F1`/`#B65D3A` state immediately and can tap `حساب مقدم خدمة` in one tap — OR leave both unselected until tapped. *(Proposed: pre-select `حساب عميل` to match the prototype exactly.)*
3. **Minimal Module 1 Tab Content in `ClientShellScreen` / `ProviderShellScreen`:** Placeholder cards on tabs 1–4 + user phone/role & `تسجيل الخروج` button on `حسابي` (strictly keeping Modules 2–11 out of scope).

---

## Approval State

- **Phase 3 — Design Status:** `Approved`
- **Approved By:** User (explicitly approved including the 3 proposals in Section 10)
- **Next Phase:** Phase 4 — Coding (`coding.md`)


---

## 11. Approved Change Control Addendum — Creative UI, Curtain Motion ("الستارة"), & Warm Dark Mode

**Approval Reference:** User approved interactive playground (`herafy_curtain_ui_playground.html`) and explicitly requested adding Warm Dark Mode support alongside the Creative Arch UI and Curtain-Drop transition library.

### 11.1 Approved Animation Library
- **`flutter_animate: ^4.5.2`** added to `pubspec.yaml` for staggered vertical cascade entrances (`.fadeIn().slideY()`), OTP box micro-feedback, logo pulse, and alert drop-in banners.
- All animations honor `MediaQuery.disableAnimationsOf(context)` for reduced-motion accessibility.

### 11.2 Curtain-Drop ("الستارة") Transition Architecture
1. **Route Curtain (`CurtainTransitionPage` in `lib/core/widgets/curtain_transition.dart`):**
   - Custom `GoRouter` `CustomTransitionPage` with an architectural curved-hem terracotta curtain (`ArchCurtainClipper`) sweeping smoothly down from the top on navigation, pausing briefly with the **ح** emblem & Arabic context label, and unveiling the destination screen with staggered `flutter_animate` content reveal.
2. **State-Change Curtain (`StateCurtainOverlay` in `lib/core/widgets/curtain_transition.dart`):**
   - Reactive overlay wrapping the app shell that drops a semantic curtain whenever major authentication or theme states change (e.g., Guest -> Authenticated Role, Session Expired 401 -> Login, Password Reset Success -> Emerald `#1F7A4C` curtain, Light <-> Dark Theme switch).

### 11.3 Creative Arch UI Upgrade (Preserving Herafy Visual Identity)
- **`AuthArchHeader`:** Curved-bottom terracotta architectural banner (`#B65D3A` in Light, `#2A1B14` with `#B65D3A` woven arch accent in Dark) with subtle geometric dot/blueprint texture (`CustomPainter`), compact `HerafyLogo`, step indicator pill, bold Arabic heading/subtitle, and quick Light/Dark theme toggle button.
- **Overlapping Card Layout:** Form card overlaps the curved arch header cleanly (`Transform.translate` / negative margin stack) with crisp `1px` semantic borders (`#EAE5DF` light / `#3A322C` dark) and zero harsh drop shadows.

### 11.4 Approved Warm Dark Mode Semantic Palette (`HerafyColors` `ThemeExtension`)
| Semantic Token | Light Value | Warm Dark Value | Intended Use |
|---|---:|---:|---|
| `primary` | `#B65D3A` | `#B65D3A` | Primary filled CTA buttons (`#FFFFFF` text, >= 4.5:1) |
| `primaryAccent` | `#B65D3A` | `#E08A68` | Active icons, text links, focused borders on dark surfaces (>= 6:1) |
| `primaryHover` | `#8F452C` | `#9E4E30` | Hover / pressed CTA state |
| `primaryLight` | `#F5E9E3` | `#35231B` | Icon badge backgrounds & secondary surfaces |
| `primaryTint` | `#FBF5F1` | `#291E19` | Selected role cards & warm identity cards |
| `background` | `#FAF9F7` | `#171412` | Main scaffold background |
| `surface` | `#FFFFFF` | `#211D1A` | Cards, inputs, app bar, bottom navigation |
| `surfaceMuted` | `#F5F2EE` | `#2C2622` | Disabled inputs, subtle badges |
| `textPrimary` | `#292521` | `#F5F1EC` | Primary headings & body text |
| `textSecondary` | `#77716B` | `#B7AEA6` | Subtitles, inactive tabs, helper copy |
| `textMuted` | `#A19A93` | `#8A8179` | Placeholders & disabled labels |
| `border` | `#EAE5DF` | `#3A322C` | 1px card/input/bar outlines |
| `divider` | `#F0ECE7` | `#2E2823` | Horizontal dividers |
| `success` / `successBg` | `#1F7A4C` / `#EEF7F2` | `#4ADE80` / `#14291E` | Success confirmation & verified badges |
| `warning` / `warningBg` | `#B45309` / `#FEF6E7` | `#FBBF24` / `#2E210E` | Warning banners (unverified phone, network, 401) |
| `error` / `errorBg` | `#B91C1C` / `#FDECEC` | `#F87171` / `#331717` | Validation & auth error states |
| `info` / `infoBg` | `#374151` / `#F3F4F6` | `#CBD5E1` / `#252930` | Neutral informational alerts |

- **Persistence & Toggle:** `ThemeController` (`ChangeNotifier` backed by `StorageService` key `herafy_theme_mode_v1`) supports Light & Dark modes with an accessible toggle button (`الوضع الداكن` / `الوضع الفاتح`) in Auth headers and Role Shell AppBars.
