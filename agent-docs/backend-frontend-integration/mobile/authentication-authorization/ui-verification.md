# Module 01 — Authentication & Authorization: Mobile UI/UX Integration Verification

**Platform:** Mobile (Flutter — `frontend/mob`)  
**Module:** 1. Authentication & Authorization (`Module Order: 1 of 11`)  
**Phase:** Phase 7 — UI/UX Integration Verification  
**Date:** 2026-12-21

---

## 1. Approved UI References Reviewed

- `frontend/mob/agent-docs/Module 00 - Design/HERAFY_DESIGN_SYSTEM.md` (Warm Terracotta `#B65D3A`, Warm Background `#FAF9F7`, flat `1px` borders, `8px`/`12px`/`6px` radii, `64px` 5-tab Android bottom navigation, Arabic RTL + BiDi LTR inputs).
- `frontend/mob/agent-docs/Module 01 - Authentication & Authorization/design.md` + approved Change Control upgrades (Creative Arch Header, Silk Arch Curtain via `flutter_animate`, Warm Dark Mode `HerafyColors.dark`, zero-jitter waving-box `Pinput`).
- **Approved Decision A2 (2026-12-21):** Unified `ResetPasswordScreen` combining 6-digit waving-box `Pinput` + 60s resend cooldown + New Password + Confirm Password aligned with atomic `POST /api/auth/reset-password`.

---

## 2. Screens & Real-Data States Verified

| Screen | Real-Data & Error States Verified | Visual, Theme & Interaction Result |
|---|---|---|
| `SplashScreen` | `AuthStatus.initial` / `restoring` during live `GET /api/auth/me` session verification | Renders cleanly in Light & Warm Dark Mode at `375×667` with zero overflow. |
| `LoginScreen` | Empty/invalid email validation, password visibility toggle (`إظهار`/`إخفاء`), loading/disabled duplicate-submit guard, `401` invalid credentials banner (preserving email), `401` unconfirmed email warning banner + `إرسال رمز التحقق` CTA, post-confirmation green success banner (`login_info_banner`) + prefilled email, `401` session-expired banner | Zero overflow across `375×667`, `412×915`, `375×420` (keyboard inset) in Light & Warm Dark Mode; primary CTA height `>= 48px`; email/password LTR isolated inside Arabic RTL. |
| `RegisterScreen` | Mutually exclusive `RoleSelector` (`حساب عميل` → `Customer`, `حساب مقدم خدمة` → `Craftsman`), Full Name (RTL), Email (LTR), Egyptian Phone (LTR + `٠-٩` normalization), Password (aligned helper copy: uppercase + lowercase + digit + 8 chars), Confirm Password mismatch, `409 Conflict` banner, `429` cooldown banner, server field errors | Zero overflow across all 3 viewports in Light & Warm Dark Mode; all fields scroll smoothly with `keyboardDismissBehavior.onDrag`. |
| `OtpVerificationScreen` | Target email LTR pill (tested with long email `ahmed.customer.long.address@herafy.eg`), 6-box waving `Pinput` (`PinAnimationType.fade`, constant `58px` slot, `focusedPinTheme` `6px` lift, `submittedPinTheme` `3px` settle, `TextDirection.ltr`, Arabic digit normalization), 60s countdown synced to `Retry-After`, expired/invalid/lockout banners | Zero overflow across all 3 viewports in Light & Warm Dark Mode; smooth waving-box transition preserved; zero `Router` rebuild exceptions on completion (`INT-BUG-01` fixed). |
| `ForgotPasswordScreen` | Registered email LTR validation, loading state, clean transition to unified `ResetPasswordScreen` | Zero overflow across all 3 viewports in Light & Warm Dark Mode. |
| `ResetPasswordScreen` (Unified) | Target email LTR pill in `AuthHeader`, 6-digit waving-box `Pinput`, 60s countdown + `إعادة إرسال الرمز` button, New Password + Confirm Password aligned with Identity policy, wrong-code error preserves entered inputs for immediate correction | Zero overflow across all 3 viewports in Light & Warm Dark Mode; atomic reset verified end-to-end. |
| `PasswordResetSuccessScreen` | Updated email-based copy + clean transition back to `/login` | Zero overflow across all 3 viewports in Light & Warm Dark Mode. |
| `ClientShellScreen` & `ProviderShellScreen` | Real Backend `fullName` + `email` displayed in `حسابي` tab (tested live with `سارة محمود` and long emails via `TextOverflow.ellipsis`), 5-tab `64px` bottom nav (`>= 44px` width), Light↔Warm Dark Silk Arch Curtain toggle, Logout | Zero overflow across all 3 viewports in Light & Warm Dark Mode; `Client` vs `Provider` tabs strictly role-isolated. |
| `AdminUnsupportedScreen` | `403 · صلاحية إدارة للويب فقط` notice + Logout | Zero overflow in Light & Warm Dark Mode. |

---

## 3. UI Files Modified During Integration (Mobile Only)

- `lib/features/auth/widgets/auth_failure_banner.dart` — Updated unconfirmed-email CTA callback (`onVerifyEmail`) and added `conflict` error handling.
- `lib/features/auth/views/login_screen.dart` — Switched to Email + Password, added `login_info_banner` success notice, listener-driven email prefill, and `emailNotVerified` recovery flow.
- `lib/features/auth/views/register_screen.dart` — Added Full Name (RTL) + Email (LTR) alongside RoleSelector, Egyptian Phone, and Identity-aligned password helper/validation.
- `lib/features/auth/views/otp_verification_screen.dart` — Updated to Email verification copy + overflow-safe LTR email pill + deferred `PopScope` cleanup.
- `lib/features/auth/views/forgot_password_screen.dart` — Switched to Registered Email input routing directly to unified `ResetPasswordScreen`.
- `lib/features/auth/views/reset_password_screen.dart` — Implemented Approved Decision A2 unified screen (waving-box `Pinput` + resend timer + New Password + Confirm Password).
- `lib/features/auth/views/password_reset_success_screen.dart` — Updated copy from phone to email.
- `lib/features/shell/{widgets/role_shell_scaffold,views/client_shell_screen,views/provider_shell_screen}.dart` — Updated Account tab to display real Backend `fullName` + `userEmail` with ellipsis safety (preserving zero imports from `features/auth/`).
- `lib/app/app_router.dart` — Updated Silk Arch Curtain subtitles & passed `userEmail` to role shells.

---

## 4. Unverified Manual Device Areas

- Physical Android device / emulator visual check with live soft keyboard IME, TalkBack Arabic screen-reader traversal, and 200% OS font scaling (`Not Run` — automated viewport/accessibility widget tests executed at `375×667`, `412×915`, and `375×420` instead).
