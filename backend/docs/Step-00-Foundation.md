# VoltSight Backend — Step 0: Foundation

| | |
|---|---|
| **Step** | 0 of 8 |
| **Covers** | Architecture, project wiring, all 21 entities, database mapping, repository and service interfaces (Core) and their implementations (Infrastructure), unit of work, dependency injection, error handling |
| **Functional requirements** | None directly. Every later step builds on this. |
| **Status** | Done. Builds with 0 warnings; all DI registrations validated at startup. |
| **Date** | 13 December 2026 |

---

## 1. Goal

Set up a loosely coupled, layered ASP.NET Core backend on top of the PostgreSQL database already created by `create_voltsight_schema.sql`, so that every later step only adds business logic and endpoints.

---

## 2. Architecture

The solution follows the **Onion / Clean Architecture** style. Dependencies only point **inward**, toward the Core.

```
┌───────────────────────────────────────────────┐
│  voltsight  (API / Presentation)              │
│  Controllers, DTOs, middleware, Program.cs    │
│   ┌───────────────────────────────────────┐   │
│   │ voltsigtInfra  (Infrastructure)       │   │
│   │ IMPLEMENTATIONS:                      │   │
│   │ Repositories/, Services/, EF Core,    │   │
│   │ PostgreSQL, unit of work, DI          │   │
│   │   ┌───────────────────────────────┐   │   │
│   │   │ VoltsightCore  (Domain)       │   │   │
│   │   │ CONTRACTS:                    │   │   │
│   │   │ Entities, Repositories/ and   │   │   │
│   │   │ Services/ interfaces,         │   │   │
│   │   │ constants, exceptions         │   │   │
│   │   └───────────────────────────────┘   │   │
│   └───────────────────────────────────────┘   │
└───────────────────────────────────────────────┘
```

### 2.1 The rule: Core defines, Infrastructure implements

| | **VoltsightCore** (interfaces) | **voltsigtInfra** (implementations) |
|---|---|---|
| Repositories | `Repositories/I<Entity>Repository.cs` | `Repositories/<Entity>Repository.cs` |
| Repository base | `Repositories/Base/IRepository.cs` … | `Repositories/Base/Repository.cs` |
| Services | `Services/I<Entity>Service.cs` | `Services/<Entity>Service.cs` |
| Service base | `Services/Base/IBaseService.cs` | `Services/Base/BaseService.cs` |
| Unit of work | `Repositories/Base/IUnitOfWork.cs` | `Persistence/UnitOfWork.cs` |

The folder names are the same on both sides, so for any interface you know exactly where its implementation lives.

### 2.2 Project references

| Project | Namespace | References | NuGet packages |
|---|---|---|---|
| `VoltsightCore` | `VoltSight.Core` | nothing | nothing |
| `voltsigtInfra` | `VoltSight.Infrastructure` | Core | `Npgsql.EntityFrameworkCore.PostgreSQL` 10.x, `EFCore.NamingConventions` 10.x |
| `voltsight` | `VoltSight.Api` | Core, Infra | `Microsoft.AspNetCore.OpenApi` 10.x, `Scalar.AspNetCore` 3.5.0 |

All projects target **.NET 10 (LTS)**. The 11.x packages were rejected because they need .NET 11.

### 2.3 Why this is loosely coupled

1. **Core contains no implementation code.** It has no packages and knows nothing about EF Core or PostgreSQL.
2. **Every class depends on interfaces, never on concrete classes.** A controller asks for `IMeterService`; DI supplies `MeterService`. `MeterService` asks for `IMeterRepository`; DI supplies `MeterRepository`.
3. **Each entity has its own repository interface and service interface**, so every class asks for exactly what it needs, and tests can replace any of them with a fake.
4. **Request flow is always:** Controller → `I<Entity>Service` → `I<Entity>Repository` → DbContext → PostgreSQL. Controllers never touch repositories.
5. **All wiring is in one place:** `voltsigtInfra/DependencyInjection.cs` (`AddInfrastructure()`).

---

## 3. Folder structure

