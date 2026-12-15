# VoltSight Backend — Step 2: Meters & Household Profile

| Item              | Value                                                                                                             |
| ----------------- | ----------------------------------------------------------------------------------------------------------------- |
| **Step**          | 2 of 8                                                                                                            |
| **Requirements**  | FR-06, FR-07, FR-08, UC-03                                                                                        |
| **Status**        | Done. Tested against a real PostgreSQL database: 33 of 33 Step 2 checks pass, and all 23 Step 1 checks still pass |
| **Date**          | 15 December 2026                                                                                                  |
| **Branch**        | `feature/backend-meters`                                                                                          |
| **Previous step** | [Step 1: Accounts & Authentication](Step-01-Accounts-Auth.md)                                                     |

---

## Contents

1. What this step delivers
2. Requirements coverage
3. Setup: run the reference data script
4. Endpoints
5. How the rules work
6. Error codes
7. Files added and changed
8. Decisions
9. Verification
10. How to test it yourself
11. Known limitations
12. **Line-by-line explanation**
13. Next step

---

## 1. What this step delivers

A logged-in user can now **add, view, edit and delete electricity meters** and fill in a **household profile** for each one. The app can load the **governorates, companies and categories** for its dropdowns.

Two improvements affect the whole API:

- Every expected error now has a stable **`code`** that the app can check, including the Step 1 endpoints.
- All 21 entities now use the **correct table names**. Before this fix, 19 of them pointed to plural names (`meters`) that do not exist in the database (`meter`).

---

## 2. Requirements coverage

| Req.  | Text (from the report)                                               | How it is met                                                                                                                                        | Where                                |
| ----- | -------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------ |
| FR-06 | Add, edit and delete meters (number, company, governorate, category) | 5 meter endpoints and 3 lookups                                                                                                                      | `MeterService`, `LookupsController`  |
| FR-07 | Allow only one subsidized meter per user                             | Adding a second one saves it as non-subsidized with a notice; editing one to subsidized gives 409; a unique index in the database is the final guard | `MeterService.AddAsync`, `EditAsync` |
| FR-08 | Enter a household profile for each meter (occupants, area, AC)       | `GET` / `PUT …/household-profile`; also water heater and heating type                                                                                | `HouseholdProfileService`            |
| UC-03 | Manage Meters and Household Profile                                  | Main and alternative flow                                                                                                                            | Both services                        |

---

## 3. Setup: run the reference data script

`create_voltsight_schema.sql` creates the governorate and company tables but leaves them empty, and every meter needs one of each. **Everyone on the team must do this once:**

1. Open pgAdmin and connect to the `voltsight` database.
2. Open and run `backend/database/seed_reference_data.sql`.

It adds the 12 governorates and 3 companies (JEPCO, IDECO, EDCO). It is safe to run again.

---

## 4. Endpoints

All of them need a login token.

| Method | Address                                   | Success | Errors        |
| ------ | ----------------------------------------- | ------- | ------------- |
| GET    | `/api/lookups/governorates`               | 200     | —             |
| GET    | `/api/lookups/companies`                  | 200     | —             |
| GET    | `/api/lookups/categories`                 | 200     | —             |
| GET    | `/api/meters`                             | 200     | —             |
| GET    | `/api/meters/{meterId}`                   | 200     | 404           |
| POST   | `/api/meters`                             | 201     | 400, 409      |
| PUT    | `/api/meters/{meterId}`                   | 200     | 400, 404, 409 |
| DELETE | `/api/meters/{meterId}`                   | 204     | 404           |
| GET    | `/api/meters/{meterId}/household-profile` | 200     | 404           |
| PUT    | `/api/meters/{meterId}/household-profile` | 200     | 400, 404      |

The full JSON examples and the Dart models are in [`api/API-Contract.md`](api/API-Contract.md), sections 6, 7 and 17.

---

## 5. How the rules work

### 5.1 Add a meter (UC-03)

```
POST /api/meters
  → [ApiController] checks the fields ................ wrong → 400 with "errors"
  → MetersController → IMeterService.AddAsync(my user id, request)
      company, governorate and category exist? ....... no → 400 INVALID_REFERENCE
      number free in this company? ................... no → 409 METER_NUMBER_TAKEN
      subsidized, and I already have one? ............ yes → save as NON_SUBSIDIZED + notice
      save
  ← 201 { meter, categoryAdjusted, notice }
```

### 5.2 One subsidized meter (FR-07)

| Situation                                                    | Result                                                                 |
| ------------------------------------------------------------ | ---------------------------------------------------------------------- |
| First subsidized meter                                       | Saved as subsidized                                                    |
| **Add** a second subsidized meter                            | Saved as non-subsidized, with a notice                                 |
| **Edit** another meter to subsidized                         | 409 `SUBSIDIZED_METER_EXISTS`, nothing changes                         |
| Edit the subsidized meter itself                             | Allowed                                                                |
| Delete the subsidized meter, then edit another to subsidized | Allowed                                                                |
| Two subsidized meters added at the same moment               | The database index refuses the second: 409, and the app sends it again |

### 5.3 Only my meters

The user id always comes from the login token, never from the request. `GetByUserAsync` searches by user id **and** meter id, so someone else's meter gives the same 404 as a meter that does not exist. Later steps (readings, bills, alerts) will reuse `IMeterService.GetOwnedAsync`.

### 5.4 Delete a meter

The database removes the meter's profile, readings, daily consumption, bills, alert rules, alerts, notifications and appliances through `ON DELETE CASCADE`.

---

## 6. Error codes

```json
{
  "title": "Conflict",
  "status": 409,
  "detail": "This meter number is already registered for this company.",
  "instance": "/api/meters",
  "code": "METER_NUMBER_TAKEN"
}
```

| Code                          | Status    | When                                                               |
| ----------------------------- | --------- | ------------------------------------------------------------------ |
| `METER_NOT_FOUND`             | 404       | The meter does not exist or is not mine                            |
| `HOUSEHOLD_PROFILE_NOT_FOUND` | 404       | The profile is not filled in yet                                   |
| `METER_NUMBER_TAKEN`          | 409       | Number already used in that company                                |
| `SUBSIDIZED_METER_EXISTS`     | 409       | Second subsidized meter                                            |
| `INVALID_REFERENCE`           | 400 / 409 | Unknown company, governorate or category / the account was deleted |
| `NOT_FOUND`                   | 404       | Anything else that is missing                                      |

Added to Step 1: `CONSENT_REQUIRED`, `EMAIL_TAKEN`, `INVALID_CREDENTIALS`, `ACCOUNT_DISABLED`, `INVALID_RESET_CODE`, `WRONG_PASSWORD`. Their status codes and messages did not change.

---

## 7. Files added and changed

**Added**

| Layer    | Files                                                                                                                                      |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| Database | `database/seed_reference_data.sql`                                                                                                         |
| Core     | `Exceptions/AppException`, `Constants/ErrorCodes`, `WaterHeaterTypes`, `HeatingTypes`, `DTOs/Lookups/` (3 files), `DTOs/Meters/` (7 files) |
| Infra    | `Mappings/LookupMappings`, `MeterMappings`, `HouseholdProfileMappings`                                                                     |
| API      | `Controllers/LookupsController`, `MetersController`, `HouseholdProfilesController`, `Middleware/DatabaseErrors`                            |

**Changed**

| Layer | Files                                                          | Change                |
| ----- | -------------------------------------------------------------- | --------------------- |
| Core  | 5 exceptions                                                   | Can carry a code      |
| Core  | `IMeterRepository`, `IReadingRepository`                       | New queries           |
| Core  | 5 service interfaces (3 lookups, meter, household profile)     | New operations        |
| Infra | `MeterRepository`, `ReadingRepository` and the same 5 services | Implement them        |
| Infra | `AuthService`, `UserService`                                   | Send codes            |
| Infra | 19 entity configurations                                       | Correct table names   |
| API   | `ExceptionHandlingMiddleware`                                  | Adds `code` to errors |

No new NuGet packages, and no change in `DependencyInjection.cs`: these services were already registered in Step 0.

---

## 8. Decisions

| Decision                                         | Why                                                                                               |
| ------------------------------------------------ | ------------------------------------------------------------------------------------------------- |
| Add changes the category, edit refuses           | UC-03 says so for adding. Changing an existing meter silently would confuse the user.             |
| Meter number is unique per **company**           | Two companies can use the same number. Matches the database.                                      |
| Someone else's meter → 404, not 403              | 403 would reveal that the meter exists.                                                           |
| `isSimulated` cannot be edited                   | It would mix real and generated readings.                                                         |
| Service first, database as the final guard       | The service gives clear messages; the database is correct even when two requests arrive together. |
| Category `description` removed from the contract | There is no such column in the database.                                                          |

---

## 9. Verification

| Check                                                                          | Result                        |
| ------------------------------------------------------------------------------ | ----------------------------- |
| Build                                                                          | 0 warnings, 0 errors          |
| All 21 entities compared with the real database (tables, columns, nullability) | All match, all can be queried |
| Step 2 test through the running API, with PostgreSQL                           | **32 of 32**                  |
| Two subsidized meters at the same moment (forced with an open transaction)     | **1 of 1**                    |
| Step 1 test repeated                                                           | **23 of 23**                  |
| Unexpected (500) errors during the tests                                       | 0                             |

The Step 2 test covers the error codes, the lookups, adding, editing and deleting, FR-07, unknown references, invalid fields, a second user trying to open, change and delete the first user's data, the household profile, cascade delete, requests sent at the same moment, and the token of a deleted account.

---

## 10. How to test it yourself

1. Run the reference data script (Section 3).
2. `dotnet run --project voltsight`, then open `http://localhost:5254/scalar`.
3. Register or log in, copy the `accessToken`, and paste it under **Authentication → Bearer**.
4. `GET /api/lookups/companies`: you see 3 companies.
5. `POST /api/meters`:

   ```json
   { "meterNumber": "JE-1001", "companyId": 1, "govCode": "AM", "categoryCode": "SUBSIDIZED", "nickname": "Home" }
   ```

   → 201, `categoryAdjusted: false`.
6. Send it again with `"meterNumber": "JE-1002"` → 201, `categoryAdjusted: true`, with a notice (FR-07).
7. `PUT /api/meters/{meterId}/household-profile`:

   ```json
   { "occupants": 5, "areaM2": 140, "hasAc": true, "waterHeaterType": "SOLAR", "heatingType": "GAS" }
   ```

   → 200.
8. `GET /api/meters`: both meters, and the first one has `hasHouseholdProfile: true`.

---

## 11. Known limitations

- The API does not check that the company serves the chosen governorate, because the report and the database do not define this.
- It cannot check that a meter number really exists at the company, or that the user really qualifies for the subsidy.
- `notice` is in English. The app shows its own Arabic text when `categoryAdjusted` is `true`.
- `lastReading` is always null until Step 3 adds readings.
- The tests were run with scripts that are not part of the repository. There is no automated test project yet.

---

## 12. Line-by-line explanation

The code is shown exactly as it is in the repository. Files that only repeat a pattern are explained once, with a note naming the others. Lines with only brackets are not listed.

### `database/seed_reference_data.sql`

Fills the two tables that `create_voltsight_schema.sql` creates but leaves empty. Run once in pgAdmin.

