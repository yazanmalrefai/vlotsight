# VoltSight — Progress Report (all work to date)

|                 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Project**     | VoltSight: Smart Electricity Consumption Monitoring and Analytics System                                                                                                                                                                                                                                                                                                                                                                                                                                                             |
| **University**  | Yarmouk University, Graduation Project 2026/2027                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     |
| **Report date** | 19 December 2026                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     |
| **Covers**      | Everything done so far: review of the analysis & design report, review of the database and ML work, backend Step 0 (foundation), Step 1 (accounts & authentication), Step 2 (meters & household profile), Step 3 (readings & consumption), Step 4 (tariffs & the bill), Step 5 (analytics & charts), Step 6 (forecasting), Step 7 (alerts & notifications), the move to readings from a meter simulator (contract 3.0.0), Step 8 (appliances & dashboard), Step 9 (readings from the meter simulator) and the meter simulator itself |

---

## Contents

1. Summary
2. Review of the Analysis and Design Report
3. Review of the database and ML model folder
4. Backend: architecture and agreed decisions
5. Backend: build plan (FR groups)
6. Backend: Step 0 completed
7. Questions answered during the work
8. Environment and how to run
9. Open issues and to-do list
10. Next step

---

## 1. Summary

| Area                                        | Status                                                                                                                                                                                                                                                                                                                                                     |
| ------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Analysis & Design Report                    | Reviewed. Tariff math verified correct; 5 small issues found.                                                                                                                                                                                                                                                                                              |
| Database (PostgreSQL) + ML (LightGBM)       | Reviewed. Solid code; key gaps: subsidized tariff not implemented, demo data not reproducible, model barely beats baselines.                                                                                                                                                                                                                               |
| Backend architecture                        | Agreed: ASP.NET Core (.NET 10), Onion architecture, 3 projects, interfaces + DI, EF Core database-first.                                                                                                                                                                                                                                                   |
| Backend Step 0 (foundation)                 | **Done.** 21 entities, 21 repository + 21 service interfaces in Core with implementations in Infra, DbContext, unit of work, error handling, health check. Builds with 0 warnings.                                                                                                                                                                         |
| Backend Step 1 (accounts & auth)            | **Done.** Register with consent, login (JWT), logout, password reset, profile and language, change password, delete account. 32/32 service checks and 11/11 live API checks pass; 23/23 checks pass against the real database.                                                                                                                             |
| Backend Step 2 (meters & household profile) | **Done.** Lookups, meters with the one subsidized meter rule, household profile, error codes. 33/33 checks pass against the real database.                                                                                                                                                                                                                 |
| Backend Step 3 (readings & consumption)     | **Done.** Readings, meter replacement, demo readings, daily and monthly consumption. 43/43 API checks pass against the real database, and 12/12 calculation checks.                                                                                                                                                                                        |
| Backend Step 4 (tariffs & the bill)         | **Done.** Bill with tiers, deduction and ceiling, bill history, calculator, tariff versions with test and activation. All 18 amounts of Section 2.5 match; 55/55 API checks and 38/38 calculation checks pass.                                                                                                                                             |
| Backend Step 5 (analytics & charts)         | **Done.** Daily, monthly and yearly charts, and a fair comparison of two periods. 34/34 checks pass against the real database.                                                                                                                                                                                                                             |
| Backend Step 6 (forecasting)                | **Done.** Month-end forecast with a range from the trained model, without Python at run time; model versions for administrators. 39/39 checks pass against the real database.                                                                                                                                                                              |
| Backend Step 7 (alerts & notifications)     | **Done.** Alert rules (kWh, budget, tier, above the forecast), alert history, notifications in Arabic and English, and push with Firebase. 65/65 API checks and 14/14 push checks pass. Real pushes need the key file of a Firebase project.                                                                                                               |
| Backend Step 8 (appliances & dashboard)     | **Done.** The user's appliances with estimated use and a comparison with a typical model, reference appliances for administrators, and the home screen in one call. 42/42 API checks pass; Steps 1 to 7 repeated, all pass.                                                                                                                                |
| Backend Step 9 (meter simulator)            | **Done.** A device key per meter, its status (not connected, waiting, online, offline) and the endpoint the simulator sends readings to. Adding and deleting readings is now only for administrators. 69/69 API checks pass; Steps 1 to 8 repeated (2 checks of Step 3 changed on purpose, see 6I). **The whole backend is built: all 68 endpoints LIVE.** |
| Meter simulator                             | **Done.** Console program `backend/VoltsightReadingMeterSimulator`: plays smart meters with realistic hourly use and sends a reading every hour (or faster for a demo), remembers unsent readings, catches up after being off. 34/34 checks pass against the running API.                                                                                  |

---

## 2. Review of the Analysis and Design Report

**File:** `D:\Graduation Project\VoltSight Analysis and Design Report.docx` (7 sections, 8 diagrams).

### 2.1 Contents

