# Module 01 — Authentication & Authorization: Mobile Integration Regression Testing

**Platform:** Mobile (Flutter — `frontend/mob`)  
**Module:** 1. Authentication & Authorization (`Module Order: 1 of 11`)  
**Phase:** Phase 9 — Regression Testing and Final Verification  
**Date:** 2026-12-21  
**Backend Policy:** Strictly read-only (`0` Backend files modified).

---

## 1. Regression Scope & Rationale

Prioritized all layers impacted by aligning Flutter Mobile with the real `Herafy.API` Auth contract (`INT-DEF-01` through `INT-DEF-05`):
- Core networking (`DioApiClient`, `ApiException`, `ApiEndpoints`) and `Validators`.
- Auth models (`UserRole`, `AuthUser`, `AuthSession`, `AuthFailure`, `AuthRequests`, `AuthState`), `RemoteAuthRepository`, and `AuthController`.
- All 10 Mobile screens (`Splash`, `Login`, `Register`, `OtpVerification`, `ForgotPassword`, unified `ResetPassword`, `PasswordResetSuccess`, `AdminUnsupported`, `ClientShell`, `ProviderShell`), `AppRouter`, and `main.dart`.
- Shared Theme (`HerafyColors` Light & Warm Dark), Silk Arch Curtain transitions, waving-box `Pinput`, responsive layouts (`375×667`, `412×915`, `375×420`), and untouched starter feature (`lib/features/home/**`).
- Protected-path integrity (`backend/**`, `frontend/web/**`, `lib/features/home/**`) and strict `AGENTS.md` layer isolation (`lib/core/` vs `lib/features/`, `lib/features/shell/` vs `lib/features/auth/`).

*(Note: Targeted Module 1 + starter `home` regressions were executed; full-project regression is not claimed because Modules 2–11 do not exist yet.)*

---

## 2. Commands Executed & Verified Results

| Command / Check | Scope | Outcome | Evidence |
|---|---|---|---|
| `dotnet build backend\Herafy.API\Herafy.API.csproj --verbosity minimal` | Backend compilation (read-only) | `Passed` | `Build succeeded`, `0 Error(s)` (4 pre-existing `NU1903` warnings untouched) |
| `run_endpoint_tests.ps1` against `http://localhost:5094` | All 7 Backend Auth endpoints + SQL Server persistence + cleanup | `Passed` | **`42 / 42 Passed`** (`0 Failed`) |
| `Herafy.API` startup with `dotnet user-secrets` | `EmailSettings:Username` + `EmailSettings:Password` (redacted) | `Passed` | Logged `Email sender active: SmtpEmailSender (Environment: Development)` + live SMTP `200 OK` on `/api/auth/register` |
| `run_live_flutter_integration.ps1` (`RUN_LIVE_INTEGRATION=true`) | Live Flutter `DioApiClient` + `RemoteAuthRepository` + `AuthController` + `MyApp` against live `Herafy.API` | `Passed` | **`00:06 +3: All tests passed!`** (`exit code 0`), isolated `@herafy-int.test` DB cleanup verified |
| `dart format` (touched Module 1 & integration test files) | Code style formatting | `Passed` | `Formatted 6 files (0 changed)` (`exit code 0`) |
| `dart analyze Herafy-Platform\frontend\mob` | Static analyzer & Dart 3.14 lints | `Passed` | **`Analyzing mob... No issues found!`** (`exit code 0`) |
| `flutter test --reporter expanded` (offline deterministic suite) | Unit, Widget, `GoRouter`, Light/Warm Dark, Curtain, `Pinput`, Responsive, `HomeState`/`HomeController` | `Passed` | **`00:12 +56 ~3: All tests passed!`** (`exit code 0`; 3 opt-in live tests skipped offline) |
| `git status -sb` & `git diff --stat -- backend frontend/web frontend/mob/lib/features/home` | Protected-path & isolation check | `Passed` | `0` Backend files changed, `0` Web files changed, `0` `features/home` files changed, `0` cross-layer import violations |

---

## 3. Final Acceptance Criteria Matrix (`planning.md` §7)