```
voltsight/                                   (solution root)
├── voltsight.slnx                           solution: all 3 projects
├── docs/
│   └── Step-00-Foundation.md                this document
│
├── VoltsightCore/                           ── DOMAIN LAYER (contracts only) ──
│   ├── VoltsightCore.csproj
│   ├── Entities/                            21 classes, one per table
│   │   ├── AppUser.cs                       ├── TariffVersion.cs
│   │   ├── Governorate.cs                   ├── TariffTier.cs
│   │   ├── DistributionCompany.cs           ├── SubsidyDeduction.cs
│   │   ├── SubscriberCategory.cs            ├── OtherCharge.cs
│   │   ├── Meter.cs                         ├── ModelVersion.cs
│   │   ├── HouseholdProfile.cs              ├── BillEstimate.cs
│   │   ├── Reading.cs                       ├── BillLine.cs
│   │   ├── DailyConsumption.cs              ├── AlertRule.cs
│   │   └── WeatherDaily.cs                  ├── Alert.cs
│   │                                        ├── Notification.cs
│   │                                        ├── ApplianceReference.cs
│   │                                        └── Appliance.cs
│   ├── Constants/                           allowed values from DB CHECK constraints
│   │   ├── UserRoles.cs                     USER, ADMIN
│   │   ├── Languages.cs                     ar, en
│   │   ├── ReadingSources.cs                MANUAL, SIMULATED
│   │   ├── TariffStatuses.cs                DRAFT, ACTIVE, ARCHIVED
│   │   ├── ChargeTypes.cs                   FIXED, PERCENT
│   │   └── SubscriberCategories.cs          SUBSIDIZED, NON_SUBSIDIZED, SERVICE_METER
│   ├── Exceptions/
│   │   ├── NotFoundException.cs             → HTTP 404
│   │   ├── BusinessRuleException.cs         → HTTP 400
│   │   ├── ConflictException.cs             → HTTP 409
│   │   └── ForbiddenException.cs            → HTTP 403
│   ├── Repositories/                        REPOSITORY INTERFACES
│   │   ├── Base/
│   │   │   ├── IReadRepository.cs
│   │   │   ├── IWriteRepository.cs
│   │   │   ├── IRepository.cs               = IReadRepository + IWriteRepository
│   │   │   └── IUnitOfWork.cs
│   │   ├── IUserRepository.cs               + GetByEmailAsync, EmailExistsAsync
│   │   ├── IMeterRepository.cs              + ListByUserAsync, UserHasSubsidizedMeterAsync
│   │   └── I<Entity>Repository.cs           × 19 more
│   └── Services/                            SERVICE INTERFACES
│       ├── Base/
│       │   └── IBaseService.cs
│       ├── IUserService.cs
│       ├── IMeterService.cs
│       └── I<Entity>Service.cs              × 19 more
│
├── voltsigtInfra/                           ── INFRASTRUCTURE LAYER (implementations) ──
│   ├── voltsightInfra.csproj
│   ├── DependencyInjection.cs               AddInfrastructure(): ALL registrations
│   ├── Data/
│   │   ├── VoltSightDbContext.cs
│   │   └── Configurations/                  one EF mapping class per entity (21)
│   │       └── <Entity>Configuration.cs
│   ├── Persistence/
│   │   └── UnitOfWork.cs                    implements IUnitOfWork
│   ├── Repositories/                        REPOSITORY IMPLEMENTATIONS
│   │   ├── Base/
│   │   │   └── Repository.cs                abstract, implements IRepository<T>
│   │   ├── UserRepository.cs                implements IUserRepository
│   │   ├── MeterRepository.cs               implements IMeterRepository
│   │   └── <Entity>Repository.cs            × 19 more
│   └── Services/                            SERVICE IMPLEMENTATIONS
│       ├── Base/
│       │   └── BaseService.cs               abstract, implements IBaseService<T>
│       ├── UserService.cs                   implements IUserService
│       ├── MeterService.cs                  implements IMeterService
│       └── <Entity>Service.cs               × 19 more
│
└── voltsight/                               ── API LAYER ──
    ├── voltsight.csproj
    ├── Program.cs
    ├── appsettings.json                     connection string (no password)
    ├── Properties/launchSettings.json       opens /scalar on run
    ├── Controllers/
    │   └── HealthController.cs              GET /api/health/db
    └── Middleware/
        └── ExceptionHandlingMiddleware.cs
```

**File counts:** Core: 21 entities, 6 constants, 4 exceptions, 4 + 21 repository interfaces, 1 + 21 service interfaces. Infra: 21 configurations, 1 + 21 repositories, 1 + 21 services, DbContext, unit of work, DI.

### 3.1 Namespaces