| Section | Content                                                                                                                                          |
| ------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| 1       | Description, objectives, audience, scope: mobile app for Jordanian households using EMRC tariff; simulated/manual readings; no real smart meters |
| 2       | Tariff rules: subsidized / non-subsidized / service-meter categories, tiers, fixed deduction, ceiling, test cases                                |
| 3       | FR-01 to FR-26 with MoSCoW priorities, NFR-01 to NFR-06                                                                                          |
| 4       | Activity diagrams AD-1 to AD-4 (images)                                                                                                          |
| 5       | Actors, use-case diagram, 6 use-case specifications                                                                                              |
| 6–7     | ER relationships, 21 relations, constraints, seed SQL for the 2022 tariff                                                                        |

### 2.2 Tariff verification

Every row of the Section 2.5 test-case table was recalculated and **matches** Sections 2.3–2.4.

| kWh  | Subsidized                          | Non-subsidized | Service meter            | Check |
| ---- | ----------------------------------- | -------------- | ------------------------ | ----- |
| 100  | 5.000 − 2.5 = **2.500**             | **12.000**     | **5.000**                | ✓     |
| 200  | 10.000 − 2.5 = **7.500**            | **24.000**     | **10.000**               | ✓     |
| 300  | 15.000 − 2.0 = **13.000**           | **36.000**     | **15.000**               | ✓     |
| 600  | 45.000 − 2.0 = **43.000**           | **72.000**     | **45.000**               | ✓     |
| 800  | **85.000** (no deduction above 600) | **96.000**     | **85.000**               | ✓     |
| 1000 | 125.000 → ceiling **120.000**       | **120.000**    | **125.000** (no ceiling) | ✓     |

The "about 937 kWh" ceiling crossover is also correct: 45 + 0.2(x − 600) = 0.12x → **x = 937.5 kWh**.

### 2.3 Issues found in the report

| #   | Issue                                                                      | Fix                                                                                       |
| --- | -------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| 1   | UC-10 says "lternative"                                                    | Change to "Alternative"                                                                   |
| 2   | Only UC-01, 03, 04, 05, 08, 10 are specified                               | Add a note that only the main use cases are detailed, if the diagram shows UC-02/06/07/09 |
| 3   | Supervisor name is blank on the cover                                      | Fill it in                                                                                |
| 4   | Seed data uses `lower_kwh = 0` while Section 2.3 says "1 – 300"            | State once that lower bounds are exclusive and upper bounds inclusive                     |
| 5   | No seed data shown for `SUBSCRIBER_CATEGORY` (which holds `apply_ceiling`) | Add it to Section 7.3                                                                     |

---

## 3. Review of the database and ML model folder