```sql
 1  -- VoltSight reference data: governorates and electricity distribution companies.
 2  -- Run once in the voltsight database, AFTER create_voltsight_schema.sql.
 3  -- Safe to run again: rows that already exist are left unchanged.
 4  -- Every meter needs a governorate and a company, so no meter can be added without this data.
 5  BEGIN;
 6
 7  -- The 12 governorates of Jordan. Codes are the ISO 3166-2:JO codes without the "JO-" prefix.
 8  INSERT INTO public.governorate (gov_code, name_en, name_ar)
 9  VALUES
10      ('AM', 'Amman',   'عمّان'),
11      ('IR', 'Irbid',   'إربد'),
12      ('AZ', 'Zarqa',   'الزرقاء'),
13      ('BA', 'Balqa',   'البلقاء'),
14      ('MD', 'Madaba',  'مادبا'),
15      ('MA', 'Mafraq',  'المفرق'),
16      ('JA', 'Jerash',  'جرش'),
17      ('AJ', 'Ajloun',  'عجلون'),
18      ('KA', 'Karak',   'الكرك'),
19      ('AT', 'Tafilah', 'الطفيلة'),
20      ('MN', 'Ma''an',  'معان'),
21      ('AQ', 'Aqaba',   'العقبة')
22  ON CONFLICT DO NOTHING;
23
24  -- The 3 distribution companies. WHERE NOT EXISTS (not ON CONFLICT) so running
25  -- the script again does not use up company_id values.
26  INSERT INTO public.distribution_company (code, name)
27  SELECT v.code, v.name
28  FROM (VALUES
29      (1, 'JEPCO', 'Jordan Electric Power Company'),
30      (2, 'IDECO', 'Irbid District Electricity Company'),
31      (3, 'EDCO',  'Electricity Distribution Company')
32  ) AS v(sort_order, code, name)
33  WHERE NOT EXISTS (SELECT 1 FROM public.distribution_company c WHERE c.code = v.code)
34  ORDER BY v.sort_order;
35
36  COMMIT;
```

| Line(s) | Explanation                                                                                                                                    |
| ------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| 1–4     | Comment lines: what the script does, when to run it, and why it is needed.                                                                     |
| 5       | Starts a transaction: either all rows are saved or none.                                                                                       |
| 7       | Where the codes come from: the international standard for regions (ISO 3166-2:JO).                                                             |
| 8       | Adds rows to `governorate`, naming the 3 columns.                                                                                              |
| 9       | The list of rows follows.                                                                                                                      |
| 10–19   | One row per governorate: code, English name, Arabic name.                                                                                      |
| 20      | `Ma''an`: inside SQL text, an apostrophe is written twice.                                                                                     |
| 21      | The last row.                                                                                                                                  |
| 22      | If a governorate already exists, skip it. This makes the script safe to run again.                                                             |
| 24–25   | Why companies use a different technique: `company_id` is generated automatically, and a skipped `ON CONFLICT` row would still use up a number. |
| 26      | `company_id` is not listed because PostgreSQL generates it.                                                                                    |
| 27      | Takes the values from the small list below instead of plain `VALUES`, so rows can be filtered.                                                 |
| 28      | A temporary list of 3 rows.                                                                                                                    |
| 29–31   | Sort order, short code, full name.                                                                                                             |
| 32      | Names the list `v` and its columns.                                                                                                            |
| 33      | Keeps only companies whose code is not in the table yet.                                                                                       |
| 34      | Inserts in this order, so JEPCO gets id 1, IDECO 2 and EDCO 3 in a new database.                                                               |
| 36      | Saves everything.                                                                                                                              |

### `VoltsightCore/Exceptions/AppException.cs`

New base class of the 5 exceptions, so every expected error can carry a code.

```csharp
 1  namespace VoltSight.Core.Exceptions;
 2
 3  /// <summary>
 4  /// Base of every expected error. <see cref="Code"/> is a stable text the app can check
 5  /// (see Constants/ErrorCodes), while the message can be reworded at any time.
 6  /// </summary>
 7  public abstract class AppException(string message, string? code) : Exception(message)
 8  {
 9      public string? Code { get; } = code;
10  }
```

| Line(s) | Explanation                                                                                               |
| ------- | --------------------------------------------------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.Exceptions`.                                             |
| 3–6     | Documentation comment.                                                                                    |
| 7       | `abstract`: never thrown itself, only through its 5 children. `(message)` goes to .NET's own `Exception`. |
| 9       | Read-only. `?` = may be missing: not every error needs a code.                                            |

### `VoltsightCore/Exceptions/NotFoundException.cs`

Now inherits `AppException`. `BusinessRuleException`, `ConflictException`, `ForbiddenException` and `UnauthorizedException` changed in the same way, with `code = null` as the default.

```csharp
1  using VoltSight.Core.Constants;
2
3  namespace VoltSight.Core.Exceptions;
4
5  /// <summary>Maps to HTTP 404.</summary>
6  public class NotFoundException(string message, string code = ErrorCodes.NotFound) : AppException(message, code);
```

| Line(s) | Explanation                                                                |
| ------- | -------------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.Constants`.                   |
| 3       | The logical folder of this file: `VoltSight.Core.Exceptions`.              |
| 5       | Documentation comment, shown in Visual Studio and in the API docs.         |
| 6       | A code can be given (e.g. `METER_NOT_FOUND`); if not, `NOT_FOUND` is used. |

### `VoltsightCore/Constants/ErrorCodes.cs`

Every code the API can send, in one place, so no code is typed twice.

```csharp
 1  namespace VoltSight.Core.Constants;
 2
 3  /// <summary>Values of "code" in error responses. Part of the API contract: never rename one.</summary>
 4  public static class ErrorCodes
 5  {
 6      public const string NotFound = "NOT_FOUND";
 7
 8      // Step 1: accounts
 9      public const string ConsentRequired = "CONSENT_REQUIRED";
10      public const string EmailTaken = "EMAIL_TAKEN";
11      public const string InvalidCredentials = "INVALID_CREDENTIALS";
12      public const string AccountDisabled = "ACCOUNT_DISABLED";
13      public const string InvalidResetCode = "INVALID_RESET_CODE";
14      public const string WrongPassword = "WRONG_PASSWORD";
15
16      // Step 2: meters
17      public const string MeterNotFound = "METER_NOT_FOUND";
18      public const string HouseholdProfileNotFound = "HOUSEHOLD_PROFILE_NOT_FOUND";
19      public const string MeterNumberTaken = "METER_NUMBER_TAKEN";
20      public const string SubsidizedMeterExists = "SUBSIDIZED_METER_EXISTS";
21      public const string InvalidReference = "INVALID_REFERENCE";
22  }
```

| Line(s) | Explanation                                                                                          |
| ------- | ---------------------------------------------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.Constants`.                                         |
| 3       | Documentation comment, shown in Visual Studio and in the API docs.                                   |
| 4       | `static`: only holds constants.                                                                      |
| 6       | General 404: the account or item no longer exists.                                                   |
| 8       | Codes added to the existing account endpoints.                                                       |
| 9       | Register without accepting the privacy notice (FR-02).                                               |
| 10      | Register with an email that already has an account.                                                  |
| 11      | Wrong email or password. One code for both, so nobody can find out which emails exist.               |
| 12      | `is_active` is false.                                                                                |
| 13      | Reset code is wrong, expired or already used.                                                        |
| 14      | Wrong current password when changing it or deleting the account.                                     |
| 16      | Codes for this step.                                                                                 |
| 17      | The meter does not exist, or belongs to someone else.                                                |
| 18      | The meter exists, but its profile is not filled in. A separate code lets the app show an empty form. |
| 19      | The company already has this meter number.                                                           |
| 20      | FR-07: the user already has a subsidized meter.                                                      |
| 21      | The company, governorate or category sent does not exist.                                            |

### `VoltsightCore/Constants/WaterHeaterTypes.cs`

The water heater types the API accepts. The column is free text in the database, so the API is what keeps the values consistent.

```csharp
 1  namespace VoltSight.Core.Constants;
 2
 3  /// <summary>Values of household_profile.water_heater_type accepted by the API.</summary>
 4  public static class WaterHeaterTypes
 5  {
 6      public const string Electric = "ELECTRIC";
 7      public const string Solar = "SOLAR";
 8      public const string Gas = "GAS";
 9      public const string None = "NONE";
10  }
```

| Line(s) | Explanation                                                           |
| ------- | --------------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.Constants`.          |
| 3       | Documentation comment, shown in Visual Studio and in the API docs.    |
| 4       | Constants only.                                                       |
| 6       | Electricity: matters most for consumption.                            |
| 7       | Solar heater.                                                         |
| 8       | Gas.                                                                  |
| 9       | The home has none. Different from `null`, which means “not answered”. |

### `VoltsightCore/Constants/HeatingTypes.cs`

The heating types the API accepts. The column is free text in the database, so the API is what keeps the values consistent.

```csharp
 1  namespace VoltSight.Core.Constants;
 2
 3  /// <summary>Values of household_profile.heating_type accepted by the API.</summary>
 4  public static class HeatingTypes
 5  {
 6      public const string Electric = "ELECTRIC";
 7      public const string Gas = "GAS";
 8      public const string Diesel = "DIESEL";
 9      public const string None = "NONE";
10  }
```

| Line(s) | Explanation                                                           |
| ------- | --------------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.Constants`.          |
| 3       | Documentation comment, shown in Visual Studio and in the API docs.    |
| 4       | Constants only.                                                       |
| 6       | Electricity: matters most for consumption.                            |
| 7       | Gas.                                                                  |
| 8       | Diesel.                                                               |
| 9       | The home has none. Different from `null`, which means “not answered”. |

### `VoltsightCore/DTOs/Lookups/GovernorateResponse.cs`

One row of the governorate dropdown.

```csharp
1  namespace VoltSight.Core.DTOs.Lookups;
2
3  public record GovernorateResponse(string GovCode, string NameEn, string NameAr);
```

| Line(s) | Explanation                                                                              |
| ------- | ---------------------------------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Lookups`.                          |
| 3       | A one-line immutable class. The app shows `nameAr` or `nameEn` and sends back `govCode`. |

### `VoltsightCore/DTOs/Lookups/CompanyResponse.cs`

One row of the company dropdown.

```csharp
1  namespace VoltSight.Core.DTOs.Lookups;
2
3  public record CompanyResponse(long CompanyId, string Code, string Name);
```

| Line(s) | Explanation                                                     |
| ------- | --------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Lookups`. |
| 3       | The app shows the name and sends back `companyId`.              |

### `VoltsightCore/DTOs/Lookups/CategoryResponse.cs`

One row of the category dropdown.

```csharp
1  namespace VoltSight.Core.DTOs.Lookups;
2
3  public record CategoryResponse(
4      string CategoryCode,
5      string NameEn,
6      string NameAr,
7      bool HasFixedDeduction,
8      bool ApplyCeiling);
```

| Line(s) | Explanation                                                     |
| ------- | --------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Lookups`. |
| 3       | Immutable class with the fields below.                          |
| 4       | The value the app sends back.                                   |
| 5       | English name.                                                   |
| 6       | Arabic name.                                                    |
| 7       | Whether the subsidy deduction applies (FR-14).                  |
| 8       | Whether the bill is capped at the non-subsidized price (FR-14). |