| Folder | Namespace |
|---|---|
| `VoltsightCore/Entities` | `VoltSight.Core.Entities` |
| `VoltsightCore/Repositories` | `VoltSight.Core.Repositories` |
| `VoltsightCore/Repositories/Base` | `VoltSight.Core.Repositories.Base` |
| `VoltsightCore/Services` | `VoltSight.Core.Services` |
| `VoltsightCore/Services/Base` | `VoltSight.Core.Services.Base` |
| `voltsigtInfra/Repositories` | `VoltSight.Infrastructure.Repositories` |
| `voltsigtInfra/Repositories/Base` | `VoltSight.Infrastructure.Repositories.Base` |
| `voltsigtInfra/Services` | `VoltSight.Infrastructure.Services` |
| `voltsigtInfra/Services/Base` | `VoltSight.Infrastructure.Services.Base` |

---

## 4. Core layer in detail

### 4.1 Entities

Each entity mirrors one table from the report's logical design (Section 7.1) and the SQL schema. Properties are PascalCase in C#; EF converts them to snake_case columns automatically (`ReadingKwh` → `reading_kwh`).

| Entity | Table | Primary key | Notes |
|---|---|---|---|
| `AppUser` | `app_user` | `UserId` | The report's USER. Renamed because `user` is reserved in PostgreSQL. |
| `Governorate` | `governorate` | `GovCode` (text) | Lookup |
| `DistributionCompany` | `distribution_company` | `CompanyId` | Lookup, unique `Code` |
| `SubscriberCategory` | `subscriber_category` | `CategoryCode` (text) | `HasFixedDeduction`, `ApplyCeiling` drive the bill rules |
| `Meter` | `meter` | `MeterId` | FKs to user, company, category, governorate |
| `HouseholdProfile` | `household_profile` | `MeterId` | 1 : 1 with Meter |
| `Reading` | `reading` | `ReadingId` | **Cumulative** meter value, not a difference |
| `DailyConsumption` | `daily_consumption` | (`MeterId`, `Day`) | Composite key |
| `WeatherDaily` | `weather_daily` | (`GovCode`, `Day`) | Composite key |
| `TariffVersion` | `tariff_version` | `VersionId` | From inclusive, To exclusive |
| `TariffTier` | `tariff_tier` | `TierId` | Lower exclusive, upper inclusive, null = unlimited |
| `SubsidyDeduction` | `subsidy_deduction` | `DeductionId` | |
| `OtherCharge` | `other_charge` | `ChargeId` | FIXED = JD, PERCENT = % |
| `ModelVersion` | `model_version` | `ModelId` | Only one may be active |
| `BillEstimate` | `bill_estimate` | `BillId` | `ModelId` only when `IsProjection` |
| `BillLine` | `bill_line` | (`BillId`, `LineNo`) | Per-tier breakdown |
| `AlertRule` | `alert_rule` | `RuleId` | |
| `Alert` | `alert` | `AlertId` | |
| `Notification` | `notification` | `NotificationId` | 1 : 1 with Alert |
| `ApplianceReference` | `appliance_reference` | `RefId` | |
| `Appliance` | `appliance` | `ApplianceId` | `RefId` optional |

**Type choices**

| SQL type | C# type | Why |
|---|---|---|
| `BIGINT` identity | `long` | Matches the database |
| `NUMERIC` | `decimal` | Exact money and kWh math; `double` would cause rounding errors in bills |
| `TIMESTAMPTZ` | `DateTimeOffset` | Keeps the time zone |
| `DATE` | `DateOnly` | No fake time part |
| nullable column | `T?` | Nullable reference types are enabled |

### 4.2 Constants

The database restricts some text columns with `CHECK (... IN (...))`. The constants classes hold those exact strings, so code never has typos like `"Subsidised"`:

```csharp
if (meter.CategoryCode == SubscriberCategories.Subsidized) { ... }
```

### 4.3 Exceptions

Services throw these. The API middleware turns each one into an HTTP status, so business code never deals with HTTP.

| Exception | Status | Example use |
|---|---|---|
| `NotFoundException` | 404 | Meter id does not exist |
| `BusinessRuleException` | 400 | Second subsidized meter (FR-07) |
| `ConflictException` | 409 | Email already registered (UC-01) |
| `ForbiddenException` | 403 | User opens someone else's meter |

### 4.4 Repository interfaces: `Core/Repositories/`

**Base** (`Repositories/Base/`): the shared functions, split by responsibility (Interface Segregation Principle):