**Folder:** `D:\Graduation Project\voltsight -DB & model\voltsight\`

### 3.1 Contents

| File / folder                                                               | Purpose                                                                                           |
| --------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| `create_voltsight_schema.sql`                                               | Creates all 21 tables, constraints, triggers, indexes, categories, and the 2022 tariff as a DRAFT |
| `create_demo_budget_alert.sql.sql`                                          | One-off demo: budget alert for bill 57                                                            |
| `automate_demo_budget_alerts.sql.sql`                                       | Trigger that creates budget alerts when a forecast is saved                                       |
| `list_meters_with_customer_details.sql`, `show_demo_bill_forecast*.sql.sql` | Demo queries                                                                                      |
| `VoltSight_ML/prepare_monthly.py`                                           | Builds month-end training snapshots at days 7, 14, 21, 28                                         |
| `VoltSight_ML/train_daily.py`                                               | Next-day LightGBM model                                                                           |
| `VoltSight_ML/train_monthly.py`                                             | Month-end LightGBM point model                                                                    |
| `VoltSight_ML/train_monthly_intervals.py`                                   | 5th/95th quantile models for a low–high range                                                     |
| `VoltSight_ML/register_model.py`                                            | Registers the model in `model_version`                                                            |
| `VoltSight_ML/forecast_meter.py`, `forecast_meter_intervals.py`             | Forecast a meter from the database, optionally save `bill_estimate` + `bill_line`                 |
| `VoltSight_ML/predict_from_db.py`, `save_forecast.py`, `predict_example.py` | Earlier versions of the above                                                                     |
| `VoltSight_ML/models/`                                                      | `daily_v1`, `monthly_v1`, `monthly_intervals_v1` with metadata                                    |
| `VoltSight_ML/data/`                                                        | ESHED-38 dataset (Erbil, 38 houses, 2020–2025) and train/valid/test splits                        |

### 3.2 Strengths

- The schema enforces the report's rules **in the database itself**: one subsidized meter per user, no decreasing readings unless replaced, no overlapping published tariffs, `model_id` only on projections, notification goes to the meter owner.
- Uses `NUMERIC` for money and kWh, identity keys, cascading deletes for the privacy law.
- The ML scripts are careful: time-based splits, validation-based model selection, SHA-256 checks on model files, no duplicate saved forecasts, no stored passwords.

### 3.3 Model results

| Model                 | LightGBM MAE | Simple baseline MAE             | Verdict                 |
| --------------------- | ------------ | ------------------------------- | ----------------------- |
| Month-end consumption | 46.5 kWh     | 48.1 kWh (daily average × days) | ~3% better              |
| Month-end energy bill | 5.96 JD      | 6.24 JD                         | ~4% better              |
| Next-day consumption  | 5.74 kWh     | 5.70 kWh (7-day average)        | **Worse** than baseline |

| Range model (target 90%) | Validation coverage | Test coverage |
| ------------------------ | ------------------- | ------------- |
| All days                 | 86.0%               | 89.6%         |
| Day 28                   | 81.4%               | 88.8%         |

### 3.4 Issues found

| #   | Issue                                                                                                                                                                                                                                  | Impact                                               |
| --- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------- |
| 1   | **Subsidized tariff not implemented anywhere.** All scripts accept only `NON_SUBSIDIZED` meters; no fixed deduction or ceiling code.                                                                                                   | FR-13, FR-14, NFR-01 unmet; main audience not served |
| 2   | **Demo data not reproducible.** Tariff `SEED-JO-RESIDENTIAL-2026-V1`, meter `SEED-JO-2026-12`, daily consumption, governorates and companies are not created by any file. Alert scripts hardcode `bill_id = 56/57` and a 60 JD budget. | Nothing runs on a fresh database                     |
| 3   | **Model barely beats baselines**, and it is trained on Erbil (Iraq) data, not Jordan (`jordan_validated: false`).                                                                                                                      | Must be presented honestly in the report             |
| 4   | **Forecast only works on days 7, 14, 21, 28** with 30 consecutive days of data. The daily-average fallback from UC-05 is not written. **Solved in Step 6:** works every day, with the fallback.                                        | FR-19 limited                                        |
| 5   | Missing: reading → daily consumption conversion, "above forecast high" alert (FR-21), tier warning (FR-16, FR-20), tariff activation with test cases (UC-10). **Solved in Steps 3, 4 and 7.**                                          | Several FRs unmet                                    |
| 6   | Housekeeping: `.sql.sql` file names, duplicated tier-billing code in 3 scripts, outdated scripts, usage notes pointing to `C:\Users\pc\VoltSight_ML`.                                                                                  | Tidiness                                             |

These gaps will be closed in backend Steps 3, 4, 6 and 7.

---

## 4. Backend: architecture and agreed decisions

### 4.1 Projects

| Folder          | Project file            | Namespace                  | Role                                                     |
| --------------- | ----------------------- | -------------------------- | -------------------------------------------------------- |
| `VoltsightCore` | `VoltsightCore.csproj`  | `VoltSight.Core`           | Domain: entities and **interfaces only**                 |
| `voltsigtInfra` | `voltsightInfra.csproj` | `VoltSight.Infrastructure` | **All implementations**: EF Core, repositories, services |
| `voltsight`     | `voltsight.csproj`      | `VoltSight.Api`            | ASP.NET Core Web API: controllers, middleware, startup   |

References: Core → nothing; Infra → Core; API → Core + Infra.

### 4.2 Decisions made with you

| #   | Your request                                                                                                                     | What was done                                                                                                                  |
| --- | -------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| 1   | Build the backend with ASP.NET and Onion architecture                                                                            | 3 layers, dependencies point inward                                                                                            |
| 2   | Separate files and classes; use interfaces and DI                                                                                | One class per file; every class used through an interface; all registrations in one DI method                                  |
| 3   | Each entity and the base functions get a separate class and interface                                                            | Base interfaces + 21 per-entity repository interfaces and classes; base service + 21 per-entity service interfaces and classes |
| 4   | Folders organized **by type** (chosen over by-entity)                                                                            | `Entities/`, `Repositories/`, `Services/`                                                                                      |
| 5   | Core `Repositories/` and `Services/` hold the **interfaces**; Infra `Repositories/` and `Services/` hold the **implementations** | Done, with the same folder names on both sides                                                                                 |
| 6   | A detailed document after each step                                                                                              | Written after every step; kept outside the repository                                                                          |
| 7   | Split the work into small groups of related FRs                                                                                  | 9 steps (Section 5)                                                                                                            |

### 4.3 Technical decisions

| Decision                                                | Reason                                                                                                                           |
| ------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| .NET 10 (LTS)                                           | Matches the projects you created; 11.x packages were rejected as incompatible                                                    |
| EF Core 10 + Npgsql, **database-first** (no migrations) | `create_voltsight_schema.sql` already has triggers, partial unique indexes and an exclusion constraint. EF only maps the tables. |
| Snake-case naming convention                            | `ReadingKwh` ↔ `reading_kwh` automatically                                                                                       |
| `decimal` for kWh and JD                                | Exact bills (NFR-01)                                                                                                             |
| Text constants instead of enums                         | Match the database's uppercase strings exactly                                                                                   |
| No repository factory in the unit of work               | Constructor injection keeps every dependency visible and testable                                                                |
| Password in .NET user secrets                           | Never stored in the project or Git                                                                                               |
| Scalar UI for testing                                   | Browse and call endpoints at `/scalar`                                                                                           |

---

## 5. Backend: build plan (FR groups)

| Step  | Group                                                                 | Requirements                            | Status  |
| ----- | --------------------------------------------------------------------- | --------------------------------------- | ------- |
| **0** | Foundation                                                            | —                                       | ✅ Done |
| **1** | Accounts & authentication                                             | FR-01–05, NFR-03, NFR-04                | ✅ Done |
| **2** | Meters, household profile, lookup data                                | FR-06–08                                | ✅ Done |
| **3** | Readings & daily consumption                                          | FR-09–12                                | ✅ Done |
| **4** | Tariffs & bill calculator (tested against Section 2.5)                | FR-13–16, FR-24, NFR-01, NFR-05, NFR-06 | ✅ Done |
| **5** | Analytics & charts                                                    | FR-17–18                                | ✅ Done |
| **6** | Forecasting (uses the Python model)                                   | FR-19, FR-26                            | ✅ Done |
| **7** | Alerts & notifications                                                | FR-20–22                                | ✅ Done |
| **8** | Appliances, admin reference data, home dashboard                      | FR-23, FR-25                            | ✅ Done |
| **9** | Readings from the meter simulator (device key, device API, dashboard) | FR-09, FR-10                            | ✅ Done |
| —     | Meter simulator (separate project, after the backend)                 | FR-09                                   | ✅ Done |

**Change of 18 December 2026:** the user no longer types readings. A separate **meter simulator** acts like a smart meter and sends a reading every hour to `POST /api/device/readings`, with a secret key per meter that the user creates in the app. The forecast, bill and alerts use these readings. The demo history (one year of past readings at once) stays. The API contract was updated to version 3.0.0 (Sections 7.8, 8 and 13A). Step 9 needs a database change: a device key (stored as a hash) and the time of the last device reading per meter.

---

## 6. Backend: Step 0 completed

Summary:

### 6.1 Folder structure

```
voltsight/
├── voltsight.slnx
├── docs/
│   └── Progress-Report.md                    this file
├── VoltsightCore/                            INTERFACES + DOMAIN
│   ├── Entities/                  21         one class per table
│   ├── Constants/                  6         DB allowed values
│   ├── Exceptions/                 4         404 / 400 / 409 / 403
│   ├── Repositories/
│   │   ├── Base/                   4         IReadRepository, IWriteRepository, IRepository, IUnitOfWork
│   │   └── I<Entity>Repository    21
│   └── Services/
│       ├── Base/                   1         IBaseService
│       └── I<Entity>Service       21
├── voltsigtInfra/                            IMPLEMENTATIONS
│   ├── DependencyInjection.cs                AddInfrastructure(): all registrations
│   ├── Data/
│   │   ├── VoltSightDbContext.cs
│   │   └── Configurations/        21         EF mapping per entity
│   ├── Persistence/UnitOfWork.cs
│   ├── Repositories/
│   │   ├── Base/Repository.cs      1
│   │   └── <Entity>Repository     21
│   └── Services/
│       ├── Base/BaseService.cs     1
│       └── <Entity>Service        21
└── voltsight/                                API
    ├── Program.cs
    ├── appsettings.json
    ├── Properties/launchSettings.json
    ├── Controllers/HealthController.cs
    └── Middleware/ExceptionHandlingMiddleware.cs