### `VoltsightCore/DTOs/Meters/MeterRequest.cs`

The fields shared by “add meter” and “edit meter”. `[ApiController]` checks the rules before the controller runs and answers 400 if one fails.

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2
 3  namespace VoltSight.Core.DTOs.Meters;
 4
 5  /// <summary>FR-06: the meter fields the user can enter and edit.</summary>
 6  public abstract class MeterRequest
 7  {
 8      /// <summary>The number printed on the meter or the bill.</summary>
 9      [Required, StringLength(50)]
10      public string MeterNumber { get; set; } = null!;
11
12      [Required, Range(typeof(long), "1", "9223372036854775807")]
13      public long CompanyId { get; set; }
14
15      [Required, StringLength(10)]
16      public string GovCode { get; set; } = null!;
17
18      [Required, StringLength(30)]
19      public string CategoryCode { get; set; } = null!;
20
21      /// <summary>Optional friendly name, e.g. "Home".</summary>
22      [StringLength(100)]
23      public string? Nickname { get; set; }
24  }
```

| Line(s) | Explanation                                                                                                          |
| ------- | -------------------------------------------------------------------------------------------------------------------- |
| 1       | The validation attributes.                                                                                           |
| 3       | The logical folder of this file: `VoltSight.Core.DTOs.Meters`.                                                       |
| 5       | Documentation comment, shown in Visual Studio and in the API docs.                                                   |
| 6       | `abstract`: only its two children are used as request bodies.                                                        |
| 8       | Documentation comment, shown in Visual Studio and in the API docs.                                                   |
| 9       | Mandatory, at most 50 characters, like the `VARCHAR(50)` column. `[Required]` also refuses text made only of spaces. |
| 10      | `= null!` tells the compiler that model binding fills it.                                                            |
| 12      | The id must be 1 or more. A missing id arrives as 0, so it is refused too.                                           |
| 13      | From `GET /api/lookups/companies`.                                                                                   |
| 15      | Same length as the database column.                                                                                  |
| 16      | From `GET /api/lookups/governorates`.                                                                                |
| 18      | Same length as the database column.                                                                                  |
| 19      | From `GET /api/lookups/categories`.                                                                                  |
| 21      | Documentation comment, shown in Visual Studio and in the API docs.                                                   |
| 22      | No `[Required]`, so the field is optional.                                                                           |
| 23      | `?` = may be null.                                                                                                   |

### `VoltsightCore/DTOs/Meters/CreateMeterRequest.cs`

Body of `POST /api/meters`.

```csharp
1  namespace VoltSight.Core.DTOs.Meters;
2
3  public class CreateMeterRequest : MeterRequest
4  {
5      /// <summary>True for a demo meter that can generate readings (FR-11). Cannot be changed later.</summary>
6      public bool IsSimulated { get; set; }
7  }
```

| Line(s) | Explanation                                                                                     |
| ------- | ----------------------------------------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Meters`.                                  |
| 3       | Inherits the 5 shared fields.                                                                   |
| 5       | Documentation comment, shown in Visual Studio and in the API docs.                              |
| 6       | Only here and not in the edit request: changing it later would mix real and generated readings. |

### `VoltsightCore/DTOs/Meters/UpdateMeterRequest.cs`

Body of `PUT /api/meters/{meterId}`.

```csharp
1  namespace VoltSight.Core.DTOs.Meters;
2
3  public class UpdateMeterRequest : MeterRequest;
```

| Line(s) | Explanation                                                    |
| ------- | -------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Meters`. |
| 3       | Exactly the shared fields, nothing more.                       |

### `VoltsightCore/DTOs/Meters/LastReadingResponse.cs`

The newest reading, shown on the meter card.

```csharp
1  namespace VoltSight.Core.DTOs.Meters;
2
3  public record LastReadingResponse(long ReadingId, decimal ReadingKwh, DateTimeOffset ReadingAt);
```

| Line(s) | Explanation                                                    |
| ------- | -------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Meters`. |
| 3       | `decimal`, not `double`, so the kWh value stays exact.         |

### `VoltsightCore/DTOs/Meters/MeterResponse.cs`

What the app receives for a meter.

```csharp
 1  using VoltSight.Core.DTOs.Lookups;
 2
 3  namespace VoltSight.Core.DTOs.Meters;
 4
 5  /// <summary>A meter as shown to its owner. LastReading is null until the first reading.</summary>
 6  public record MeterResponse(
 7      long MeterId,
 8      string MeterNumber,
 9      string? Nickname,
10      string CategoryCode,
11      CompanyResponse Company,
12      GovernorateResponse Governorate,
13      bool IsSimulated,
14      bool HasHouseholdProfile,
15      LastReadingResponse? LastReading);
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Lookups`.        |
| 3       | The logical folder of this file: `VoltSight.Core.DTOs.Meters`.     |
| 5       | Documentation comment, shown in Visual Studio and in the API docs. |
| 6       | Immutable class with the fields below.                             |
| 7       | Used in all `/api/meters/{meterId}/…` addresses.                   |
| 8       | Number printed on the meter.                                       |
| 9       | Null when not set.                                                 |
| 10      | Decides which tariff applies.                                      |
| 11      | The whole company, so the app needs no second request.             |
| 12      | Same for the governorate.                                          |
| 13      | Demo meter.                                                        |
| 14      | Lets the app show “complete your profile”.                         |
| 15      | Null until the first reading (Step 3).                             |

### `VoltsightCore/DTOs/Meters/MeterCreatedResponse.cs`

Answer to “add meter”: the meter, plus whether its category was changed (FR-07).

```csharp
1  namespace VoltSight.Core.DTOs.Meters;
2
3  /// <summary>FR-07: CategoryAdjusted is true when the meter was saved as non-subsidized; Notice explains why.</summary>
4  public record MeterCreatedResponse(MeterResponse Meter, bool CategoryAdjusted, string? Notice);
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Meters`.     |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | `Notice` is null when nothing was changed.                         |

### `VoltsightCore/DTOs/Meters/HouseholdProfileDto.cs`

Body and answer of the household profile endpoints (FR-08).

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  using VoltSight.Core.Constants;
 3
 4  namespace VoltSight.Core.DTOs.Meters;
 5
 6  /// <summary>FR-08: the home behind a meter. Every field is optional. Used for both the request and the response.</summary>
 7  public class HouseholdProfileDto
 8  {
 9      /// <summary>People living in the home.</summary>
10      [Range(1, int.MaxValue)]
11      public int? Occupants { get; set; }
12
13      /// <summary>Home area in square metres, saved with 2 decimals.</summary>
14      [Range(typeof(decimal), "0.01", "99999999.99", ParseLimitsInInvariantCulture = true)]
15      public decimal? AreaM2 { get; set; }
16
17      public bool? HasAc { get; set; }
18
19      [AllowedValues(null, WaterHeaterTypes.Electric, WaterHeaterTypes.Solar, WaterHeaterTypes.Gas, WaterHeaterTypes.None,
20          ErrorMessage = "WaterHeaterType must be ELECTRIC, SOLAR, GAS or NONE.")]
21      public string? WaterHeaterType { get; set; }
22
23      [AllowedValues(null, HeatingTypes.Electric, HeatingTypes.Gas, HeatingTypes.Diesel, HeatingTypes.None,
24          ErrorMessage = "HeatingType must be ELECTRIC, GAS, DIESEL or NONE.")]
25      public string? HeatingType { get; set; }
26  }
```

| Line(s) | Explanation                                                                                                                                                          |
| ------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1       | The validation attributes.                                                                                                                                           |
| 2       | Gives access to the types in `VoltSight.Core.Constants`.                                                                                                             |
| 4       | The logical folder of this file: `VoltSight.Core.DTOs.Meters`.                                                                                                       |
| 6       | Documentation comment, shown in Visual Studio and in the API docs.                                                                                                   |
| 7       | All properties are nullable because every question is optional.                                                                                                      |
| 9       | Documentation comment, shown in Visual Studio and in the API docs.                                                                                                   |
| 10      | At least 1 person if answered. A null value is not checked.                                                                                                          |
| 11      | Whole number.                                                                                                                                                        |
| 13      | Documentation comment, shown in Visual Studio and in the API docs.                                                                                                   |
| 14      | From 0.01 to the largest value `NUMERIC(10,2)` can store. `ParseLimitsInInvariantCulture` reads `0.01` with a dot on every computer, whatever its regional settings. |
| 15      | Exact decimal number.                                                                                                                                                |
| 17      | Yes, no, or not answered.                                                                                                                                            |
| 19      | Only these values, or null.                                                                                                                                          |
| 20      | Message shown when the value is not allowed.                                                                                                                         |
| 21      | Text in the database.                                                                                                                                                |
| 23      | Same for heating.                                                                                                                                                    |
| 24      | Message shown when the value is not allowed.                                                                                                                         |
| 25      | Text in the database.                                                                                                                                                |

### `VoltsightCore/Repositories/IMeterRepository.cs`

Meter queries that the shared repository does not have.

```csharp
 1  using VoltSight.Core.Entities;
 2  using VoltSight.Core.Repositories.Base;
 3
 4  namespace VoltSight.Core.Repositories;
 5
 6  /// <summary>Data access for <see cref="Meter"/>. Company, governorate and household profile are loaded with it.</summary>
 7  public interface IMeterRepository : IRepository<Meter>
 8  {
 9      Task<IReadOnlyList<Meter>> ListByUserAsync(long userId, CancellationToken ct = default);
10
11      /// <summary>The meter, or null if it does not exist or belongs to someone else.</summary>
12      Task<Meter?> GetByUserAsync(long userId, long meterId, CancellationToken ct = default);
13
14      Task<bool> UserHasSubsidizedMeterAsync(long userId, CancellationToken ct = default);
15
16      /// <summary>True if the company already has this meter number on a meter other than <paramref name="exceptMeterId"/>.</summary>
17      Task<bool> NumberExistsAsync(long companyId, string meterNumber, long? exceptMeterId = null, CancellationToken ct = default);
18  }
```

| Line(s) | Explanation                                                                     |
| ------- | ------------------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.Entities`.                         |
| 2       | Gives access to the types in `VoltSight.Core.Repositories.Base`.                |
| 4       | The logical folder of this file: `VoltSight.Core.Repositories`.                 |
| 6       | Documentation comment, shown in Visual Studio and in the API docs.              |
| 7       | Also has everything in `IRepository<Meter>` (get, add, update, remove…).        |
| 9       | All meters of one user.                                                         |
| 11      | Documentation comment, shown in Visual Studio and in the API docs.              |
| 12      | Takes the user id **and** the meter id. This one method is the ownership check. |
| 14      | For FR-07.                                                                      |
| 16      | Documentation comment, shown in Visual Studio and in the API docs.              |
| 17      | `exceptMeterId`: when editing, a meter must not conflict with itself.           |

### `VoltsightCore/Repositories/IReadingRepository.cs`

One query is added to the reading repository.