```csharp
public interface IReadRepository<T>          // queries only
{
    Task<T?> GetByIdAsync(object[] keyValues, CancellationToken ct = default);
    Task<IReadOnlyList<T>> ListAllAsync(CancellationToken ct = default);
    Task<IReadOnlyList<T>> ListAsync(Expression<Func<T,bool>> predicate, CancellationToken ct = default);
    Task<T?> FirstOrDefaultAsync(Expression<Func<T,bool>> predicate, CancellationToken ct = default);
    Task<bool> AnyAsync(Expression<Func<T,bool>> predicate, CancellationToken ct = default);
    Task<int> CountAsync(Expression<Func<T,bool>> predicate, CancellationToken ct = default);
}

public interface IWriteRepository<T>         // stage changes only
{
    Task AddAsync(T entity, CancellationToken ct = default);
    Task AddRangeAsync(IEnumerable<T> entities, CancellationToken ct = default);
    void Update(T entity);
    void Remove(T entity);
}

public interface IRepository<T> : IReadRepository<T>, IWriteRepository<T>;

public interface IUnitOfWork
{
    Task<int> SaveChangesAsync(CancellationToken ct = default);
    Task ExecuteInTransactionAsync(Func<CancellationToken, Task> work, CancellationToken ct = default);
}
```

- `GetByIdAsync` takes `object[]` so it works for composite keys too: `GetByIdAsync([meterId, day])`.
- Writes are **staged** until `IUnitOfWork.SaveChangesAsync()`, so several repositories can save together atomically.

**Entity interfaces**: one per entity, extending `IRepository<T>`. Most are empty for now and gain methods in the step that needs them:

```csharp
public interface IReadingRepository : IRepository<Reading>;
```

Two already have custom queries that Steps 1–2 need:

```csharp
public interface IUserRepository : IRepository<AppUser>
{
    Task<AppUser?> GetByEmailAsync(string email, CancellationToken ct = default);
    Task<bool> EmailExistsAsync(string email, CancellationToken ct = default);
}

public interface IMeterRepository : IRepository<Meter>
{
    Task<IReadOnlyList<Meter>> ListByUserAsync(long userId, CancellationToken ct = default);
    Task<bool> UserHasSubsidizedMeterAsync(long userId, CancellationToken ct = default); // FR-07
}
```

### 4.5 Service interfaces: `Core/Services/`

Services hold the **business logic**. Controllers call services; services call repositories.

**Base** (`Services/Base/IBaseService.cs`):

```csharp
public interface IBaseService<T> where T : class
{
    Task<T> GetByIdAsync(object[] keyValues, CancellationToken ct = default); // throws NotFoundException
    Task<IReadOnlyList<T>> GetAllAsync(CancellationToken ct = default);
    Task<T> CreateAsync(T entity, CancellationToken ct = default);
    Task UpdateAsync(T entity, CancellationToken ct = default);
    Task DeleteAsync(object[] keyValues, CancellationToken ct = default);
}
```

**Entity interfaces**: one per entity, extending `IBaseService<T>`:

```csharp
public interface IMeterService : IBaseService<Meter>;
```

`AppUser` uses the shorter names `IUserService` / `IUserRepository`.

---

## 5. Infrastructure layer in detail

### 5.1 `Data/VoltSightDbContext`

- Has a `DbSet` for all 21 entities.
- `ApplyConfigurationsFromAssembly` loads every `*Configuration` class automatically.
- `UseSnakeCaseNamingConvention()` maps `PascalCase` → `snake_case`, so columns need no manual mapping.
- **The schema is owned by `create_voltsight_schema.sql`, not by EF migrations.** EF only reads and writes; it never creates or alters tables. Your triggers, CHECK constraints and exclusion constraint stay in force.

### 5.2 `Data/Configurations/`

One class per entity (21 files), each implementing `IEntityTypeConfiguration<T>`:

| What | Example |
|---|---|
| Table name (where snake_case would differ) | `AppUser` → `app_user` |
| Primary key, including composite | `b.HasKey(x => new { x.MeterId, x.Day })` |
| Identity columns | `UseIdentityAlwaysColumn()`: matches `GENERATED ALWAYS AS IDENTITY` |
| Unique indexes | email, (company, meter number), (meter, reading time) |
| Relationships and delete rules | User → Meters cascade; Appliance → Reference set null |
| **Database triggers** | `reading`, `notification`, `bill_estimate` |

**Why declare triggers?** EF Core must know a table has triggers so it generates SQL that works with them:

| Table | Trigger | What it enforces |
|---|---|---|
| `reading` | `reading_lock_meter`, `reading_check_sequence` | No decreasing reading unless `is_replacement` (FR-10) |
| `notification` | `notification_check_owner` | Recipient must own the meter |
| `bill_estimate` | `forecast_budget_check` | Demo budget alert (if that script was run) |

