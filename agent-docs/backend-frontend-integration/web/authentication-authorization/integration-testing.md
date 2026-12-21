# Backend–Frontend Integration (Web): Module 01 — Phase 6: Functional Integration Testing

**Platform:** Web (`http://localhost:3000`) ↔ Backend (`http://localhost:5094`) ↔ SQL Server (`HerafyDb`)  
**Date:** 2026-12-14  

---

## 1. Functional Integration Test Matrix

| Journey | Role / Context | Frontend Action | Backend Endpoint(s) | Expected & Actual Outcome | Status |
|---|---|---|---|---|---|
| **J1: Registration → Email OTP** | Guest → `ServiceProvider` (`Craftsman`) | Fill `fullName`, `email`, `phoneNumber`, `password`, `confirmPassword` on `/register` → auto-submit 6-digit OTP on `/verify-otp` | `POST /api/auth/register` → `POST /api/auth/confirm-email` | User persisted in `AspNetUsers`/`AspNetUserRoles`, `EmailConfirmed=true`, redirected to `/login?confirmed=1` (`auth.spec.ts`) | `Passed` |
| **J2: Resend Confirmation** | Unconfirmed user | Click `إعادة إرسال الرمز` on `/verify-otp` | `POST /api/auth/resend-confirmation` | Endpoint verified (`429` + `Retry-After: 60` within cooldown); UI handler maps `retryAfterSeconds` (`auth-unit.test.ts`, `endpoint-testing.md`) | `Passed` |
| **J3: Confirmed Login & `/me`** | `Craftsman` (`ServiceProvider`) | Enter `email` + `password` on `/login` | `POST /api/auth/login` + `GET /api/auth/me` | Real JWT issued & persisted, `/provider/dashboard` rendered with user's `fullName` (`أحمد الحرفي`), 0 console errors (`auth.spec.ts`) | `Passed` |
| **J4: Unconfirmed Login Recovery** | Unconfirmed user | Submit `/login` → click `إرسال رمز التحقق` | `POST /api/auth/login` (`401`) → `POST /api/auth/resend-confirmation` | `401` `"Email is not confirmed..."` mapped to `PHONE_NOT_VERIFIED` warning alert with recovery CTA (`auth-unit.test.ts`) | `Passed` |
| **J5: Separate Admin Login** | `Administrator` / Non-Admin | Submit `/admin/login` | `POST /api/auth/login` | Non-admin rejected (`auth-components.test.tsx`); Admin portal isolated from `/register` (`auth.spec.ts`) | `Passed` |
| **J6: Forgot & Reset Password** | Confirmed `Craftsman` | Enter `email` on `/forgot-password` → enter 6-digit reset OTP → enter new password → login | `POST /api/auth/forgot-password` → `POST /api/auth/reset-password` → `POST /api/auth/login` | Password updated in SQL Server; login succeeded with new password and landed on `/provider/dashboard` (`auth.spec.ts`) | `Passed` |
| **J7: Protected Routes, `/unauthorized`, Logout** | Unauthenticated & `ServiceProvider` | Visit `/client/dashboard`, `/admin/dashboard` unauthenticated; visit `/client/dashboard` as `ServiceProvider`; click `تسجيل الخروج` | `src/proxy.ts`, `AuthGuard` | Unauthenticated redirected to `/login` / `/admin/login`; cross-role redirected to `/unauthorized`; logout cleared session & returned to `/login` (`auth.spec.ts`) | `Passed` |
