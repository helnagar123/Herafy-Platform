# Module 01 — Authentication & Authorization: Mobile Integration Environment Setup

**Platform:** Mobile (Flutter — `frontend/mob`)  
**Module:** 1. Authentication & Authorization (`Module Order: 1 of 11`)  
**Phase:** Phase 3 — Environment Setup  
**Date:** 2026-12-21  
**Constraint:** Zero edits to `backend/**`; all secrets redacted.

---

## 1. Host, SDK, and Tool Versions (`Confirmed`)

| Component | Verified Version / Path |
|---|---|
| Operating System | Windows |
| .NET SDK | `11.0.101` |
| ASP.NET Core Runtime | `Microsoft.AspNetCore.App 10.0.16` |
| Flutter SDK | `Flutter 3.50.1` (`channel stable`, `E:\dev\flutter_sdk\flutter\bin`) |
| Dart SDK | `Dart 3.14.0` (`DevTools 2.61.0`) |
| Database Engine | SQL Server local default instance (`Server=.`, database `HerafyDb`) |

---

## 2. Configuration & User-Secrets Verification (No Secrets Exposed)

- **UserSecretsId (`Herafy.API.csproj`):** `e15d6b2b-cb7b-459d-b2ec-c31b5c2fd57d` (stored outside repository in user profile; zero Backend files modified).
- **Configured Secret Keys Verified (`dotnet user-secrets list`, values redacted):**
  - `EmailSettings:Username` — `Present`
  - `EmailSettings:Password` — `Present`
- **SMTP Sender Activation Verified:** Starting `Herafy.API` in `Development` logged:
  - `info: Herafy.API[0] Email sender active: SmtpEmailSender (Environment: Development)`
- **Automated OTP Test Isolation (Approved Decision A3):** During automated synthetic `@herafy-int.test` endpoint & live Flutter integration runs, the test harness passes a process-local environment override (`EmailSettings__Password=""`) so `ConsoleEmailSender` logs OTPs locally without touching `user-secrets`, without modifying Backend code, and without sending real emails to synthetic addresses.

---

## 3. Database Readiness (`Confirmed`)

- **Target Database:** Local `HerafyDb` (`Server=.;Database=HerafyDb;Trusted_Connection=True;TrustServerCertificate=True`).
- **Connection Status:** `OK`.
- **Applied EF Core Migrations (`__EFMigrationsHistory`):**
  1. `20261207152718_InitialCreate`
  2. `20261208143604_AddOtp`
  3. `20261209213215_OtpDestinationForEmail`
- **Seeded Roles (`AspNetRoles` via `IdentitySeeder`):** `Admin`, `Craftsman`, `Customer`.
- **Data Safety Policy:** Existing database records are preserved untouched; all test users created during Phases 5–6 use isolated `@herafy-int.test` addresses and are cleaned up after test execution.

---

## 4. Build, Startup Commands, and Health Verification (`Confirmed`)

- **Backend Build:**
  - Command: `dotnet build backend\Herafy.API\Herafy.API.csproj --verbosity minimal`
  - Result: `Build succeeded` (`0 Error(s)`, `4 Warning(s)` — pre-existing NuGet advisory `NU1903` on `Microsoft.Bcl.Cryptography 10.0.2`; untouched per zero-Backend-edits constraint).
- **Backend Local Endpoint URL:**
  - `http://localhost:5094` (`http` launch profile; Android emulator alias: `http://10.0.2.2:5094`).
- **OpenAPI Health Check:**
  - `GET http://localhost:5094/openapi/v1.json` → **`200 OK`** (`22,090` bytes).
  - Verified exported paths match all 7 in-scope endpoints:
    `/api/auth/login`, `/api/auth/me`, `/api/auth/forgot-password`, `/api/auth/reset-password`, `/api/auth/register`, `/api/auth/confirm-email`, `/api/auth/resend-confirmation`.

---

## 5. Mobile Connectivity Configuration

- `ApiEndpoints.baseUrl` defaults to `http://localhost:5094` (`--dart-define=API_BASE_URL=...`), enabling both direct live Dart/Flutter integration tests on Windows (`http://localhost:5094`) and Android Emulator runs (`--dart-define=API_BASE_URL=http://10.0.2.2:5094`).
- `frontend/mob/android/app/src/debug/AndroidManifest.xml` currently declares `INTERNET` only; `android:usesCleartextTraffic="true"` will be added strictly in the debug manifest (leaving release security intact) during Mobile integration updates so Android 9+ emulators can reach local HTTP `10.0.2.2:5094`.

---

## 6. Startup Observations & Resolution

- **Observation:** Stopping `dotnet run` via `Stop-Process` left its child `Herafy.API.exe` listening on port `5094`.
- **Resolution:** Cleanly terminate `Herafy.API` child process and launch the built `Herafy.API.dll` directly with `dotnet Herafy.API.dll --urls http://localhost:5094` inside test scripts so `Stop-Process` cleanly tears down the single server process every time.