```csharp
 1  using VoltSight.Core.Entities;
 2  using VoltSight.Core.Repositories.Base;
 3
 4  namespace VoltSight.Core.Repositories;
 5
 6  /// <summary>Data access for <see cref="Reading"/>.</summary>
 7  public interface IReadingRepository : IRepository<Reading>
 8  {
 9      /// <summary>The newest reading of each meter, by meter id. Meters without readings are left out.</summary>
10      Task<IReadOnlyDictionary<long, Reading>> GetLatestByMetersAsync(IReadOnlyCollection<long> meterIds, CancellationToken ct = default);
11  }
```

| Line(s) | Explanation                                                                              |
| ------- | ---------------------------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.Entities`.                                  |
| 2       | Gives access to the types in `VoltSight.Core.Repositories.Base`.                         |
| 4       | The logical folder of this file: `VoltSight.Core.Repositories`.                          |
| 6       | Documentation comment, shown in Visual Studio and in the API docs.                       |
| 7       | Keeps the shared operations.                                                             |
| 9       | Documentation comment, shown in Visual Studio and in the API docs.                       |
| 10      | Takes many meter ids at once, so a list of meters needs one query and not one per meter. |

### `VoltsightCore/Services/IGovernorateService.cs`

One method is added. `IDistributionCompanyService` and `ISubscriberCategoryService` have the same method with their own response type.

```csharp
 1  using VoltSight.Core.DTOs.Lookups;
 2  using VoltSight.Core.Entities;
 3  using VoltSight.Core.Services.Base;
 4
 5  namespace VoltSight.Core.Services;
 6
 7  /// <summary>Business operations for <see cref="Governorate"/>.</summary>
 8  public interface IGovernorateService : IBaseService<Governorate>
 9  {
10      /// <summary>The governorate dropdown, sorted by English name.</summary>
11      Task<IReadOnlyList<GovernorateResponse>> ListForLookupAsync(CancellationToken ct = default);
12  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Lookups`.        |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.            |
| 3       | Gives access to the types in `VoltSight.Core.Services.Base`.       |
| 5       | The logical folder of this file: `VoltSight.Core.Services`.        |
| 7       | Documentation comment, shown in Visual Studio and in the API docs. |
| 8       | Keeps the shared operations.                                       |
| 10      | Documentation comment, shown in Visual Studio and in the API docs. |
| 11      | Returns DTOs ready for the app.                                    |

### `VoltsightCore/Services/IMeterService.cs`

What the API can do with meters. The controller knows only this interface.

```csharp
 1  using VoltSight.Core.DTOs.Meters;
 2  using VoltSight.Core.Entities;
 3  using VoltSight.Core.Services.Base;
 4
 5  namespace VoltSight.Core.Services;
 6
 7  /// <summary>
 8  /// FR-06, FR-07 and UC-03: the user's own meters. Every method takes the user id and throws
 9  /// NotFoundException for a meter that belongs to someone else, as if it did not exist.
10  /// </summary>
11  public interface IMeterService : IBaseService<Meter>
12  {
13      Task<IReadOnlyList<MeterResponse>> ListAsync(long userId, CancellationToken ct = default);
14      Task<MeterResponse> GetAsync(long userId, long meterId, CancellationToken ct = default);
15
16      /// <summary>FR-07: a second subsidized meter is saved as non-subsidized, and the response says so.</summary>
17      Task<MeterCreatedResponse> AddAsync(long userId, CreateMeterRequest request, CancellationToken ct = default);
18
19      /// <summary>FR-07: unlike adding, changing a second meter to subsidized is refused (ConflictException).</summary>
20      Task<MeterResponse> EditAsync(long userId, long meterId, UpdateMeterRequest request, CancellationToken ct = default);
21
22      /// <summary>Deletes the meter with its readings, bills, alerts and appliances.</summary>
23      Task RemoveAsync(long userId, long meterId, CancellationToken ct = default);
24
25      /// <summary>The meter entity if this user owns it; used by every feature that works on a meter.</summary>
26      Task<Meter> GetOwnedAsync(long userId, long meterId, CancellationToken ct = default);
27  }
```

| Line(s) | Explanation                                                                                 |
| ------- | ------------------------------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Meters`.                                  |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.                                     |
| 3       | Gives access to the types in `VoltSight.Core.Services.Base`.                                |
| 5       | The logical folder of this file: `VoltSight.Core.Services`.                                 |
| 7–10    | Documentation comment.                                                                      |
| 11      | Keeps the shared operations of `IBaseService<Meter>`.                                       |
| 13      | FR-06: my meters.                                                                           |
| 14      | FR-06: one meter.                                                                           |
| 16      | Documentation comment, shown in Visual Studio and in the API docs.                          |
| 17      | FR-06 and FR-07.                                                                            |
| 19      | Documentation comment, shown in Visual Studio and in the API docs.                          |
| 20      | FR-06 and FR-07.                                                                            |
| 22      | Documentation comment, shown in Visual Studio and in the API docs.                          |
| 23      | FR-06.                                                                                      |
| 25      | Documentation comment, shown in Visual Studio and in the API docs.                          |
| 26      | Returns the entity, for other services. Readings, bills and alerts will use the same check. |

### `VoltsightCore/Services/IHouseholdProfileService.cs`

What the API can do with a household profile.

```csharp
 1  using VoltSight.Core.DTOs.Meters;
 2  using VoltSight.Core.Entities;
 3  using VoltSight.Core.Services.Base;
 4
 5  namespace VoltSight.Core.Services;
 6
 7  /// <summary>FR-08: the household profile of one of the user's meters.</summary>
 8  public interface IHouseholdProfileService : IBaseService<HouseholdProfile>
 9  {
10      /// <summary>Throws NotFoundException when the profile has not been filled in yet.</summary>
11      Task<HouseholdProfileDto> GetAsync(long userId, long meterId, CancellationToken ct = default);
12
13      /// <summary>Creates the profile, or replaces all its fields.</summary>
14      Task<HouseholdProfileDto> SaveAsync(long userId, long meterId, HouseholdProfileDto request, CancellationToken ct = default);
15  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Meters`.         |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.            |
| 3       | Gives access to the types in `VoltSight.Core.Services.Base`.       |
| 5       | The logical folder of this file: `VoltSight.Core.Services`.        |
| 7       | Documentation comment, shown in Visual Studio and in the API docs. |
| 8       | Keeps the shared operations.                                       |
| 10      | Documentation comment, shown in Visual Studio and in the API docs. |
| 11      | View.                                                              |
| 13      | Documentation comment, shown in Visual Studio and in the API docs. |
| 14      | One method for create and replace, because the app has one form.   |

### `voltsigtInfra/Mappings/LookupMappings.cs`

Converts the 3 lookup entities to responses.

```csharp
 1  using VoltSight.Core.DTOs.Lookups;
 2  using VoltSight.Core.Entities;
 3
 4  namespace VoltSight.Infrastructure.Mappings;
 5
 6  /// <summary>Converts the lookup entities to response DTOs.</summary>
 7  public static class LookupMappings
 8  {
 9      public static GovernorateResponse ToResponse(this Governorate g) => new(g.GovCode, g.NameEn, g.NameAr);
10
11      public static CompanyResponse ToResponse(this DistributionCompany c) => new(c.CompanyId, c.Code, c.Name);
12
13      public static CategoryResponse ToResponse(this SubscriberCategory c) =>
14          new(c.CategoryCode, c.NameEn, c.NameAr, c.HasFixedDeduction, c.ApplyCeiling);
15  }
```

| Line(s) | Explanation                                                           |
| ------- | --------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Lookups`.           |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.               |
| 4       | The logical folder of this file: `VoltSight.Infrastructure.Mappings`. |
| 6       | Documentation comment, shown in Visual Studio and in the API docs.    |
| 7       | Extension methods must be in a static class.                          |
| 9       | `this` makes it callable as `governorate.ToResponse()`.               |
| 11      | Same for companies.                                                   |
| 13      | Same for categories.                                                  |
| 14      | Copies the 5 fields.                                                  |

### `voltsigtInfra/Mappings/MeterMappings.cs`

Converts a meter to its response.

```csharp
 1  using VoltSight.Core.DTOs.Meters;
 2  using VoltSight.Core.Entities;
 3
 4  namespace VoltSight.Infrastructure.Mappings;
 5
 6  /// <summary>Converts meters to response DTOs. Company and Governorate must be loaded.</summary>
 7  public static class MeterMappings
 8  {
 9      public static MeterResponse ToResponse(this Meter m, Reading? lastReading) => new(
10          m.MeterId,
11          m.MeterNumber,
12          m.Nickname,
13          m.CategoryCode,
14          m.Company.ToResponse(),
15          m.Governorate.ToResponse(),
16          m.IsSimulated,
17          m.HouseholdProfile is not null,
18          lastReading is null ? null : new LastReadingResponse(lastReading.ReadingId, lastReading.ReadingKwh, lastReading.ReadingAt));
19  }
```

| Line(s) | Explanation                                                           |
| ------- | --------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Meters`.            |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.               |
| 4       | The logical folder of this file: `VoltSight.Infrastructure.Mappings`. |
| 6       | Documentation comment, shown in Visual Studio and in the API docs.    |
| 7       | Holds extension methods.                                              |
| 9       | The newest reading is passed in because it comes from another table.  |
| 10–13   | Copied.                                                               |
| 14      | Uses the company mapping.                                             |
| 15      | Uses the governorate mapping.                                         |
| 16      | Copied.                                                               |
| 17      | True if a profile row exists.                                         |
| 18      | Null stays null; otherwise the 3 fields are copied.                   |

### `voltsigtInfra/Mappings/HouseholdProfileMappings.cs`

Converts a profile entity to its DTO.

```csharp
 1  using VoltSight.Core.DTOs.Meters;
 2  using VoltSight.Core.Entities;
 3
 4  namespace VoltSight.Infrastructure.Mappings;
 5
 6  public static class HouseholdProfileMappings
 7  {
 8      public static HouseholdProfileDto ToDto(this HouseholdProfile p) => new()
 9      {
10          Occupants = p.Occupants,
11          AreaM2 = p.AreaM2,
12          HasAc = p.HasAc,
13          WaterHeaterType = p.WaterHeaterType,
14          HeatingType = p.HeatingType,
15      };
16  }
```

| Line(s) | Explanation                                                           |
| ------- | --------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Meters`.            |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.               |
| 4       | The logical folder of this file: `VoltSight.Infrastructure.Mappings`. |
| 6       | Holds the extension method.                                           |
| 8       | Creates a new DTO with the values below.                              |
| 10–14   | Copied.                                                               |

### `voltsigtInfra/Data/Configurations/MeterConfiguration.cs`

How the `Meter` class maps to its table. **Changed line:** `ToTable("meter")`. All 21 configurations now set their table name; before, EF Core looked for plural names that do not exist.

```csharp
 1  using Microsoft.EntityFrameworkCore;
 2  using Microsoft.EntityFrameworkCore.Metadata.Builders;
 3  using VoltSight.Core.Entities;
 4
 5  namespace VoltSight.Infrastructure.Data.Configurations;
 6
 7  public class MeterConfiguration : IEntityTypeConfiguration<Meter>
 8  {
 9      public void Configure(EntityTypeBuilder<Meter> b)
10      {
11          b.ToTable("meter");
12          b.HasKey(x => x.MeterId);
13          b.Property(x => x.MeterId).UseIdentityAlwaysColumn();
14          b.HasIndex(x => new { x.CompanyId, x.MeterNumber }).IsUnique();
15          b.HasOne(x => x.User).WithMany(u => u.Meters).HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Cascade);
16          b.HasOne(x => x.Company).WithMany().HasForeignKey(x => x.CompanyId);
17          b.HasOne(x => x.Category).WithMany().HasForeignKey(x => x.CategoryCode);
18          b.HasOne(x => x.Governorate).WithMany().HasForeignKey(x => x.GovCode);
19      }
20  }
```

| Line(s) | Explanation                                                                      |
| ------- | -------------------------------------------------------------------------------- |
| 1       | Gives access to the types in `Microsoft.EntityFrameworkCore`.                    |
| 2       | Gives access to the types in `Microsoft.EntityFrameworkCore.Metadata.Builders`.  |
| 3       | Gives access to the types in `VoltSight.Core.Entities`.                          |
| 5       | The logical folder of this file: `VoltSight.Infrastructure.Data.Configurations`. |
| 7       | EF Core finds this class automatically.                                          |
| 9       | Called once at startup.                                                          |
| 11      | The real table name.                                                             |
| 12      | Primary key.                                                                     |
| 13      | The database generates the id.                                                   |
| 14      | A meter number is unique within its company.                                     |
| 15      | Each meter has one user; deleting the user deletes the meter.                    |
| 16      | Foreign key to the company.                                                      |
| 17      | Foreign key to the category.                                                     |
| 18      | Foreign key to the governorate.                                                  |

### `voltsigtInfra/Repositories/MeterRepository.cs`

The meter queries, written with EF Core.

```csharp
 1  using Microsoft.EntityFrameworkCore;
 2  using VoltSight.Core.Constants;
 3  using VoltSight.Core.Entities;
 4  using VoltSight.Core.Repositories;
 5  using VoltSight.Infrastructure.Data;
 6  using VoltSight.Infrastructure.Repositories.Base;
 7
 8  namespace VoltSight.Infrastructure.Repositories;
 9