```

### 6.2 What each part does

| Part                           | Description                                                                                                                                                                                                              |
| ------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Entities**                   | Plain C# classes matching the 21 tables. `AppUser` = report's USER (`user` is reserved in PostgreSQL).                                                                                                                   |
| **Repository interfaces**      | `IRepository<T>` = read (get, list, first, any, count) + write (add, add range, update, remove). `IUserRepository` adds email lookup; `IMeterRepository` adds meters-by-user and the one-subsidized-meter check (FR-07). |
| **Service interfaces**         | `IBaseService<T>`: get by id (throws 404), get all, create, update, delete. One interface per entity extends it.                                                                                                         |
| **Repository implementations** | Abstract `Repository<T>` written once with EF Core; 21 entity classes inherit it.                                                                                                                                        |
| **Service implementations**    | Abstract `BaseService<T>` written once; methods are `virtual` so entity services can override them to add rules. Each entity service receives its own typed repository.                                                  |
| **Unit of work**               | Commits changes from all repositories at once; can run several steps in one transaction.                                                                                                                                 |
| **DbContext + configurations** | Map entities to the existing tables: keys, composite keys, identity columns, unique indexes, relationships, delete rules, and the database triggers (`reading`, `notification`, `bill_estimate`).                        |
| **Exception middleware**       | Turns errors into standard JSON (RFC 7807). Business exceptions → 404/400/409/403. PostgreSQL trigger errors → 400 with the trigger's message; unique violations → 409; anything else → 500 with details hidden.         |
| **Health check**               | `GET /api/health/db` goes controller → service → repository → database and lists the subscriber categories.                                                                                                              |

### 6.3 Request flow

```
HTTP request
  → Controller                     (voltsight)
  → I<Entity>Service               (Core interface)
      ↳ <Entity>Service            (Infra implementation)
  → I<Entity>Repository            (Core interface)
      ↳ <Entity>Repository         (Infra implementation)
  → VoltSightDbContext (EF Core)   (Infra)
  → PostgreSQL                     (triggers and constraints still apply)
