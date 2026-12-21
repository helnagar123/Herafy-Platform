# Backend–Frontend Integration (Web): Module 01 — Phase 3: Environment Setup

**Platform:** Web (`frontend/web`)  
**Backend:** `backend/Herafy.API`  
**Date:** 2026-12-14  

---

## 1. Runtime & SDK Versions (`Confirmed`)

- **OS:** Windows
- **.NET SDK:** `11.0.100` (targeting `net10.0`)
- **Node.js / npm:** `v24.14.1` / `11.12.1`
- **Next.js:** `16.4.6` (React `19.3.0`)

---

## 2. Database & Migration Readiness (`Confirmed`)

- **Database:** Local SQL Server (`DefaultConnection` configured in `backend/Herafy.API/appsettings.json` targeting `HerafyDb` on local instance `.`).
- **EF Core Migrations Check:** `dotnet ef migrations list --project .\backend\Herafy.Infrastructure --startup-project .\backend\Herafy.API --no-build` succeeded and confirmed all 3 migrations are applied:
  1. `20261207152718_InitialCreate`
  2. `20261208143604_AddOtp`
  3. `20261209213215_OtpDestinationForEmail`
- **Identity Seeding:** `IdentitySeeder.SeedAsync` seeds roles (`Admin`, `Customer`, `Craftsman`) on API startup.

---

## 3. Configuration & CORS Setup

- **Backend CORS (`backend/Herafy.API/Program.cs`):** Added `"WebFrontend"` CORS policy allowing `http://localhost:3000` and `http://127.0.0.1:3000` with `AllowAnyHeader()`, `AllowAnyMethod()`, and `WithExposedHeaders("Retry-After")`.
- **Web Environment (`frontend/web/.env.local`, gitignored via `.env*`):**
  - `NEXT_PUBLIC_API_BASE_URL=http://localhost:5094`
- **Email / OTP Delivery in Local Test Environment:** `EmailSettings` in `appsettings.json` has empty SMTP credentials, so `DependencyInjection.cs` registers `ConsoleEmailSender` (writing 6-digit OTPs to `Herafy.API` stdout logs during local testing).

---

## 4. Startup Commands & Local URLs

- **Backend API:** `dotnet run --project .\backend\Herafy.API\Herafy.API.csproj --launch-profile http` → `http://localhost:5094` (OpenAPI/Swagger at `/openapi/v1.json` and `/swagger` in Development).
- **Web Frontend:** `npm run dev` (or `npm run start -- --port 3000`) inside `frontend/web` → `http://localhost:3000`.