10  public class MeterRepository(VoltSightDbContext db) : Repository<Meter>(db), IMeterRepository
11  {
12      private IQueryable<Meter> WithDetails => Set
13          .Include(m => m.Company)
14          .Include(m => m.Governorate)
15          .Include(m => m.HouseholdProfile);
16
17      public async Task<IReadOnlyList<Meter>> ListByUserAsync(long userId, CancellationToken ct = default) =>
18          await WithDetails.AsNoTracking()
19              .Where(m => m.UserId == userId)
20              .OrderBy(m => m.MeterId)
21              .ToListAsync(ct);
22
23      public Task<Meter?> GetByUserAsync(long userId, long meterId, CancellationToken ct = default) =>
24          WithDetails.FirstOrDefaultAsync(m => m.MeterId == meterId && m.UserId == userId, ct);
25
26      public Task<bool> UserHasSubsidizedMeterAsync(long userId, CancellationToken ct = default) =>
27          Set.AnyAsync(m => m.UserId == userId && m.CategoryCode == SubscriberCategories.Subsidized, ct);
28
29      public Task<bool> NumberExistsAsync(long companyId, string meterNumber, long? exceptMeterId = null, CancellationToken ct = default) =>
30          Set.AnyAsync(m => m.CompanyId == companyId && m.MeterNumber == meterNumber
31                            && (exceptMeterId == null || m.MeterId != exceptMeterId), ct);
32  }
```

| Line(s) | Explanation                                                                                          |
| ------- | ---------------------------------------------------------------------------------------------------- |
| 1       | Gives access to the types in `Microsoft.EntityFrameworkCore`.                                        |
| 2       | Gives access to the types in `VoltSight.Core.Constants`.                                             |
| 3       | Gives access to the types in `VoltSight.Core.Entities`.                                              |
| 4       | Gives access to the types in `VoltSight.Core.Repositories`.                                          |
| 5       | Gives access to the types in `VoltSight.Infrastructure.Data`.                                        |
| 6       | Gives access to the types in `VoltSight.Infrastructure.Repositories.Base`.                           |
| 8       | The logical folder of this file: `VoltSight.Infrastructure.Repositories`.                            |
| 10      | `Repository<Meter>` supplies the shared operations.                                                  |
| 12      | The starting point of both meter queries. Nothing runs until `ToListAsync` or `FirstOrDefaultAsync`. |
| 13      | Load the company in the same query (SQL `JOIN`).                                                     |
| 14      | Load the governorate.                                                                                |
| 15      | Load the profile, if there is one.                                                                   |
| 17      | My meters.                                                                                           |
| 18      | Read-only, so EF Core does not watch these objects for changes (faster).                             |
| 19      | Only this user's meters.                                                                             |
| 20      | Oldest first, always in the same order.                                                              |
| 21      | Runs the query.                                                                                      |
| 23      | No `AsNoTracking` here: edit and save need the tracked object.                                       |
| 24      | Both conditions are in the SQL, so someone else's meter is never even loaded.                        |
| 26      | FR-07 question.                                                                                      |
| 27      | Becomes SQL `EXISTS`: stops at the first match.                                                      |
| 29      | Duplicate check.                                                                                     |
| 30      | Same company and same number…                                                                        |
| 31      | …on a different meter.                                                                               |

### `voltsigtInfra/Repositories/ReadingRepository.cs`

Finds the newest reading of many meters with one query.

```csharp
 1  using Microsoft.EntityFrameworkCore;
 2  using VoltSight.Core.Entities;
 3  using VoltSight.Core.Repositories;
 4  using VoltSight.Infrastructure.Data;
 5  using VoltSight.Infrastructure.Repositories.Base;
 6
 7  namespace VoltSight.Infrastructure.Repositories;
 8
 9  public class ReadingRepository(VoltSightDbContext db) : Repository<Reading>(db), IReadingRepository
10  {
11      public async Task<IReadOnlyDictionary<long, Reading>> GetLatestByMetersAsync(IReadOnlyCollection<long> meterIds, CancellationToken ct = default) =>
12          await Set.AsNoTracking()
13              .Where(r => meterIds.Contains(r.MeterId))
14              .GroupBy(r => r.MeterId)
15              .Select(g => g.OrderByDescending(r => r.ReadingAt).First())
16              .ToDictionaryAsync(r => r.MeterId, ct);
17  }
```

| Line(s) | Explanation                                                                |
| ------- | -------------------------------------------------------------------------- |
| 1       | Gives access to the types in `Microsoft.EntityFrameworkCore`.              |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.                    |
| 3       | Gives access to the types in `VoltSight.Core.Repositories`.                |
| 4       | Gives access to the types in `VoltSight.Infrastructure.Data`.              |
| 5       | Gives access to the types in `VoltSight.Infrastructure.Repositories.Base`. |
| 7       | The logical folder of this file: `VoltSight.Infrastructure.Repositories`.  |
| 9       | Shared operations come from the base class.                                |
| 11      | Returns a dictionary: meter id → reading.                                  |
| 12      | Read-only query.                                                           |
| 13      | Only the requested meters.                                                 |
| 14      | One group per meter.                                                       |
| 15      | The newest reading of each group.                                          |
| 16      | Runs the query and indexes the result by meter id.                         |

### `voltsigtInfra/Services/GovernorateService.cs`

The governorate list. `DistributionCompanyService` sorts by id, and `SubscriberCategoryService` puts the subsidized category first; the rest is the same.

```csharp
 1  using VoltSight.Core.DTOs.Lookups;
 2  using VoltSight.Core.Entities;
 3  using VoltSight.Core.Repositories.Base;
 4  using VoltSight.Core.Repositories;
 5  using VoltSight.Core.Services;
 6  using VoltSight.Infrastructure.Mappings;
 7  using VoltSight.Infrastructure.Services.Base;
 8
 9  namespace VoltSight.Infrastructure.Services;
10
11  public class GovernorateService(IGovernorateRepository repository, IUnitOfWork unitOfWork)
12      : BaseService<Governorate>(repository, unitOfWork), IGovernorateService
13  {
14      protected new IGovernorateRepository Repository { get; } = repository;
15
16      public async Task<IReadOnlyList<GovernorateResponse>> ListForLookupAsync(CancellationToken ct = default) =>
17          (await Repository.ListAllAsync(ct))
18              .OrderBy(x => x.NameEn, StringComparer.Ordinal)
19              .Select(x => x.ToResponse())
20              .ToList();
21  }
```

| Line(s) | Explanation                                                            |
| ------- | ---------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Lookups`.            |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.                |
| 3       | Gives access to the types in `VoltSight.Core.Repositories.Base`.       |
| 4       | Gives access to the types in `VoltSight.Core.Repositories`.            |
| 5       | Gives access to the types in `VoltSight.Core.Services`.                |
| 6       | Gives access to the types in `VoltSight.Infrastructure.Mappings`.      |
| 7       | Gives access to the types in `VoltSight.Infrastructure.Services.Base`. |
| 9       | The logical folder of this file: `VoltSight.Infrastructure.Services`.  |
| 11      | Receives its repository and unit of work through dependency injection. |
| 12      | Shared operations from the base class.                                 |
| 14      | Gives the service its own repository type.                             |
| 16      | Used by `LookupsController`.                                           |
| 17      | Loads all rows (there are only 12).                                    |
| 18      | Alphabetical, the same on every computer.                              |
| 19      | Entity → DTO.                                                          |
| 20      | Builds the list.                                                       |

### `voltsigtInfra/Services/MeterService.cs`

All the meter rules: ownership, one subsidized meter, unique number, valid references.