### 5.3 Repository implementations: `Infra/Repositories/`

**Base** (`Repositories/Base/Repository.cs`): an **abstract** class implementing every `IRepository<T>` function once with EF Core.
- List methods use `AsNoTracking()`: faster for read-only data.
- `FirstOrDefaultAsync` **does** track, so you can load an entity, change it, and save.

**Entity repositories** inherit the base and implement their own Core interface:

```csharp
public class ReadingRepository(VoltSightDbContext db)
    : Repository<Reading>(db), IReadingRepository;

public class MeterRepository(VoltSightDbContext db) : Repository<Meter>(db), IMeterRepository
{
    public Task<bool> UserHasSubsidizedMeterAsync(long userId, CancellationToken ct = default) =>
        Set.AnyAsync(m => m.UserId == userId
                       && m.CategoryCode == SubscriberCategories.Subsidized, ct);
    // + ListByUserAsync
}
```

`UserRepository` lower-cases and trims emails before comparing, so `Ali@X.com` and `ali@x.com` count as the same account.

### 5.4 Service implementations: `Infra/Services/`

**Base** (`Services/Base/BaseService.cs`): an **abstract** class implementing `IBaseService<T>` once, using `IRepository<T>` and `IUnitOfWork`. Every method is `virtual`, so an entity service can **override** it to add rules.

**Entity services** inherit the base and implement their own Core interface. Each receives **its own typed repository**, so entity-specific queries are available:

```csharp
public class MeterService(IMeterRepository repository, IUnitOfWork unitOfWork)
    : BaseService<Meter>(repository, unitOfWork), IMeterService
{
    protected new IMeterRepository Repository { get; } = repository;
}
```

Example of adding a rule later (Step 2, FR-07):

```csharp
public override async Task<Meter> CreateAsync(Meter meter, CancellationToken ct = default)
{
    if (meter.CategoryCode == SubscriberCategories.Subsidized
        && await Repository.UserHasSubsidizedMeterAsync(meter.UserId, ct))
        throw new BusinessRuleException("You already have a subsidized meter.");
    return await base.CreateAsync(meter, ct);
}
```

### 5.5 `Persistence/UnitOfWork`

- `SaveChangesAsync`: commits everything staged by any repository in this request.
- `ExecuteInTransactionAsync`: wraps multi-step work in one database transaction. Example for later steps: save a reading **and** its bill estimate **and** its alerts, or nothing.

This works because the DbContext, repositories, services and unit of work are all **Scoped**: one shared instance per HTTP request.

### 5.6 `DependencyInjection.AddInfrastructure()`

The **only** place where interfaces are connected to implementations:

```csharp
public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration)
{
    services.AddDbContext<VoltSightDbContext>(o => o.UseNpgsql(cs).UseSnakeCaseNamingConvention());
    services.AddScoped<IUnitOfWork, UnitOfWork>();
    services.AddRepositories();   // 21 lines: IXRepository → XRepository
    services.AddServices();       // 21 lines: IXService    → XService
    return services;
}
```

It throws a clear error at startup if the connection string is missing.

---

## 6. API layer in detail

### 6.1 `Program.cs`

```csharp
builder.Services.AddControllers();
builder.Services.AddOpenApi();
builder.Services.AddInfrastructure(builder.Configuration);   // DB, repositories, services

app.UseMiddleware<ExceptionHandlingMiddleware>();            // first, catches everything
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();               // /openapi/v1.json
    app.MapScalarApiReference();    // /scalar test UI
}
app.UseHttpsRedirection();
app.MapControllers();
```

### 6.2 `ExceptionHandlingMiddleware`

Returns errors as standard **RFC 7807 ProblemDetails** JSON:

```json
{ "status": 400, "title": "Business rule violated",
  "detail": "Reading decreases without a meter replacement (meter 12)",
  "instance": "/api/readings" }
```

| Source | Status |
|---|---|
| `NotFoundException` | 404 |
| `BusinessRuleException` | 400 |
| `ConflictException` | 409 |
| `ForbiddenException` | 403 |
| PostgreSQL trigger `RAISE EXCEPTION` (SQLSTATE `P0001`) | 400, with the trigger's message |
| PostgreSQL CHECK violation (`23514`) | 400 |
| PostgreSQL unique violation (`23505`) | 409 |
| Anything else | 500, logged; details hidden from the client |

