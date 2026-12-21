# Backend–Frontend Integration (Web): Module 01 — Phase 5: Backend Endpoint Testing

**Backend:** `Herafy.API` (`http://localhost:5094`) + SQL Server (`HerafyDb`)  
**Date:** 2026-12-14  

---

## 1. Endpoint Coverage Matrix

| Endpoint | Scenario | Expected | Actual | Status |
|---|---|---|---|---|
| `POST /api/auth/register` | Valid `Customer` registration | `200` + user persisted (`EmailConfirmed=false`) + OTP issued | `200` (`AspNetUsers`, `AspNetUserRoles`, `Otps` inserted) | `Passed` |
| `POST /api/auth/register` | Valid `Craftsman` registration | `200` + `Craftsman` role assigned | `200` + login returned `roles: ["Craftsman"]` | `Passed` |
| `POST /api/auth/register` | Invalid Egyptian phone (`"12345"`) | `400` `ProblemDetails` | `400` | `Passed` |
| `POST /api/auth/register` | Invalid role (`"Admin"`) | `400` `ValidationProblemDetails` | `400` | `Passed` |
| `POST /api/auth/register` | Duplicate confirmed email | `409` Conflict | `409` | `Passed` |
| `POST /api/auth/confirm-email` | Invalid OTP (`"000000"`) | `400` + `FailedAttempts` incremented | `400` (`Otps.FailedAttempts` updated) | `Passed` |
| `POST /api/auth/confirm-email` | Valid 6-digit OTP | `200` + `EmailConfirmed=true`, `UsedAt` set | `200` | `Passed` |
| `POST /api/auth/resend-confirmation` | Request within 60s cooldown | `429` + `Retry-After: 60` | `429`, `Retry-After: 60` | `Passed` |
| `POST /api/auth/login` | Unconfirmed email | `401` `ProblemDetails` | `401` | `Passed` |
| `POST /api/auth/login` | Wrong password | `401` `ProblemDetails` | `401` | `Passed` |
| `POST /api/auth/login` | Valid confirmed `Customer` & `Craftsman` | `200` + JWT token + roles | `200`, JWT + `Customer` / `Craftsman` | `Passed` |
| `GET /api/auth/me` | Unauthenticated request | `401` | `401` | `Passed` |
| `GET /api/auth/me` | Valid `Authorization: Bearer` JWT | `200` + `{ userId, fullName, email, roles }` | `200`, matching email & roles | `Passed` |
| `POST /api/auth/forgot-password` | Confirmed account email | `200` + `PasswordReset` OTP issued | `200`, OTP logged via `ConsoleEmailSender` | `Passed` |
| `POST /api/auth/reset-password` | Invalid OTP (`"000000"`) | `400` | `400` | `Passed` |
| `POST /api/auth/reset-password` | Valid OTP + matching new password | `200` + login works with new password | `200` + subsequent `login` returned `200` | `Passed` |

*(No secrets, JWTs, or passwords are recorded in this document.)*