```csharp
  1  using VoltSight.Core.Constants;
  2  using VoltSight.Core.DTOs.Meters;
  3  using VoltSight.Core.Entities;
  4  using VoltSight.Core.Exceptions;
  5  using VoltSight.Core.Repositories;
  6  using VoltSight.Core.Repositories.Base;
  7  using VoltSight.Core.Services;
  8  using VoltSight.Infrastructure.Mappings;
  9  using VoltSight.Infrastructure.Services.Base;
 10
 11  namespace VoltSight.Infrastructure.Services;
 12
 13  /// <summary>FR-06, FR-07 and UC-03: the user's own meters.</summary>
 14  public class MeterService(
 15      IMeterRepository repository,
 16      IReadingRepository readings,
 17      IDistributionCompanyRepository companies,
 18      IGovernorateRepository governorates,
 19      ISubscriberCategoryRepository categories,
 20      IUnitOfWork unitOfWork)
 21      : BaseService<Meter>(repository, unitOfWork), IMeterService
 22  {
 23      protected new IMeterRepository Repository { get; } = repository;
 24
 25      public async Task<IReadOnlyList<MeterResponse>> ListAsync(long userId, CancellationToken ct = default)
 26      {
 27          var meters = await Repository.ListByUserAsync(userId, ct);
 28          var latest = await readings.GetLatestByMetersAsync(meters.Select(m => m.MeterId).ToList(), ct);
 29          return meters.Select(m => m.ToResponse(latest.GetValueOrDefault(m.MeterId))).ToList();
 30      }
 31
 32      public async Task<MeterResponse> GetAsync(long userId, long meterId, CancellationToken ct = default) =>
 33          await ToResponseAsync(await GetOwnedAsync(userId, meterId, ct), ct);
 34
 35      public async Task<MeterCreatedResponse> AddAsync(long userId, CreateMeterRequest request, CancellationToken ct = default)
 36      {
 37          var meter = new Meter { UserId = userId, IsSimulated = request.IsSimulated };
 38          await ApplyAsync(meter, request, ct);
 39
 40          // FR-07 / UC-03 alternative flow: the second subsidized meter is saved as non-subsidized.
 41          var adjusted = meter.CategoryCode == SubscriberCategories.Subsidized
 42                         && await Repository.UserHasSubsidizedMeterAsync(userId, ct);
 43          if (adjusted)
 44              meter.CategoryCode = SubscriberCategories.NonSubsidized;
 45
 46          await Repository.AddAsync(meter, ct);
 47          await UnitOfWork.SaveChangesAsync(ct);
 48
 49          return new MeterCreatedResponse(
 50              meter.ToResponse(lastReading: null),
 51              adjusted,
 52              adjusted ? "You already have a subsidized meter. This meter was saved as non-subsidized." : null);
 53      }
 54
 55      public async Task<MeterResponse> EditAsync(long userId, long meterId, UpdateMeterRequest request, CancellationToken ct = default)
 56      {
 57          var meter = await GetOwnedAsync(userId, meterId, ct);
 58
 59          // FR-07: only checked when the meter becomes subsidized, so editing the subsidized meter itself works.
 60          if (request.CategoryCode == SubscriberCategories.Subsidized
 61              && meter.CategoryCode != SubscriberCategories.Subsidized
 62              && await Repository.UserHasSubsidizedMeterAsync(userId, ct))
 63              throw new ConflictException("You already have a subsidized meter.", ErrorCodes.SubsidizedMeterExists);
 64
 65          await ApplyAsync(meter, request, ct);
 66          await UnitOfWork.SaveChangesAsync(ct);
 67          return await ToResponseAsync(meter, ct);
 68      }
 69
 70      public async Task RemoveAsync(long userId, long meterId, CancellationToken ct = default)
 71      {
 72          // ON DELETE CASCADE in the database removes everything that belongs to the meter.
 73          Repository.Remove(await GetOwnedAsync(userId, meterId, ct));
 74          await UnitOfWork.SaveChangesAsync(ct);
 75      }
 76
 77      public async Task<Meter> GetOwnedAsync(long userId, long meterId, CancellationToken ct = default) =>
 78          await Repository.GetByUserAsync(userId, meterId, ct)
 79          ?? throw new NotFoundException("The meter was not found.", ErrorCodes.MeterNotFound);
 80
 81      /// <summary>Checks the request against the database, then copies it to the meter (shared by add and edit).</summary>
 82      private async Task ApplyAsync(Meter meter, MeterRequest request, CancellationToken ct)
 83      {
 84          var company = await companies.GetByIdAsync([request.CompanyId], ct)
 85              ?? throw InvalidReference("company");
 86          var governorate = await governorates.GetByIdAsync([request.GovCode], ct)
 87              ?? throw InvalidReference("governorate");
 88          if (!await categories.AnyAsync(c => c.CategoryCode == request.CategoryCode, ct))
 89              throw InvalidReference("category");
 90
 91          var number = request.MeterNumber.Trim();
 92          if (await Repository.NumberExistsAsync(company.CompanyId, number, meter.MeterId, ct))
 93              throw new ConflictException("This meter number is already registered for this company.", ErrorCodes.MeterNumberTaken);
 94
 95          meter.MeterNumber = number;
 96          meter.CompanyId = company.CompanyId;
 97          meter.Company = company;
 98          meter.GovCode = governorate.GovCode;
 99          meter.Governorate = governorate;
100          meter.CategoryCode = request.CategoryCode;
101          meter.Nickname = string.IsNullOrWhiteSpace(request.Nickname) ? null : request.Nickname.Trim();
102      }
103
104      private static BusinessRuleException InvalidReference(string field) =>
105          new($"The selected {field} does not exist.", ErrorCodes.InvalidReference);
106
107      private async Task<MeterResponse> ToResponseAsync(Meter meter, CancellationToken ct) =>
108          meter.ToResponse((await readings.GetLatestByMetersAsync([meter.MeterId], ct)).GetValueOrDefault(meter.MeterId));
109  }
```

| Line(s) | Explanation                                                                                                                   |
| ------- | ----------------------------------------------------------------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.Constants`.                                                                      |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Meters`.                                                                    |
| 3       | Gives access to the types in `VoltSight.Core.Entities`.                                                                       |
| 4       | Gives access to the types in `VoltSight.Core.Exceptions`.                                                                     |
| 5       | Gives access to the types in `VoltSight.Core.Repositories`.                                                                   |
| 6       | Gives access to the types in `VoltSight.Core.Repositories.Base`.                                                              |
| 7       | Gives access to the types in `VoltSight.Core.Services`.                                                                       |
| 8       | Gives access to the types in `VoltSight.Infrastructure.Mappings`.                                                             |
| 9       | Gives access to the types in `VoltSight.Infrastructure.Services.Base`.                                                        |
| 11      | The logical folder of this file: `VoltSight.Infrastructure.Services`.                                                         |
| 13      | Documentation comment, shown in Visual Studio and in the API docs.                                                            |
| 14      | Everything it needs arrives through the constructor, always as an interface.                                                  |
| 15      | Meters.                                                                                                                       |
| 16      | For `lastReading`.                                                                                                            |
| 17      | To check the company.                                                                                                         |
| 18      | To check the governorate.                                                                                                     |
| 19      | To check the category.                                                                                                        |
| 20      | Saves the changes.                                                                                                            |
| 21      | Shared operations.                                                                                                            |
| 23      | Gives the service the meter-specific queries.                                                                                 |
| 25      | **List my meters.**                                                                                                           |
| 27      | Query 1: the meters.                                                                                                          |
| 28      | Query 2: their newest readings. Always 2 queries, however many meters there are.                                              |
| 29      | Joins both. `GetValueOrDefault` gives null for a meter without readings.                                                      |
| 32      | **One meter.**                                                                                                                |
| 33      | Checks ownership, then converts.                                                                                              |
| 35      | **Add a meter.**                                                                                                              |
| 37      | The owner is the logged-in user. The user id never comes from the request body, so nobody can add a meter to another account. |
| 38      | Checks and copies the fields.                                                                                                 |
| 40      | The rule from the report.                                                                                                     |
| 41      | True if the user asked for subsidized…                                                                                        |
| 42      | …and already has one. The second part runs only if the first is true.                                                         |
| 43      | In that case…                                                                                                                 |
| 44      | …save as non-subsidized instead of refusing.                                                                                  |
| 46      | Marks the meter as new.                                                                                                       |
| 47      | Writes it. PostgreSQL returns the new `meter_id`.                                                                             |
| 49      | The answer:                                                                                                                   |
| 50      | a new meter has no reading,                                                                                                   |
| 51      | whether the category was changed,                                                                                             |
| 52      | and the explanation for the user.                                                                                             |
| 55      | **Edit a meter.**                                                                                                             |
| 57      | 404 if it is not mine.                                                                                                        |
| 59      | Why the rule has two conditions.                                                                                              |
| 60      | The new category is subsidized…                                                                                               |
| 61      | …and it was not before…                                                                                                       |
| 62      | …and another meter already is:                                                                                                |
| 63      | refuse with 409. On edit the category is never changed silently.                                                              |
| 65      | Checks and copies the fields.                                                                                                 |
| 66      | Updates only the columns that changed.                                                                                        |
| 67      | The updated meter.                                                                                                            |
| 70      | **Delete a meter.**                                                                                                           |
| 72      | The database removes readings, bills, alerts, appliances and the profile.                                                     |
| 73      | 404 if it is not mine; otherwise mark for deletion.                                                                           |
| 74      | Deletes.                                                                                                                      |
| 77      | **The ownership check.**                                                                                                      |
| 78      | Searches by user id and meter id together.                                                                                    |
| 79      | Same 404 for “does not exist” and “not yours”, so nobody can discover other people's meters.                                  |
| 81      | Documentation comment, shown in Visual Studio and in the API docs.                                                            |
| 82      | **Shared by add and edit**, so both follow the same rules.                                                                    |
| 84      | Load the company…                                                                                                             |
| 85      | …or 400.                                                                                                                      |
| 86      | Load the governorate…                                                                                                         |
| 87      | …or 400.                                                                                                                      |
| 88      | The category must exist too.                                                                                                  |
| 89      | 400.                                                                                                                          |
| 91      | Removes spaces around the number.                                                                                             |
| 92      | Is it used by another meter of this company? A new meter has id 0, which matches nothing.                                     |
| 93      | 409.                                                                                                                          |
| 95      | Everything is valid, so copy the values.                                                                                      |
| 96      | Foreign key.                                                                                                                  |
| 97      | The object too, so the response can show its name without another query.                                                      |
| 98      | Foreign key.                                                                                                                  |
| 99      | The object too.                                                                                                               |
| 100     | Foreign key.                                                                                                                  |
| 101     | Empty text is saved as null.                                                                                                  |
| 104     | Builds the same error for the 3 fields.                                                                                       |
| 105     | E.g. “The selected company does not exist.”                                                                                   |
| 107     | Converts one meter.                                                                                                           |
| 108     | Loads its newest reading and maps both.                                                                                       |

### `voltsigtInfra/Services/HouseholdProfileService.cs`

Views and saves the household profile (FR-08).

```csharp
 1  using VoltSight.Core.Constants;
 2  using VoltSight.Core.DTOs.Meters;
 3  using VoltSight.Core.Entities;
 4  using VoltSight.Core.Exceptions;
 5  using VoltSight.Core.Repositories;
 6  using VoltSight.Core.Repositories.Base;
 7  using VoltSight.Core.Services;
 8  using VoltSight.Infrastructure.Mappings;
 9  using VoltSight.Infrastructure.Services.Base;
10
11  namespace VoltSight.Infrastructure.Services;
12
13  /// <summary>FR-08: the household profile of one of the user's meters.</summary>
14  public class HouseholdProfileService(
15      IHouseholdProfileRepository repository,
16      IMeterService meters,
17      IUnitOfWork unitOfWork)
18      : BaseService<HouseholdProfile>(repository, unitOfWork), IHouseholdProfileService
19  {
20      protected new IHouseholdProfileRepository Repository { get; } = repository;
21
22      public async Task<HouseholdProfileDto> GetAsync(long userId, long meterId, CancellationToken ct = default)
23      {
24          var meter = await meters.GetOwnedAsync(userId, meterId, ct);
25          return meter.HouseholdProfile?.ToDto()
26              ?? throw new NotFoundException("The household profile has not been filled in yet.", ErrorCodes.HouseholdProfileNotFound);
27      }
28
29      public async Task<HouseholdProfileDto> SaveAsync(long userId, long meterId, HouseholdProfileDto request, CancellationToken ct = default)
30      {
31          var meter = await meters.GetOwnedAsync(userId, meterId, ct);
32
33          var profile = meter.HouseholdProfile;
34          if (profile is null)
35          {
36              profile = new HouseholdProfile { MeterId = meter.MeterId };
37              await Repository.AddAsync(profile, ct);
38          }
39
40          profile.Occupants = request.Occupants;
41          // Same rounding as the NUMERIC(10,2) column, so the response equals what is stored.
42          profile.AreaM2 = request.AreaM2 is { } area ? Math.Round(area, 2, MidpointRounding.AwayFromZero) : null;
43          profile.HasAc = request.HasAc;
44          profile.WaterHeaterType = request.WaterHeaterType;
45          profile.HeatingType = request.HeatingType;
46
47          await UnitOfWork.SaveChangesAsync(ct);
48          return profile.ToDto();
49      }
50  }
```