The database rules you already wrote therefore surface as clear 400 or 409 errors instead of crashes.

### 6.3 `HealthController`

`GET /api/health/db` reads the subscriber categories through `ISubscriberCategoryService`. It proves the whole chain works: controller → service → repository → DbContext → PostgreSQL.

Expected response:

```json
{ "status": "connected",
  "categories": ["NON_SUBSIDIZED","SERVICE_METER","SUBSIDIZED"],
  "hasSubsidized": true }
```

### 6.4 Configuration

`appsettings.json` contains the connection string **without a password**:

```
Host=localhost;Port=5432;Database=voltsight;Username=postgres
```

The full string with the password goes in **.NET user secrets** (stored in your Windows profile, never in the project folder or Git). `UserSecretsId` is `voltsight-api-dev`.

---

## 7. How to run

1. Make sure PostgreSQL is running and `create_voltsight_schema.sql` has been run on the `voltsight` database.
2. Store the connection string once:
   ```
   dotnet user-secrets set "ConnectionStrings:VoltSight" "Host=localhost;Port=5432;Database=voltsight;Username=postgres;Password=YOUR_PASSWORD" --project voltsight
   ```
3. Run the `voltsight` project from Visual Studio (profile **http** or **https**), or:
   ```
   dotnet run --project voltsight
   ```
4. The browser opens `http://localhost:5254/scalar`. Call **GET /api/health/db**.

---

## 8. Verification

| Check | Result |
|---|---|
| `dotnet build voltsight.slnx` | Succeeded, 0 warnings, 0 errors |
| Startup DI validation (Development validates every registration) | All 21 services, 21 repositories and the unit of work resolved |
| `GET /openapi/v1.json` | 200 |
| `GET /api/health/db` without a password | Clean ProblemDetails 500; log shows `No password has been provided`, so the EF model built and the query reached PostgreSQL |
| `GET /api/health/db` with the password | **Not run yet.** Needs your user secret (Section 7, step 2) |

---

## 9. Design decisions

| Decision | Reason |
|---|---|
| Core holds interfaces only; Infra holds all implementations | Matches the agreed structure. Core stays free of packages and technology; swapping the data layer touches Infra only. |
| Same folder names on both sides (`Repositories/`, `Services/`, `Base/`) | For any interface you know where its implementation is. |
| Map the existing schema; no EF migrations | The SQL script already has triggers, partial unique indexes and an exclusion constraint that migrations would not reproduce. One owner for the schema avoids drift. |
| Repository and service per entity + generic base | Each class depends only on what it uses. Base code is written once; entity rules are added by overriding. |
| Read and write repository interfaces separated | Read-only consumers can depend on `IReadRepository<T>` only. |
| No repository factory in the unit of work | A factory hides dependencies like a service locator. Constructor injection makes every dependency visible and replaceable in tests. |
| Text constants instead of C# enums | The database stores uppercase strings like `NON_SUBSIDIZED`; constants match them exactly with no converters. |
| `decimal` for kWh and JD | Bills must match the Section 2.5 test cases exactly (NFR-01). |

---

## 10. Known issues and notes

- The Infrastructure **folder** is spelled `voltsigtInfra` (missing "h"). It works; rename it in Visual Studio before more code depends on it if you want it fixed.
- NuGet versions use `10.*`, which picks the newest 10.x at restore time. Pin exact versions before submission so builds are reproducible.
- No authentication yet. All endpoints are open until Step 1.
- `UseHttpsRedirection` logs a warning on the **http** profile. This is harmless; use the **https** profile to avoid it.

---

## 11. Next step

**Step 1: Accounts & authentication (FR-01 to FR-05, NFR-03, NFR-04)**

| FR | Feature |
|---|---|
| FR-01 | Register: name, email, mobile, password |
| FR-02 | Privacy consent required before the account is created |
| FR-03 | Login, logout, password reset |
| FR-04 | Edit profile and language (ar / en) |
| FR-05 | Delete the account and all its data |

Planned new pieces, each an interface in Core and an implementation in Infra:

| Core interface | Infra implementation |
|---|---|
| `Services/IPasswordHasher` | `Services/BcryptPasswordHasher` |
| `Services/ITokenService` | `Services/JwtTokenService` |
| `Services/IAuthService` | `Services/AuthService` |
| `Services/IUserService` (extended) | `Services/UserService` (extended): profile, language, delete account |

Plus, in the API: `ICurrentUserService` (reads the logged-in user from the JWT), `AuthController`, `UsersController`, and request/response DTOs.