```

### 6.4 Packages (resolved versions)

| Project | Package                               | Version |
| ------- | ------------------------------------- | ------- |
| Infra   | Npgsql.EntityFrameworkCore.PostgreSQL | 10.0.4  |
| Infra   | EFCore.NamingConventions              | 10.0.1  |
| API     | Microsoft.AspNetCore.OpenApi          | 10.0.16 |
| API     | Scalar.AspNetCore                     | 3.5.0   |
| Core    | —                                     | none    |

### 6.5 Verification

| Check                                   | Result                                                                                     |
| --------------------------------------- | ------------------------------------------------------------------------------------------ |
| `dotnet build voltsight.slnx`           | Succeeded, **0 warnings, 0 errors**                                                        |
| Startup DI validation                   | All 21 services, 21 repositories and the unit of work resolved                             |
| `GET /openapi/v1.json`                  | 200 OK                                                                                     |
| `GET /api/health/db` without a password | Clean error JSON; log shows the query reached PostgreSQL and only the password was missing |
| `GET /api/health/db` with the password  | **Pending:** you need to set the user secret (Section 8)                                   |

### 6.6 How the structure evolved

| Revision | Change                                                                                                          | Why                                                                              |
| -------- | --------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------- |
| 1        | Generic `IRepository<T>` and a unit of work that created repositories                                           | First version                                                                    |
| 2        | Split into read/write interfaces; one repository interface and class per entity; removed the repository factory | Your request: separate class and interface per entity and for the base functions |
| 3        | Added base service + one service interface and class per entity                                                 | Your request: folders for entities, services, repositories (by type)             |
| 4        | Moved all implementations to Infra; Core holds only interfaces in `Repositories/` and `Services/`               | Your request: Core defines, Infra implements                                     |

---

## 6A. Backend: Step 1 completed

Summary:

### 6A.1 Requirements met

| Req.   | How                                                                                                                           |
| ------ | ----------------------------------------------------------------------------------------------------------------------------- |
| FR-01  | `POST /api/auth/register`: validated name, email, Jordanian mobile, strong password; email stored lower-case; duplicate → 409 |
| FR-02  | `acceptPrivacyNotice` must be true or no account is created; `consent_at` saved                                               |
| FR-03  | Login → 60-minute JWT; logout revokes the token; forgot/reset password with a single-use 30-minute code                       |
| FR-04  | `GET`/`PUT /api/users/me`: name, mobile, language (ar/en)                                                                     |
| FR-05  | `DELETE /api/users/me` with password; database cascade removes all the user's data                                            |
| NFR-03 | BCrypt (cost 12); HTTPS redirect; HSTS in production                                                                          |
| NFR-04 | Consent required and time-stamped; full deletion                                                                              |

### 6A.2 New pieces (Core interface → Infra implementation)

| Core `Services/`          | Infra `Services/`                               |
| ------------------------- | ----------------------------------------------- |
| `IPasswordHasher`         | `BcryptPasswordHasher`                          |
| `ITokenService`           | `JwtTokenService`                               |
| `IRevokedTokenStore`      | `InMemoryRevokedTokenStore`                     |
| `ICurrentUserService`     | `CurrentUserService`                            |
| `IEmailSender`            | `LogEmailSender` (writes emails to the console) |
| `IAuthService`            | `AuthService`                                   |
| `IUserService` (extended) | `UserService` (extended)                        |

Plus Core `DTOs/Auth`, `DTOs/Users`, `Validation/`; Infra `Settings/JwtSettings`, `Mappings/UserMappings`; API `AuthController`, `UsersController` and `Extensions/` (JWT, rate limiting, OpenAPI Bearer).

### 6A.3 Endpoints

| Method             | URL                             | Login? |
| ------------------ | ------------------------------- | ------ |
| POST               | `/api/auth/register`            | No     |
| POST               | `/api/auth/login`               | No     |
| POST               | `/api/auth/logout`              | Yes    |
| POST               | `/api/auth/forgot-password`     | No     |
| POST               | `/api/auth/reset-password`      | No     |
| GET / PUT / DELETE | `/api/users/me`                 | Yes    |
| POST               | `/api/users/me/change-password` | Yes    |

All other endpoints now **require login by default**.

### 6A.4 Security highlights

- Same error and same timing for unknown email and wrong password; forgot-password always returns 202.
- 10 auth requests per minute per IP, then 429.
- Reset codes use a different audience (cannot log in) and stop working once the password changes.
- JWT signing key stored in user secrets (generated during this step), validated at startup.
- Vulnerable indirect package `Microsoft.Bcl.Cryptography` 10.0.2 replaced with patched 10.0.16.

### 6A.5 Verification

| Check                                                                    | Result                                                                                                            |
| ------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------- |
| Build                                                                    | 0 warnings, 0 errors                                                                                              |
| Service checks (real classes + fake repository)                          | **32/32 passed**                                                                                                  |
| Live API checks (401s, validation, consent, logout, rate limit, OpenAPI) | **11/11 as expected**                                                                                             |
| Full round-trip with PostgreSQL                                          | **23/23 passed** (15 December 2026). The first run found that 19 entities used wrong (plural) table names; fixed. |

---

## 6B. Backend: Step 2 completed

| Item                     | Result                                                                                                     |
| ------------------------ | ---------------------------------------------------------------------------------------------------------- |
| FR-06                    | Add, view, edit and delete meters, with lookups for governorates, companies and categories                 |
| FR-07                    | One subsidized meter per user: adding a second saves it as non-subsidized; editing to subsidized gives 409 |
| FR-08                    | Household profile per meter                                                                                |
| Ownership                | Users only reach their own meters; any other meter gives 404                                               |
| Error codes              | Every expected error has a stable `code`, including Step 1                                                 |
| Reference data           | `backend/database/seed_reference_data.sql`: 12 governorates, 3 companies                                   |
| Tests against PostgreSQL | Step 2: 33/33. Step 1 repeated: 23/23                                                                      |

---

## 6C. Backend: Step 3 completed

| Item                  | Result                                                                                         |
| --------------------- | ---------------------------------------------------------------------------------------------- |
| FR-09                 | Add a reading with date and time, also an older one; history with pages; delete a mistake      |
| FR-10                 | A lower reading is refused unless the meter was replaced                                       |
| FR-11                 | Demo meters generate 1–365 days of readings at 3 usage levels                                  |
| FR-12                 | Daily and monthly consumption, in Jordanian days, recalculated after every change              |
| Simultaneous requests | The meter is locked during a change, so no result is lost                                      |
| Tests                 | Calculation: 12/12. API with PostgreSQL: 43/43. Step 2 repeated: 33/33. Step 1 repeated: 23/23 |

---

## 6D. Backend: Step 4 completed

| Item         | Result                                                                                         |
| ------------ | ---------------------------------------------------------------------------------------------- |
| FR-13, FR-14 | Monthly bill from the tariff of the meter's category, with fixed deduction and ceiling         |
| FR-15, FR-16 | Price per tier, and kWh left before the next tier                                              |
| FR-24, UC-10 | Administrators add, test and activate tariff versions; old bills keep their old tariff         |
| NFR-01       | All 18 amounts of Section 2.5 of the report match exactly                                      |
| Setup        | `backend/database/activate_tariff_2022.sql` activates the 2022 tariff                          |
| Tests        | Calculation: 38/38. API with PostgreSQL: 55/55. Steps 3, 2 and 1 repeated: 43/43, 32/32, 23/23 |

---

## 6E. Backend: Step 5 completed

| Item     | Result                                                                               |
| -------- | ------------------------------------------------------------------------------------ |
| FR-17    | Daily, monthly and yearly charts of kWh; cost per month and year                     |
| FR-18    | This month with last month or the same month last year, or any two periods           |
| Fairness | Only complete days and the same number of days are compared                          |
| Tests    | API with PostgreSQL: 34/34. Steps 4, 3, 2 and 1 repeated: 55/55, 43/43, 32/32, 23/23 |

---

## 6F. Backend: Step 6 completed

| Item                                   | Result                                                                                                                 |
| -------------------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| FR-19                                  | Expected kWh and bill at the end of the month, with a low and a high value; saved once per month                       |
| FR-26                                  | Administrators register model versions and set the active one                                                          |
| Model                                  | The trained LightGBM files are read directly in C#. Same result as Python on all 2,546 saved predictions               |
| Fallback (UC-05)                       | Daily average when there are fewer than 30 days of history or no usable model                                          |
| Accuracy (2025 test data, Erbil homes) | Average error 58 kWh on day 14 and 27 kWh on day 21, of about 699 kWh per month; the daily average gives 60 and 29 kWh |
| Tests                                  | Calculation: 30/30. API with PostgreSQL: 39/39. Steps 5 to 1 repeated: 34/34, 55/55, 43/43, 32/32, 23/23               |
| Setup                                  | `backend/database/register_forecast_model.sql` registers and activates the model                                       |

---

## 6G. Backend: Step 7 completed

| Item           | Result                                                                                                                                                                                                                                                          |
| -------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| FR-20          | Rules for a kWh limit, a budget in JD and a tier warning. A budget warns first with the forecast, then with the bill itself                                                                                                                                     |
| FR-21          | Alert when use is above the high value of the first forecast of the month, checked from 7 days after it. On the 2024 and 2025 test homes this gives an alert in 10 to 15% of the months; comparing with a forecast of 3 days before would give one in 38 to 61% |
| FR-22, UC-08   | Every alert is kept in the app as a notification, in the user's language, and is pushed in the background with Firebase                                                                                                                                         |
| No repeats     | Once a month for each rule and limit. Deleting a wrong reading removes the alerts it caused                                                                                                                                                                     |
| New table      | `device_token` (the phones), created by `backend/database/add_device_token.sql`                                                                                                                                                                                 |
| Tests          | API with PostgreSQL: 65/65. Push with a fake Firebase server: 14/14. Steps 6 to 1 repeated: 39/39, 34/34, 55/55, 43/43, 32/32, 23/23                                                                                                                            |
| Not tested yet | A push to a real phone: it needs the team's Firebase project                                                                                                                                                                                                    |

**Setup of real pushes** (once, on the computer that runs the API): create a project in the Firebase console, download the service account key (Project settings → Service accounts), keep the file **outside the repository**, and in `backend/voltsight` run:

```
dotnet user-secrets set "Firebase:CredentialsFile" "C:\path\to\key.json"
```

Without this setting everything works, but pushes are only written to the log.

---

## 6H. Backend: Step 8 completed

| Item           | Result                                                                                                                                                                                                                                                                                          |
| -------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| FR-23          | The user lists the appliances of a meter. For each: estimated kWh a day and a month, its share of last month's real use, and its power compared with a typical model (below, near ±10 %, above)                                                                                                 |
| FR-25          | Administrators add, change and delete the reference appliances. Deleting one keeps the user's appliances and their power. The other charges were already part of the tariff (Step 4)                                                                                                            |
| Home dashboard | `GET /api/meters/{id}/dashboard`: today, this month with the bill, the next tier, the forecast, last month and unread notifications, in one call. It uses the other services, so the numbers are the same as on the other screens. Parts that cannot be calculated yet are `null`, not an error |
| Data           | `backend/database/seed_appliance_references.sql` (optional): 19 typical sizes, without brands. No change to the tables                                                                                                                                                                          |
| Tests          | API with PostgreSQL: 42/42. Steps 7 to 1 repeated: 65/65, 39/39, 34/34, 55/55, 43/43, 32/32, 23/23. No unhandled errors                                                                                                                                                                         |
| Contract       | Version 3.1.0: 64 of 68 endpoints LIVE; the 4 DRAFT ones are for the meter simulator (Step 9)                                                                                                                                                                                                   |

---

## 6I. Backend: Step 9 completed

| Item               | Result                                                                                                                                                                                                                                                                                                            |
| ------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Database           | New table `meter_device` (one row per connected meter): the SHA-256 hash of the key, its last 4 characters, when it was made and the time of the newest reading from the simulator. In `create_voltsight_schema.sql` (now 23 tables) and, for an existing database, `backend/database/add_meter_device.sql`       |
| Connecting a meter | `GET /api/meters/{id}/device` (status), `POST …/device/key` (new key, shown once; the old key stops working at once), `DELETE …/device` (disconnect; readings stay). The status is also in the meter and the dashboard (`deviceStatus`). Online = a reading in the last 3 hours                                   |
| Device API         | `POST /api/device/readings` with the header `X-Device-Key`, no user token: 1 to 500 readings, oldest first, all or nothing; an exact repeat is skipped; an error says which reading (`readingIndex`). The same rules as before (FR-10, meter replacement). At most 60 requests a minute per key                   |
| Old endpoints      | Adding and deleting a reading moved to `/api/admin/meters/{id}/readings`, only for administrators, to correct a wrong reading. The user addresses are gone                                                                                                                                                        |
| Tests              | API with PostgreSQL: 69/69, including 500 hourly readings in one request (0.2 s) and the daily totals that follow from them. Steps 1 to 8 repeated: all pass; in Step 3, 2 checks now fail on purpose (they expected that no one can change another user's readings; administrators now can). No unhandled errors |
| Contract           | Version 3.2.0: all 68 endpoints LIVE                                                                                                                                                                                                                                                                              |

---

## 6J. Meter simulator completed

| Item     | Result                                                                                                                                                                                                                                                                |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Project  | `backend/VoltsightReadingMeterSimulator`, a console program in the same solution. It talks to the API only over HTTP and uses none of the backend projects                                                                                                            |
| Use      | Hour by hour in Jordan time: low at night, a morning peak, most in the evening; more in summer and winter and at the weekend; ±15 % noise. Day totals as in the demo history (LOW 5, TYPICAL 12, HIGH 23 kWh)                                                         |
| Sending  | A reading at every full hour (`IntervalMinutes` 1 to 60 for a demo). Missed readings after being off are sent at once, at most 500 a request                                                                                                                          |
| Memory   | Each meter remembers its number and unsent readings in a file, so a reading is sent again with the same number and time; nothing is counted twice                                                                                                                     |
| Commands | `dotnet run` (until Ctrl+C), `dotnet run -- now` (one reading now), `dotnet run -- replace <name> <kWh>` (FR-10)                                                                                                                                                      |
| Errors   | A wrong key or a refused reading stops that meter with advice; no connection, server errors and 429 are tried again after a minute                                                                                                                                    |
| Tests    | 34/34 against the running API: settings, first reading, catch-up, resend after an outage, repeats, replacement, wrong key, a start number below the demo history, a week of use per profile, long gaps, 600 readings in 2 requests, and the normal loop with 1 minute |

---

## 6K. Simulator without a key (31 December 2026)

This replaces the device key and the hourly readings described in 6I and 6J.

| Topic        | Now                                                                                                                       |
| ------------ | ------------------------------------------------------------------------------------------------------------------------- |
| Connecting   | Nothing to do: every registered meter gets readings by itself. The device key and its endpoints are removed               |
| Interval     | One reading per meter every 30 seconds                                                                                    |
| Start        | The backend starts the simulator, and it stops with the backend                                                           |
| Security     | The two device endpoints accept calls only from the computer of the API                                                   |
| Demo history | Can also be filled after the simulator has started                                                                        |
| Database     | `meter_device` is no longer used (now 22 tables)                                                                          |

How it works: [Meter-Simulator-Guide.md](Meter-Simulator-Guide.md). API: contract version 4.0.0.

---
## 7. Questions answered during the work

**How do I give Claude external files?**
Paste the full path in a message, drag a file into the terminal, use `@` for files in the project, paste images with Alt+V, or run `/add-dir` for another folder.

**Why the `Base` folder?**
It holds the generic code every entity shares (`IRepository<T>`, `Repository<T>`, `IBaseService<T>`, `BaseService<T>`, `IUnitOfWork`), kept apart from the 21 entity-specific files. The base code is written once instead of 21 times. The folder itself is only organization and can be removed without changing any code.

**Why does each entity have a configuration class if we do not use EF Core?**
We **do** use EF Core, to read and write data. We only do not use its **migrations** (creating tables). The configuration classes describe how each **entity** maps to its existing table (names, keys, identity columns, triggers); they are not repository configurations. Decision: **keep EF Core**.

**Are we using EF Core?**
Yes, EF Core 10 with Npgsql, used **only in Infra**. It is database-first: it maps the tables created by your SQL script and never runs migrations, so all your triggers and constraints stay in force. Core has no EF code, so the data technology could be swapped by rewriting only Infra.

---

## 8. Environment and how to run

| Item       | Value                                                               |
| ---------- | ------------------------------------------------------------------- |
| OS         | Windows 11 Pro                                                      |
| .NET SDK   | 11.0.101 (projects target .NET 10)                                  |
| PostgreSQL | Running locally on port 5432, database `voltsight`, user `postgres` |
| API URLs   | `http://localhost:5254`, `https://localhost:7074`                   |