| Criterion | Test Method | Expected Result | Actual Result | Status |
|---|---|---|---|---|
| `INT-AC-01` | `dotnet user-secrets` + `Herafy.API` startup + `/openapi/v1.json` | Secrets configured outside repo; `SmtpEmailSender` active; `HerafyDb` connected; OpenAPI `200` | Verified `EmailSettings:Username`/`Password` keys present, `SmtpEmailSender` logged, `HerafyDb` + 3 migrations + 3 roles OK, OpenAPI `200` (7 paths) | `Passed` |
| `INT-AC-02` | Direct HTTP harness (`run_endpoint_tests.ps1`) | All 7 Backend endpoints pass validation, auth, error, cooldown, persistence | **42 / 42 Passed** across all 7 endpoints | `Passed` |
| `INT-AC-03` | `git diff --stat -- backend` | Zero Backend files modified | Empty diff (`0` files touched under `backend/**`) | `Passed` |
| `INT-AC-04` | `auth_models_test.dart`, `dio_api_client_test.dart`, `validators_test.dart` | Exact DTO alignment, `"Customer"`/`"Craftsman"`/`"Admin"`, flat `AuthResponse`, `409`, `401` unconfirmed, `429 Retry-After` | All unit & contract assertions green | `Passed` |
| `INT-AC-05` | `auth_live_backend_integration_test.dart` (live HTTP) | Live Customer & Craftsman E2E (Register → Confirm → Login → `/me` → Role Shell → Logout) | **3 / 3 live tests passed** against `http://localhost:5094` + `HerafyDb` | `Passed` |
| `INT-AC-06` | `auth_live_backend_integration_test.dart` test 2 + `auth_screens_widget_test.dart` | Unconfirmed login `401` → warning banner + `إرسال رمز التحقق` → `429` cooldown sync → confirm → login | Verified live (`401` + `429 Retry-After` + `200 confirm` + `200 login`) and in widget UI | `Passed` |
| `INT-AC-07` | `auth_live_backend_integration_test.dart` test 1 + `app_router_test.dart` | Forgot → Unified Reset Password (`Pinput` + passwords) → Success → old password `401`, new password `200` | Verified live (`400` wrong code → `200` valid reset → old `401` / new `200`) and in `GoRouter` UI | `Passed` |
| `INT-AC-08` | `auth_live_backend_integration_test.dart` test 1 + `auth_controller_test.dart` | Cold-boot `restoreSession()` calls `GET /api/auth/me`; tampered token cleared with `sessionExpired` | Verified live (`200` restore + `401` tampered JWT cleared) | `Passed` |
| `INT-AC-09` | `app_router_test.dart` + `auth_models_test.dart` | Strict role isolation (`Customer -> /client`, `Craftsman -> /provider`, `Admin -> /admin-unsupported`), no dual roles | Passed unit & `GoRouter` tests; live Admin login `Not Run` (no `SeedAdmin` configured in Backend) | `Passed` *(Automated)* / `Not Run` *(Live seeded Admin)* |
| `INT-AC-10` | `auth_screens_widget_test.dart` + `theme_and_curtain_test.dart` | Zero overflow in Light & Warm Dark at `375×667`, `412×915`, `375×420`; RTL/LTR; Curtain; waving-box `Pinput` | All 10 screens verified zero overflow, touch targets `>= 48px` / `64px`, Light & Warm Dark green | `Passed` |
| `INT-AC-11` | `dart format`, `dart analyze`, `flutter test` | 0 analyzer issues, 100% tests green including `HomeState`/`HomeController` | `dart analyze`: `No issues found!`; `flutter test`: **`56 / 56 Passed`** | `Passed` |
| `INT-AC-12` | Live SMTP startup + isolated `@herafy-int.test` cleanup | `SmtpEmailSender` verified; synthetic DB test records cleaned | Verified live SMTP `200 OK` and automatic DB cleanup of `@herafy-int.test` | `Passed` |

---

## 4. Not-Run Checks & Remaining Risks

1. **Physical/Emulated Android Device Smoke Test (`Not Run`):** Live HTTP integration and responsive layouts (`375×667`, `412×915`, `375×420`) were verified on Windows host Flutter test runtime with real `dart:io` sockets; physical Android device/emulator testing with real IME keyboard, TalkBack, Android Keystore (`FlutterSecureStorage`), and `http://10.0.2.2:5094` remains recommended before release.
2. **Live Seeded `Admin` Login (`Not Run`):** `SeedAdmin` is not configured in `appsettings.json` (`HerafyDb` has no seeded Admin user). Admin role parsing (`"Admin" -> UserRole.administrator`) and `/admin-unsupported` routing were verified via automated tests.
3. **Read-Only Backend Advisories (`BE-OBS-01`, `BE-OBS-02`):** Recorded in [bug-fixing.md](./bug-fixing.md) without modifying Backend code per user constraint.