| Line(s) | Explanation                                                                |
| ------- | -------------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.Constants`.                   |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Meters`.                 |
| 3       | Gives access to the types in `VoltSight.Core.Entities`.                    |
| 4       | Gives access to the types in `VoltSight.Core.Exceptions`.                  |
| 5       | Gives access to the types in `VoltSight.Core.Repositories`.                |
| 6       | Gives access to the types in `VoltSight.Core.Repositories.Base`.           |
| 7       | Gives access to the types in `VoltSight.Core.Services`.                    |
| 8       | Gives access to the types in `VoltSight.Infrastructure.Mappings`.          |
| 9       | Gives access to the types in `VoltSight.Infrastructure.Services.Base`.     |
| 11      | The logical folder of this file: `VoltSight.Infrastructure.Services`.      |
| 13      | Documentation comment, shown in Visual Studio and in the API docs.         |
| 14      | Dependencies arrive as interfaces.                                         |
| 15      | Profiles.                                                                  |
| 16      | For the ownership check, so it is not written twice.                       |
| 17      | Saves the changes.                                                         |
| 18      | Shared operations.                                                         |
| 20      | Its own repository type.                                                   |
| 22      | **View.**                                                                  |
| 24      | 404 if the meter is not mine. The profile is loaded with it.               |
| 25      | `?.`: convert only if there is a profile.                                  |
| 26      | Otherwise 404 with its own code.                                           |
| 29      | **Create or replace.**                                                     |
| 31      | Ownership check.                                                           |
| 33      | The existing profile, or null.                                             |
| 34      | First time:                                                                |
| 36      | create it with the meter's id, which is also its primary key,              |
| 37      | and mark it as new.                                                        |
| 40      | Copy every field. Fields that were not sent are null, so they are cleared. |
| 41      | Why the value is rounded here.                                             |
| 42      | Rounds to 2 decimals if a value was given.                                 |
| 43–45   | Copied.                                                                    |
| 47      | Inserts or updates.                                                        |
| 48      | What was stored.                                                           |

### `voltsight/Middleware/DatabaseErrors.cs`

Translates PostgreSQL errors to safe messages. The services check the rules first; this is the safety net when two requests arrive at the same moment.

```csharp
 1  using Npgsql;
 2  using VoltSight.Core.Constants;
 3
 4  namespace VoltSight.Api.Middleware;
 5
 6  /// <summary>
 7  /// Translates PostgreSQL errors into safe API errors. The services check these rules first;
 8  /// this only runs when two requests arrive at the same moment, or when a trigger refuses a row.
 9  /// </summary>
10  public static class DatabaseErrors
11  {
12      public sealed record ApiError(int Status, string Title, string Detail, string? Code = null);
13
14      /// <summary>Returns null when the error is not an expected one (→ 500).</summary>
15      public static ApiError? Translate(PostgresException pg) => pg.SqlState switch
16      {
17          PostgresErrorCodes.UniqueViolation => pg.ConstraintName switch
18          {
19              "app_user_email_key" => Conflict("An account with this email already exists.", ErrorCodes.EmailTaken),
20              "meter_company_id_meter_number_key" => Conflict("This meter number is already registered for this company.", ErrorCodes.MeterNumberTaken),
21              "one_subsidized_meter_per_user" => Conflict("You already have a subsidized meter.", ErrorCodes.SubsidizedMeterExists),
22              _ => Conflict("This data already exists."),
23          },
24          PostgresErrorCodes.ForeignKeyViolation => Conflict("The request refers to data that does not exist.", ErrorCodes.InvalidReference),
25          PostgresErrorCodes.CheckViolation => Rule("A value is outside the allowed range."),
26          // RAISE EXCEPTION in our own triggers (e.g. a decreasing reading): the text is written for users.
27          PostgresErrorCodes.RaiseException => Rule(pg.MessageText),
28          _ => null,
29      };
30
31      private static ApiError Conflict(string detail, string? code = null) =>
32          new(StatusCodes.Status409Conflict, "Conflict", detail, code);
33
34      private static ApiError Rule(string detail) =>
35          new(StatusCodes.Status400BadRequest, "Business rule violated", detail);
36  }
```

| Line(s) | Explanation                                                             |
| ------- | ----------------------------------------------------------------------- |
| 1       | Gives access to the types in `Npgsql`.                                  |
| 2       | Gives access to the types in `VoltSight.Core.Constants`.                |
| 4       | The logical folder of this file: `VoltSight.Api.Middleware`.            |
| 6–9     | Documentation comment.                                                  |
| 10      | No state.                                                               |
| 12      | The 4 parts of an error answer.                                         |
| 14      | Documentation comment, shown in Visual Studio and in the API docs.      |
| 15      | `SqlState` is PostgreSQL's 5-character error code.                      |
| 17      | A duplicate value. The constraint name tells which one:                 |
| 19      | two people registering the same email at once,                          |
| 20      | the same meter number,                                                  |
| 21      | a second subsidized meter (FR-07),                                      |
| 22      | any other duplicate.                                                    |
| 24      | Refers to a missing row, e.g. the account was deleted on another phone. |
| 25      | A `CHECK` rule of the table. The raw database text is no longer shown.  |
| 26      | Why this case shows the original text.                                  |
| 27      | Errors from your own triggers, needed for readings in Step 3.           |
| 28      | Unknown → 500.                                                          |
| 31      | Shortcut for 409.                                                       |
| 32      | Builds it.                                                              |
| 34      | Shortcut for 400.                                                       |
| 35      | Builds it.                                                              |

### `voltsight/Middleware/ExceptionHandlingMiddleware.cs`

Catches every exception and turns it into one JSON format. Rewritten in this step to add `code`.

```csharp
 1  using Microsoft.AspNetCore.Mvc;
 2  using Microsoft.EntityFrameworkCore;
 3  using Npgsql;
 4  using VoltSight.Core.Exceptions;
 5  using static VoltSight.Api.Middleware.DatabaseErrors;
 6
 7  namespace VoltSight.Api.Middleware;
 8
 9  /// <summary>Turns exceptions into RFC 7807 problem responses with the right status and a stable "code".</summary>
10  public class ExceptionHandlingMiddleware(RequestDelegate next, ILogger<ExceptionHandlingMiddleware> logger)
11  {
12      public async Task InvokeAsync(HttpContext context)
13      {
14          try
15          {
16              await next(context);
17          }
18          catch (Exception ex)
19          {
20              var error = ToApiError(ex);
21              if (error is null)
22              {
23                  logger.LogError(ex, "Unhandled exception");
24                  error = new ApiError(StatusCodes.Status500InternalServerError, "Server error", "An unexpected error occurred.");
25              }
26
27              var problem = new ProblemDetails
28              {
29                  Status = error.Status,
30                  Title = error.Title,
31                  Detail = error.Detail,
32                  Instance = context.Request.Path,
33              };
34              if (error.Code is not null)
35                  problem.Extensions["code"] = error.Code;
36
37              context.Response.StatusCode = error.Status;
38              await context.Response.WriteAsJsonAsync(problem);
39          }
40      }
41
42      /// <summary>Returns null for unexpected exceptions (→ 500, details only in the log).</summary>
43      private static ApiError? ToApiError(Exception ex) => ex switch
44      {
45          NotFoundException e => new(StatusCodes.Status404NotFound, "Not found", e.Message, e.Code),
46          BusinessRuleException e => new(StatusCodes.Status400BadRequest, "Business rule violated", e.Message, e.Code),
47          ConflictException e => new(StatusCodes.Status409Conflict, "Conflict", e.Message, e.Code),
48          ForbiddenException e => new(StatusCodes.Status403Forbidden, "Forbidden", e.Message, e.Code),
49          UnauthorizedException e => new(StatusCodes.Status401Unauthorized, "Unauthorized", e.Message, e.Code),
50          DbUpdateException { InnerException: PostgresException pg } => Translate(pg),
51          _ => null,
52      };
53  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `Microsoft.AspNetCore.Mvc`.           |
| 2       | Gives access to the types in `Microsoft.EntityFrameworkCore`.      |
| 3       | Gives access to the types in `Npgsql`.                             |
| 4       | Gives access to the types in `VoltSight.Core.Exceptions`.          |
| 5       | Allows `Translate` and `ApiError` without the class name.          |
| 7       | The logical folder of this file: `VoltSight.Api.Middleware`.       |
| 9       | Documentation comment, shown in Visual Studio and in the API docs. |
| 10      | `next` is the rest of the pipeline.                                |
| 12      | Runs for every request.                                            |
| 14      | Watch for errors in this block.                                    |
| 16      | Run the request normally.                                          |
| 18      | Something failed:                                                  |
| 20      | Is it an expected error?                                           |
| 21      | No:                                                                |
| 23      | write the details to the log,                                      |
| 24      | and tell the app only “unexpected error”.                          |
| 27      | The standard RFC 7807 format.                                      |
| 29      | Status number.                                                     |
| 30      | Short category.                                                    |
| 31      | Readable message.                                                  |
| 32      | The address that was called.                                       |
| 34      | Only when there is a code…                                         |
| 35      | …add it to the JSON.                                               |
| 37      | HTTP status.                                                       |
| 38      | Send the JSON.                                                     |
| 42      | Documentation comment, shown in Visual Studio and in the API docs. |
| 43      | One line per kind of exception:                                    |
| 45      | 404.                                                               |
| 46      | 400.                                                               |
| 47      | 409.                                                               |
| 48      | 403.                                                               |
| 49      | 401.                                                               |
| 50      | Database errors go to `DatabaseErrors`.                            |
| 51      | Everything else → 500.                                             |

### `voltsight/Controllers/LookupsController.cs`

The 3 dropdown lists. A login is required, like everywhere else.

```csharp
 1  using Microsoft.AspNetCore.Mvc;
 2  using VoltSight.Core.DTOs.Lookups;
 3  using VoltSight.Core.Services;
 4
 5  namespace VoltSight.Api.Controllers;
 6
 7  /// <summary>FR-06: the lists behind the dropdowns of the "add meter" screen.</summary>
 8  [ApiController]
 9  [Route("api/lookups")]