**Steps**

1. Make sure `create_voltsight_schema.sql`, then `seed_reference_data.sql`, `activate_tariff_2022.sql`, `register_forecast_model.sql` and `add_device_token.sql` from `backend/database`, have been run on the `voltsight` database.
2. Store the connection string once (in the solution folder):

   ```
   dotnet user-secrets set "ConnectionStrings:VoltSight" "Host=localhost;Port=5432;Database=voltsight;Username=postgres;Password=YOUR_PASSWORD" --project voltsight
   ```

3. Run the `voltsight` project from Visual Studio, or `dotnet run --project voltsight`.
4. Open `http://localhost:5254/scalar` and call **GET /api/health/db**.

---

## 9. Open issues and to-do list

### Backend

- [x] Set the database password in user secrets and confirm `GET /api/health/db` returns the 3 categories.
- [x] Test Step 1 against the real database.
- [ ] Every teammate: run `seed_reference_data.sql`, `activate_tariff_2022.sql`, `register_forecast_model.sql` and `add_device_token.sql` from `backend/database` once (and, optionally, `seed_appliance_references.sql`).
- [ ] Create the Firebase project, set `Firebase:CredentialsFile` and test a push on a real phone.
- [ ] Check whether EMRC has published a newer tariff than April 2022.
- [ ] Add an automated test project (the tests so far are scripts outside the repository).
- [ ] Optional: rename the `voltsigtInfra` folder to `voltsightInfra` (missing "h").
- [ ] Pin exact NuGet versions (currently `10.*`) before submission.
- [x] Add authentication (Step 1).
- [ ] Later: real email sending (SMTP), persistent logout list, refresh tokens (see Step 1 limitations).

### Report

- [ ] Fix "lternative" in UC-10.
- [ ] Fill in the supervisor name.
- [ ] Note that only the main use cases are detailed.
- [ ] State the tier boundary rule (lower exclusive, upper inclusive).
- [ ] Add `SUBSCRIBER_CATEGORY` seed data to Section 7.3.
- [ ] Present model accuracy honestly: small gain over baseline, trained on Erbil data.

### Database / ML

- [ ] Write a seed script that builds all demo data from scratch.
- [ ] Remove hardcoded `bill_id` values from the alert scripts.
- [x] Rename `.sql.sql` files and make the demo scripts fit the backend (see `database/README.md`).
- [ ] Remove or archive the older scripts (`predict_from_db.py`, `save_forecast.py`).

---

## 10. Next step

The backend and the meter simulator are complete. What is left:

| Part           | Work                                                                                                 |
| -------------- | ---------------------------------------------------------------------------------------------------- |
| Flutter app    | Build the screens against contract 3.2.1; the device screen of Section 7.8 replaces typing a reading |
| Screen designs | Update `Voltsight screens/` (they still show typing a reading)                                       |
| To-do list     | Section 9: Firebase project, automated test project, exact package versions                          |