10  public class LookupsController(
11      IGovernorateService governorates,
12      IDistributionCompanyService companies,
13      ISubscriberCategoryService categories) : ControllerBase
14  {
15      /// <summary>The 12 governorates of Jordan.</summary>
16      [HttpGet("governorates")]
17      [ProducesResponseType<IReadOnlyList<GovernorateResponse>>(StatusCodes.Status200OK)]
18      public async Task<ActionResult<IReadOnlyList<GovernorateResponse>>> Governorates(CancellationToken ct) =>
19          Ok(await governorates.ListForLookupAsync(ct));
20
21      /// <summary>The electricity distribution companies.</summary>
22      [HttpGet("companies")]
23      [ProducesResponseType<IReadOnlyList<CompanyResponse>>(StatusCodes.Status200OK)]
24      public async Task<ActionResult<IReadOnlyList<CompanyResponse>>> Companies(CancellationToken ct) =>
25          Ok(await companies.ListForLookupAsync(ct));
26
27      /// <summary>The subscriber categories (subsidized, non-subsidized, service meter).</summary>
28      [HttpGet("categories")]
29      [ProducesResponseType<IReadOnlyList<CategoryResponse>>(StatusCodes.Status200OK)]
30      public async Task<ActionResult<IReadOnlyList<CategoryResponse>>> Categories(CancellationToken ct) =>
31          Ok(await categories.ListForLookupAsync(ct));
32  }
```

| Line(s) | Explanation                                                         |
| ------- | ------------------------------------------------------------------- |
| 1       | Gives access to the types in `Microsoft.AspNetCore.Mvc`.            |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Lookups`.         |
| 3       | Gives access to the types in `VoltSight.Core.Services`.             |
| 5       | The logical folder of this file: `VoltSight.Api.Controllers`.       |
| 7       | Documentation comment, shown in Visual Studio and in the API docs.  |
| 8       | Automatic 400 for invalid input.                                    |
| 9       | Base address: `/api/lookups`.                                       |
| 10      | Uses the 3 existing lookup services.                                |
| 11      | Governorates.                                                       |
| 12      | Companies.                                                          |
| 13      | Categories.                                                         |
| 15      | Documentation comment, shown in Visual Studio and in the API docs.  |
| 16      | Answers `GET` on `…/governorates`.                                  |
| 17      | API docs: can return 200 with `IReadOnlyList<GovernorateResponse>`. |
| 18      | The action method.                                                  |
| 19      | 200 with the list.                                                  |
| 21      | Documentation comment, shown in Visual Studio and in the API docs.  |
| 22      | Answers `GET` on `…/companies`.                                     |
| 23      | API docs: can return 200 with `IReadOnlyList<CompanyResponse>`.     |
| 24      | The action method.                                                  |
| 25      | 200 with the list.                                                  |
| 27      | Documentation comment, shown in Visual Studio and in the API docs.  |
| 28      | Answers `GET` on `…/categories`.                                    |
| 29      | API docs: can return 200 with `IReadOnlyList<CategoryResponse>`.    |
| 30      | The action method.                                                  |
| 31      | 200 with the list.                                                  |

### `voltsight/Controllers/MetersController.cs`

The 5 meter endpoints. Each one only passes the user id and the input to the service; there are no rules here.

```csharp
 1  using Microsoft.AspNetCore.Mvc;
 2  using VoltSight.Core.DTOs.Meters;
 3  using VoltSight.Core.Services;
 4
 5  namespace VoltSight.Api.Controllers;
 6
 7  /// <summary>FR-06 and FR-07: the logged-in user's meters.</summary>
 8  [ApiController]
 9  [Route("api/meters")]
10  public class MetersController(IMeterService meters, ICurrentUserService currentUser) : ControllerBase
11  {
12      /// <summary>FR-06: list my meters.</summary>
13      [HttpGet]
14      [ProducesResponseType<IReadOnlyList<MeterResponse>>(StatusCodes.Status200OK)]
15      public async Task<ActionResult<IReadOnlyList<MeterResponse>>> List(CancellationToken ct) =>
16          Ok(await meters.ListAsync(currentUser.UserId, ct));
17
18      /// <summary>FR-06: one of my meters.</summary>
19      [HttpGet("{meterId:long}")]
20      [ProducesResponseType<MeterResponse>(StatusCodes.Status200OK)]
21      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
22      public async Task<ActionResult<MeterResponse>> Get(long meterId, CancellationToken ct) =>
23          Ok(await meters.GetAsync(currentUser.UserId, meterId, ct));
24
25      /// <summary>FR-06 / FR-07: add a meter. A second subsidized meter is saved as non-subsidized.</summary>
26      [HttpPost]
27      [ProducesResponseType<MeterCreatedResponse>(StatusCodes.Status201Created)]
28      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
29      [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
30      public async Task<ActionResult<MeterCreatedResponse>> Add(CreateMeterRequest request, CancellationToken ct)
31      {
32          var response = await meters.AddAsync(currentUser.UserId, request, ct);
33          return CreatedAtAction(nameof(Get), new { meterId = response.Meter.MeterId }, response);
34      }
35
36      /// <summary>FR-06 / FR-07: edit a meter.</summary>
37      [HttpPut("{meterId:long}")]
38      [ProducesResponseType<MeterResponse>(StatusCodes.Status200OK)]
39      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
40      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
41      [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
42      public async Task<ActionResult<MeterResponse>> Edit(long meterId, UpdateMeterRequest request, CancellationToken ct) =>
43          Ok(await meters.EditAsync(currentUser.UserId, meterId, request, ct));
44
45      /// <summary>FR-06: delete a meter and everything recorded for it.</summary>
46      [HttpDelete("{meterId:long}")]
47      [ProducesResponseType(StatusCodes.Status204NoContent)]
48      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
49      public async Task<IActionResult> Delete(long meterId, CancellationToken ct)
50      {
51          await meters.RemoveAsync(currentUser.UserId, meterId, ct);
52          return NoContent();
53      }
54  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `Microsoft.AspNetCore.Mvc`.           |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Meters`.         |
| 3       | Gives access to the types in `VoltSight.Core.Services`.            |
| 5       | The logical folder of this file: `VoltSight.Api.Controllers`.      |
| 7       | Documentation comment, shown in Visual Studio and in the API docs. |
| 8       | Automatic 400 for invalid input.                                   |
| 9       | Base address: `/api/meters`.                                       |
| 10      | `ICurrentUserService` reads the user id from the login token.      |
| 12      | Documentation comment, shown in Visual Studio and in the API docs. |
| 13      | Answers `GET` on the base address.                                 |
| 14      | API docs: can return 200 with `IReadOnlyList<MeterResponse>`.      |
| 15      | The action method.                                                 |
| 16      | 200 with my meters.                                                |
| 18      | Documentation comment, shown in Visual Studio and in the API docs. |
| 19      | Answers `GET` on `…/{meterId:long}`.                               |
| 20      | API docs: can return 200 with `MeterResponse`.                     |
| 21      | API docs: can return 404 with `ProblemDetails`.                    |
| 22      | `{meterId:long}` accepts whole numbers only.                       |
| 23      | 200, or the service throws 404.                                    |
| 25      | Documentation comment, shown in Visual Studio and in the API docs. |
| 26      | Answers `POST` on the base address.                                |
| 27      | API docs: can return 201 with `MeterCreatedResponse`.              |
| 28      | API docs: can return 400 with `ProblemDetails`.                    |
| 29      | API docs: can return 409 with `ProblemDetails`.                    |
| 30      | The body is already validated here.                                |
| 32      | FR-06 and FR-07 run in the service.                                |
| 33      | 201, with the new meter's address in the `Location` header.        |
| 36      | Documentation comment, shown in Visual Studio and in the API docs. |
| 37      | Answers `PUT` on `…/{meterId:long}`.                               |
| 38      | API docs: can return 200 with `MeterResponse`.                     |
| 39      | API docs: can return 400 with `ProblemDetails`.                    |
| 40      | API docs: can return 404 with `ProblemDetails`.                    |
| 41      | API docs: can return 409 with `ProblemDetails`.                    |
| 42      | Id from the address, fields from the body.                         |
| 43      | 200 with the updated meter.                                        |
| 45      | Documentation comment, shown in Visual Studio and in the API docs. |
| 46      | Answers `DELETE` on `…/{meterId:long}`.                            |
| 47      | API docs: can return 204 without a body.                           |
| 48      | API docs: can return 404 with `ProblemDetails`.                    |
| 49      | The action method.                                                 |
| 51      | 404 if it is not mine.                                             |
| 52      | 204: done, nothing to return.                                      |

### `voltsight/Controllers/HouseholdProfilesController.cs`

The 2 household profile endpoints.

```csharp
 1  using Microsoft.AspNetCore.Mvc;
 2  using VoltSight.Core.DTOs.Meters;
 3  using VoltSight.Core.Services;
 4
 5  namespace VoltSight.Api.Controllers;
 6
 7  /// <summary>FR-08: the household profile of one of my meters.</summary>
 8  [ApiController]
 9  [Route("api/meters/{meterId:long}/household-profile")]
10  public class HouseholdProfilesController(IHouseholdProfileService profiles, ICurrentUserService currentUser) : ControllerBase
11  {
12      /// <summary>FR-08: view the profile. 404 until it is filled in.</summary>
13      [HttpGet]
14      [ProducesResponseType<HouseholdProfileDto>(StatusCodes.Status200OK)]
15      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
16      public async Task<ActionResult<HouseholdProfileDto>> Get(long meterId, CancellationToken ct) =>
17          Ok(await profiles.GetAsync(currentUser.UserId, meterId, ct));
18
19      /// <summary>FR-08: create or replace the profile. Fields left out are cleared.</summary>
20      [HttpPut]
21      [ProducesResponseType<HouseholdProfileDto>(StatusCodes.Status200OK)]
22      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
23      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
24      public async Task<ActionResult<HouseholdProfileDto>> Save(long meterId, HouseholdProfileDto request, CancellationToken ct) =>
25          Ok(await profiles.SaveAsync(currentUser.UserId, meterId, request, ct));
26  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `Microsoft.AspNetCore.Mvc`.           |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Meters`.         |
| 3       | Gives access to the types in `VoltSight.Core.Services`.            |
| 5       | The logical folder of this file: `VoltSight.Api.Controllers`.      |
| 7       | Documentation comment, shown in Visual Studio and in the API docs. |
| 8       | Automatic 400 for invalid input.                                   |
| 9       | The profile lives under its meter's address.                       |
| 10      | Same pattern as the other controllers.                             |
| 12      | Documentation comment, shown in Visual Studio and in the API docs. |
| 13      | Answers `GET` on the base address.                                 |
| 14      | API docs: can return 200 with `HouseholdProfileDto`.               |
| 15      | API docs: can return 404 with `ProblemDetails`.                    |
| 16      | The action method.                                                 |
| 17      | 200, or 404 if not filled in.                                      |
| 19      | Documentation comment, shown in Visual Studio and in the API docs. |
| 20      | Answers `PUT` on the base address.                                 |
| 21      | API docs: can return 200 with `HouseholdProfileDto`.               |
| 22      | API docs: can return 400 with `ProblemDetails`.                    |
| 23      | API docs: can return 404 with `ProblemDetails`.                    |
| 24      | `PUT`: sending the same data twice gives the same result.          |
| 25      | 200 with the saved profile.                                        |

---

## 13. Next step

**Step 3: Readings and consumption (FR-09 to FR-12).** Enter readings, refuse a lower reading unless the meter was replaced, generate readings for demo meters, and calculate daily and monthly consumption. It builds on `IMeterService.GetOwnedAsync` from this step.
