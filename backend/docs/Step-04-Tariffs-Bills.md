# VoltSight Backend — Step 4: Tariffs & the Bill

| Item              | Value                                                                                                                                                                                                      |
| ----------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Step**          | 4 of 8                                                                                                                                                                                                     |
| **Requirements**  | FR-13, FR-14, FR-15, FR-16, FR-24, NFR-01, NFR-05, NFR-06, UC-10, parts of UC-04 and UC-05                                                                                                                 |
| **Status**        | Done. All 18 amounts of Section 2.5 of the report match exactly. Tested against a real PostgreSQL database: 55 of 55 API checks and 38 of 38 calculation checks pass. The tests of Steps 1 to 3 still pass |
| **Date**          | 15 December 2026                                                                                                                                                                                           |
| **Branch**        | `feature/backend-bills`                                                                                                                                                                                    |
| **Previous step** | [Step 3: Readings & Consumption](Step-03-Readings-Consumption.md)                                                                                                                                          |

---

## Contents

1. What this step delivers
2. Requirements coverage
3. Endpoints
4. How a bill is calculated
5. When bills are saved
6. Tariff versions
7. Error codes
8. Files added and changed
9. Decisions
10. Setup: activate a tariff
11. Verification
12. How to test it yourself
13. Known limitations
14. **Line-by-line explanation**
15. Next step

---

## 1. What this step delivers

After every reading, the user sees the **estimated bill of the month**: the price per tier, the fixed deduction, the ceiling, and how many kWh are left before the next tier. Older bills stay in a history, and a **calculator** answers “what if I use X kWh?”.

An **administrator** can add a new tariff, test it with official examples and activate it. The app does not need an update for new prices.

---

## 2. Requirements coverage

| Req.   | Text (from the report)                                                  | How it is met                                      | Where                           |
| ------ | ----------------------------------------------------------------------- | -------------------------------------------------- | ------------------------------- |
| FR-13  | Estimate the monthly bill using the EMRC tariff of the meter's category | Saved after every change to the readings           | `BillCalculator`, `BillUpdater` |
| FR-14  | Apply the fixed deduction and the ceiling for subsidized meters         | Switched on per category in the database           | `BillCalculator.Calculate`      |
| FR-15  | Show the bill breakdown per tier                                        | `lines`                                            | `BillCalculator.ApplyTiers`     |
| FR-16  | Show how many kWh remain before the next tier                           | `nextTier`                                         | `BillCalculator.FindNextTier`   |
| FR-24  | Add a new tariff version with an effective date                         | 7 endpoints for administrators                     | `TariffVersionService`          |
| NFR-01 | Bill results match the test cases in Section 2.5 exactly                | 18 of 18 amounts match                             | Section 11                      |
| NFR-05 | Tariff rates can change without a new app release                       | Every price comes from the database                | `BillCalculator`                |
| NFR-06 | Every bill screen says “Estimate – not an official bill”                | `disclaimer` in every bill                         | `BillTexts`                     |
| UC-04  | Record Reading, step 4: calculates the bill                             | `billSummary` in the answer. Alerts come in Step 7 | `ReadingService`                |
| UC-05  | View Bill Estimate and Forecast                                         | The bill part. The forecast comes in Step 6        | `BillEstimateService`           |
| UC-10  | Manage Tariff Versions                                                  | All 4 steps and the alternative flow               | `TariffVersionService`          |

---

## 3. Endpoints

| Method | Address                                   | Who   | Success | Errors             |
| ------ | ----------------------------------------- | ----- | ------- | ------------------ |
| GET    | `/api/meters/{meterId}/bill/current`      | User  | 200     | 404, 409           |
| GET    | `/api/meters/{meterId}/bills?year=`       | User  | 200     | 400, 404           |
| GET    | `/api/bills/{billId}`                     | User  | 200     | 404                |
| POST   | `/api/bills/calculate`                    | User  | 200     | 400, 409           |
| GET    | `/api/admin/tariffs`                      | Admin | 200     | 403                |
| GET    | `/api/admin/tariffs/{versionId}`          | Admin | 200     | 403, 404           |
| POST   | `/api/admin/tariffs`                      | Admin | 201     | 400, 403           |
| PUT    | `/api/admin/tariffs/{versionId}`          | Admin | 200     | 400, 403, 404, 409 |
| DELETE | `/api/admin/tariffs/{versionId}`          | Admin | 204     | 403, 404, 409      |
| POST   | `/api/admin/tariffs/{versionId}/test`     | Admin | 200     | 400, 403, 404      |
| POST   | `/api/admin/tariffs/{versionId}/activate` | Admin | 200     | 400, 403, 404, 409 |

The JSON examples and Dart models are in [`api/API-Contract.md`](api/API-Contract.md), sections 9, 15 and 17.

---

## 4. How a bill is calculated

### 4.1 Example 1: subsidized meter, 420 kWh

| Step          | Calculation                                | JD         |
| ------------- | ------------------------------------------ | ---------- |
| Tier 1        | 300 kWh × 50 fils                          | 15.000     |
| Tier 2        | 120 kWh × 100 fils                         | 12.000     |
| Energy        | 15 + 12                                    | 27.000     |
| Deduction     | 201–600 kWh                                | − 2.000    |
| Ceiling       | 420 × 120 fils = 50.400; the bill is lower | not used   |
| Other charges | none                                       | 0.000      |
| **Total**     |                                            | **25.000** |

180 kWh are left before tier 3 (600 − 420).

### 4.2 Example 2: subsidized meter, 1000 kWh

| Step      | Calculation                                   | JD          |
| --------- | --------------------------------------------- | ----------- |
| Tiers     | 15 + 30 + 400 kWh × 200 fils                  | 125.000     |
| Deduction | none above 600 kWh                            | 0.000       |
| Ceiling   | 1000 × 120 fils = 120.000; the bill is higher | 120.000     |
| **Total** |                                               | **120.000** |

### 4.3 Parts of a kWh

The report describes whole kWh (“1 – 300”, “301 – 600”, “51 – 200”). A month can also have 200.5 kWh:

- **Tiers:** the first 300.000 kWh pay tier 1 and everything above pays tier 2.
- **Deduction:** part of a kWh counts as the next whole one. 200.5 counts as 201, so it gets the deduction of 201–600.

### 4.4 Rounding

The bill is rounded to fils once, at the end, as Section 2.4 of the report says. The lines always add up exactly to the energy amount.

---

## 5. When bills are saved

There is one bill per meter and month with consumption, in the tables `bill_estimate` and `bill_line`.

| Event                               | Bills that are updated                      |
| ----------------------------------- | ------------------------------------------- |
| Reading added, deleted or simulated | All bills of this meter whose month changed |
| Category of a meter changed         | All bills of this meter                     |
| Tariff activated                    | Bills of all meters from its first month on |

Everything is saved in the same transaction as the event. Either the reading, the days and the bills are all saved, or nothing is.

---

## 6. Tariff versions

```
 add ──► DRAFT ──(activate: test passes)──► ACTIVE ──(next version activated)──► ARCHIVED
          │  ▲
          └──┘ edit, test, delete
```

- **Only drafts can change.** Published prices stay as they were, so old bills can always be explained.
- **Activation runs the test itself**, with the cases in the request. If one fails, the version stays a draft.
- **A month uses the tariff of its first day.** A tariff must start on the first day of a month.
- **`ARCHIVED` is still used** for the months before its end date. The tariff for January can be activated in December.

The test checks the structure first: every category has tiers from 0 to unlimited, without gaps or overlaps. Then it calculates the cases with the same code that makes the real bills.

---

## 7. Error codes

| Code                 | Status | When                                                 |
| -------------------- | ------ | ---------------------------------------------------- |
| `NO_ACTIVE_TARIFF`   | 409    | No published tariff for that month                   |
| `BILL_NOT_FOUND`     | 404    | The bill does not exist or belongs to another user   |
| `TARIFF_NOT_FOUND`   | 404    | No such version                                      |
| `TARIFF_NOT_DRAFT`   | 409    | Changing, deleting or activating a published version |
| `TARIFF_NOT_TESTED`  | 409    | Activation without test cases                        |
| `TARIFF_TEST_FAILED` | 409    | Activation with a failed check; the answer names it  |
| `TARIFF_OVERLAP`     | 409    | A published version starts on the same day or later  |

---

## 8. Files added and changed

| Layer    | Added                                                                                                                                                                      | Changed                                                                                                                                                                                                                                 |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Core     | `IBillCalculator`, `ITariffValidator`, `IBillUpdater`, `DateOnlyExtensions`, `BillTexts`, `NoNullItemsAttribute`, `MonthlyUsage`, `DTOs/Bills/` (10), `DTOs/Tariffs/` (10) | `ErrorCodes`, `ReadingResult`, `IBillEstimateRepository`, `ITariffVersionRepository`, `IDailyConsumptionRepository`, `IBillEstimateService`, `ITariffVersionService`                                                                    |
| Infra    | `BillCalculator`, `TariffValidator`, `BillUpdater`, `BillMappings`, `TariffMappings`                                                                                       | `BillEstimateRepository`, `TariffVersionRepository`, `DailyConsumptionRepository`, `MeterRepository`, `BillEstimateService`, `TariffVersionService`, `DailyConsumptionService`, `ReadingService`, `MeterService`, `DependencyInjection` |
| API      | `BillsController`, `AdminTariffsController`                                                                                                                                | `DatabaseErrors`                                                                                                                                                                                                                        |
| Database | `activate_tariff_2022.sql`                                                                                                                                                 | —                                                                                                                                                                                                                                       |

---

## 9. Decisions

| Decision                                                                        | Why                                                                                                                            |
| ------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| A separate calculator without a database                                        | NFR-01 can be tested exactly and quickly. The tariff test and the forecast (Step 6) use the same code.                         |
| Test and activation in one request                                              | The database has no column for “last test”. It is also safer: nobody can change the draft between the test and the activation. |
| A tariff starts on the 1st of a month                                           | A bill covers one month and must have one tariff.                                                                              |
| Changing the category recalculates all bills of the meter                       | The database does not store the category of old bills, and the usual reason for the change is a wrong choice at the beginning. |
| A reading is saved even when there is no tariff                                 | The user's data must not depend on the administrator. The bills are added when the tariff is activated.                        |
| Showing (`BillEstimateService`) and saving (`BillUpdater`) are separate classes | Each has one task, and there is no circular dependency with `MeterService`.                                                    |
| Administrators are set in the database                                          | The report has no requirement for it, and an endpoint that gives admin rights would be a risk.                                 |

---

## 10. Setup: activate a tariff

The database script of the project adds the 2022 tariff as a **draft**. Until it is activated, the bill endpoints answer 409 `NO_ACTIVE_TARIFF`.

**Simple way:** run `backend/database/activate_tariff_2022.sql` once in the `voltsight` database.

**As an administrator:** follow Section 12. This also tests the tariff and immediately creates the bills of existing readings.

> These are the prices of 1 April 2022 from the report. Check for a newer EMRC decision before real use.

---

## 11. Verification

| Check                                                                                                               | Result                           |
| ------------------------------------------------------------------------------------------------------------------- | -------------------------------- |
| Build                                                                                                               | 0 warnings, 0 errors             |
| Calculation alone: Section 2.5, limits of every tier and deduction, 60,000 random bills, 11 tariff structure checks | **38 of 38**                     |
| Through the running API, with PostgreSQL                                                                            | **55 of 55**                     |
| Step 3, Step 2 and Step 1 tests repeated                                                                            | **43 of 43, 32 of 32, 23 of 23** |
| Unexpected (500) errors                                                                                             | 0                                |

**NFR-01: Section 2.5 of the report**, calculated by the API:

| kWh  | Subsidized | Non-subsidized | Service meter | Match |
| ---- | ---------- | -------------- | ------------- | ----- |
| 100  | 2.500      | 12.000         | 5.000         | ✓     |
| 200  | 7.500      | 24.000         | 10.000        | ✓     |
| 300  | 13.000     | 36.000         | 15.000        | ✓     |
| 600  | 43.000     | 72.000         | 45.000        | ✓     |
| 800  | 85.000     | 96.000         | 85.000        | ✓     |
| 1000 | 120.000    | 120.000        | 125.000       | ✓     |

The API test also activates a new tariff while 12 readings arrive, activates 4 tariffs for the same day at once (only one succeeds), and lets a normal user try every administrator endpoint (403).

---

## 12. How to test it yourself

1. Start the API, open `http://localhost:5254/scalar`, and register (see Step 1).
2. Make yourself an administrator in the database, then **log in again** to get a new token:

   ```sql
   UPDATE app_user SET role = 'ADMIN' WHERE email = 'you@example.com';
   ```

3. `GET /api/admin/tariffs` → the 2022 tariff, usually with `versionId` 1. If it is already `ACTIVE`, skip steps 4 and 5.
4. `POST /api/admin/tariffs/1/test` with the cases of Section 2.5:

   ```json
   { "cases": [
     { "categoryCode": "SUBSIDIZED", "kwh": 100, "expectedJd": 2.5 },
     { "categoryCode": "SUBSIDIZED", "kwh": 600, "expectedJd": 43 },
     { "categoryCode": "SUBSIDIZED", "kwh": 1000, "expectedJd": 120 },
     { "categoryCode": "NON_SUBSIDIZED", "kwh": 1000, "expectedJd": 120 },
     { "categoryCode": "SERVICE_METER", "kwh": 1000, "expectedJd": 125 }
   ] }
   ```

   → `"passed": true`
5. `POST /api/admin/tariffs/1/activate` with the same body → `"status": "ACTIVE"`.
6. `POST /api/bills/calculate` with `{ "categoryCode": "SUBSIDIZED", "kwh": 420 }` → `"totalJd": 25`.
7. Create a demo meter and simulate 365 days (see Step 3, section 11).
8. `GET /api/meters/{meterId}/bill/current` and `GET /api/meters/{meterId}/bills` → the bills.

---

## 13. Known limitations

- The prices are those of 2022. A newer EMRC decision must be entered by an administrator.
- A published tariff cannot be corrected or withdrawn through the API. The test before activation exists for this reason.
- A calendar month is used. The electricity company may read the meter on another day, so its bill can be different.
- If a user is made an administrator (or no longer is one), it takes effect at the next login, at the latest after 60 minutes.
- The bill is for actual use only. The forecast of the whole month follows in Step 6, alerts in Step 7.

---

## 14. Line-by-line explanation

The code is shown exactly as it is in the repository. Lines with only brackets are not listed.

### `VoltsightCore/Extensions/DateOnlyExtensions.cs`

The first and last day of a month. Step 3 had its own copy of this; now there is one.

```csharp
1  namespace VoltSight.Core.Extensions;
2
3  /// <summary>The first and last day of a month. Bills and consumption are per calendar month.</summary>
4  public static class DateOnlyExtensions
5  {
6      public static DateOnly StartOfMonth(this DateOnly day) => new(day.Year, day.Month, 1);
7
8      public static DateOnly EndOfMonth(this DateOnly day) => new(day.Year, day.Month, DateTime.DaysInMonth(day.Year, day.Month));
9  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.Extensions`.      |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | Extension methods.                                                 |
| 6       | 15 December → 1 December.                                          |
| 8       | 15 December → 31 December. `DaysInMonth` knows leap years.         |

### `VoltsightCore/Constants/BillTexts.cs`

The text of NFR-06.

```csharp
1  namespace VoltSight.Core.Constants;
2
3  public static class BillTexts
4  {
5      /// <summary>NFR-06: shown on every bill screen.</summary>
6      public const string Disclaimer = "Estimate – not an official bill";
7  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.Constants`.       |
| 3       | One constant.                                                      |
| 5       | Documentation comment, shown in Visual Studio and in the API docs. |
| 6       | Sent with every bill.                                              |

### `VoltsightCore/Constants/ErrorCodes.cs`

Seven codes are added at the end. The others are explained in Steps 1 to 3.

```csharp
35      // Step 4: bills and tariffs
36      public const string NoActiveTariff = "NO_ACTIVE_TARIFF";
37      public const string BillNotFound = "BILL_NOT_FOUND";
38      public const string TariffNotFound = "TARIFF_NOT_FOUND";
39      public const string TariffNotDraft = "TARIFF_NOT_DRAFT";
40      public const string TariffNotTested = "TARIFF_NOT_TESTED";
41      public const string TariffTestFailed = "TARIFF_TEST_FAILED";
42      public const string TariffOverlap = "TARIFF_OVERLAP";
43  }
```

| Line(s) | Explanation                              |
| ------- | ---------------------------------------- |
| 35      | **New in this step:**                    |
| 36      | No published tariff for that month.      |
| 37      | Does not exist or is someone else's.     |
| 38      | No such version.                         |
| 39      | A published version can never change.    |
| 40      | Activation without test cases.           |
| 41      | Activation with a failed check.          |
| 42      | Two published versions for the same day. |

### `VoltsightCore/DTOs/Bills/BillCalculation.cs`

The result of the calculation, before it becomes an API answer.

```csharp
 1  namespace VoltSight.Core.DTOs.Bills;
 2
 3  /// <summary>The result of the bill calculation (Section 2.4 of the report). All amounts are rounded to fils.</summary>
 4  public record BillCalculation(
 5      decimal TotalKwh,
 6      IReadOnlyList<BillLineResponse> Lines,
 7      decimal EnergyJd,
 8      decimal DeductionJd,
 9      BillCeiling Ceiling,
10      IReadOnlyList<BillCharge> OtherCharges,
11      decimal OtherChargesJd,
12      decimal TotalJd,
13      NextTier? NextTier);
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Bills`.      |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | Immutable class with the fields below.                             |
| 5       | The kWh that were billed.                                          |
| 6       | One line per tier.                                                 |
| 7       | Sum of the lines.                                                  |
| 8       | Fixed deduction.                                                   |
| 9       | Was the ceiling used?                                              |
| 10      | Each extra charge.                                                 |
| 11      | Their sum.                                                         |
| 12      | The final amount.                                                  |
| 13      | Null in the last tier.                                             |

### `VoltsightCore/DTOs/Bills/BillLineResponse.cs`

FR-15: one tier of the bill.

```csharp
 1  namespace VoltSight.Core.DTOs.Bills;
 2
 3  /// <summary>FR-15: the kWh that fall in one tier. FromKwh is exclusive, ToKwh inclusive; null means unlimited.</summary>
 4  public record BillLineResponse(
 5      int LineNo,
 6      int TierNo,
 7      decimal FromKwh,
 8      decimal? ToKwh,
 9      decimal Kwh,
10      decimal RateFils,
11      decimal AmountJd);
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Bills`.      |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | One row in the app.                                                |
| 5       | 1, 2, 3…                                                           |
| 6       | Number of the tier.                                                |
| 7       | Where the tier starts.                                             |
| 8       | Where it ends; null = never.                                       |
| 9       | How many kWh fall in it.                                           |
| 10      | Price per kWh in fils.                                             |
| 11      | Price of the line in JD.                                           |

### `VoltsightCore/DTOs/Bills/BillCeiling.cs`

FR-14: the ceiling.

```csharp
1  namespace VoltSight.Core.DTOs.Bills;
2
3  /// <summary>FR-14: NonSubsidizedJd is the price of the same kWh without subsidy; null when the category has no ceiling.</summary>
4  public record BillCeiling(bool Applied, decimal? NonSubsidizedJd);
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Bills`.      |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | Lets the app show “You saved by the ceiling”.                      |

### `VoltsightCore/DTOs/Bills/BillCharge.cs`

One extra charge on the bill.

```csharp
1  namespace VoltSight.Core.DTOs.Bills;
2
3  /// <summary>An extra charge on the bill. Value is JD for FIXED and a percentage for PERCENT.</summary>
4  public record BillCharge(string Name, string ChargeType, decimal Value, decimal AmountJd);
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Bills`.      |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | The setting (`Value`) and the result (`AmountJd`).                 |

### `VoltsightCore/DTOs/Bills/NextTier.cs`

FR-16.

```csharp
1  namespace VoltSight.Core.DTOs.Bills;
2
3  /// <summary>FR-16: how many kWh are left before the next, more expensive tier.</summary>
4  public record NextTier(int CurrentTierNo, int NextTierNo, decimal StartsAfterKwh, decimal RemainingKwh, decimal NextRateFils);
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Bills`.      |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | For “180 kWh left before 200 fils/kWh”.                            |

### `VoltsightCore/DTOs/Bills/BillTariff.cs`

Which tariff was used.

```csharp
1  namespace VoltSight.Core.DTOs.Bills;
2
3  /// <summary>The tariff a bill was calculated with.</summary>
4  public record BillTariff(long VersionId, string Name, DateOnly EffectiveFrom);
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Bills`.      |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | Three fields of the tariff version.                                |

### `VoltsightCore/Services/IBillCalculator.cs`

The calculation as a separate interface without a database, like the consumption calculator.

```csharp
 1  using VoltSight.Core.DTOs.Bills;
 2  using VoltSight.Core.Entities;
 3
 4  namespace VoltSight.Core.Services;
 5
 6  /// <summary>FR-13 to FR-16: calculates a monthly bill. Works without a database, so it can be tested alone.</summary>
 7  public interface IBillCalculator
 8  {
 9      /// <summary>The tariff must be loaded with its tiers, deductions and other charges.</summary>
10      BillCalculation Calculate(TariffVersion tariff, SubscriberCategory category, decimal kwh);
11  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Bills`.          |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.            |
| 4       | The logical folder of this file: `VoltSight.Core.Services`.        |
| 6       | Documentation comment, shown in Visual Studio and in the API docs. |
| 7       | One method.                                                        |
| 9       | Documentation comment, shown in Visual Studio and in the API docs. |
| 10      | Tariff + category + kWh → bill.                                    |

### `voltsigtInfra/Services/BillCalculator.cs`

**The most important class of this step.** It follows Section 2.4 of the report. Section 4 of this document has a worked example.

```csharp
 1  using VoltSight.Core.Constants;
 2  using VoltSight.Core.DTOs.Bills;
 3  using VoltSight.Core.Entities;
 4  using VoltSight.Core.Services;
 5
 6  namespace VoltSight.Infrastructure.Services;
 7
 8  /// <summary>The calculation steps of Section 2.4 of the report. Every rate and limit comes from the tariff (NFR-05).</summary>
 9  public class BillCalculator : IBillCalculator
10  {
11      private const decimal FilsPerJd = 1000m;
12
13      public BillCalculation Calculate(TariffVersion tariff, SubscriberCategory category, decimal kwh)
14      {
15          // Step 2 of Section 2.4: the tiers.
16          var tiers = TiersOf(tariff, category.CategoryCode);
17          var lines = ApplyTiers(tiers, kwh);
18          var energy = lines.Sum(l => l.AmountJd);
19
20          // Step 3: the fixed deduction, then the ceiling.
21          var deduction = category.HasFixedDeduction ? Math.Min(FindDeduction(tariff, category.CategoryCode, kwh), energy) : 0;
22          var net = energy - deduction;
23          decimal? nonSubsidized = category.ApplyCeiling
24              ? ApplyTiers(TiersOf(tariff, SubscriberCategories.NonSubsidized), kwh).Sum(l => l.AmountJd)
25              : null;
26          var ceilingApplied = net > nonSubsidized;
27          if (ceilingApplied)
28              net = nonSubsidized!.Value;
29
30          // Step 4: other charges. A percentage is taken from the bill after the deduction and the ceiling.
31          var charges = tariff.OtherCharges
32              .OrderBy(c => c.ChargeId)
33              .Select(c => new BillCharge(c.Name, c.ChargeType, c.Value,
34                  ToFils(c.ChargeType == ChargeTypes.Percent ? net * c.Value / 100 : c.Value)))
35              .ToList();
36          var chargesTotal = charges.Sum(c => c.AmountJd);
37
38          return new BillCalculation(
39              kwh, lines, energy, deduction, new BillCeiling(ceilingApplied, nonSubsidized),
40              charges, chargesTotal, net + chargesTotal, FindNextTier(tiers, kwh));
41      }
42
43      private static List<TariffTier> TiersOf(TariffVersion tariff, string categoryCode)
44      {
45          var tiers = tariff.Tiers.Where(t => t.CategoryCode == categoryCode).OrderBy(t => t.TierNo).ToList();
46          return tiers.Count > 0
47              ? tiers
48              : throw new InvalidOperationException($"Tariff version {tariff.VersionId} has no tiers for {categoryCode}.");
49      }
50
51      /// <summary>Each kWh pays the rate of the tier it falls in.</summary>
52      private static List<BillLineResponse> ApplyTiers(List<TariffTier> tiers, decimal kwh)
53      {
54          var lines = new List<BillLineResponse>();
55          var exact = 0m;
56          var billed = 0m;
57          foreach (var tier in tiers.Where(t => t.LowerKwh < kwh))
58          {
59              var kwhInTier = Math.Min(kwh, tier.UpperKwh ?? kwh) - tier.LowerKwh;
60
61              // Rounding the running total (not each line) keeps the sum of the lines exact.
62              exact += kwhInTier * tier.RateFils / FilsPerJd;
63              var amount = ToFils(exact) - billed;
64              billed += amount;
65
66              lines.Add(new BillLineResponse(
67                  lines.Count + 1, tier.TierNo, tier.LowerKwh, tier.UpperKwh, kwhInTier, tier.RateFils, amount));
68          }
69          return lines;
70      }
71
72      /// <summary>
73      /// The ranges are in whole kWh (51-200, 201-600). Part of a kWh counts as the next whole one,
74      /// so 200.5 kWh is in 201-600, just as it is in the second tier when the first one ends at 200.
75      /// </summary>
76      private static decimal FindDeduction(TariffVersion tariff, string categoryCode, decimal kwh)
77      {
78          var wholeKwh = Math.Ceiling(kwh);
79          return tariff.Deductions
80              .FirstOrDefault(d => d.CategoryCode == categoryCode && d.MinKwh <= wholeKwh && wholeKwh <= d.MaxKwh)
81              ?.AmountJd ?? 0;
82      }
83
84      /// <summary>FR-16. Returns null in the last tier.</summary>
85      private static NextTier? FindNextTier(List<TariffTier> tiers, decimal kwh)
86      {
87          var current = tiers.FindLastIndex(t => t.LowerKwh < kwh);
88          current = Math.Max(current, 0);   // 0 kWh: the first tier
89          if (current == tiers.Count - 1)
90              return null;
91
92          var next = tiers[current + 1];
93          return new NextTier(tiers[current].TierNo, next.TierNo, next.LowerKwh, next.LowerKwh - kwh, next.RateFils);
94      }
95
96      private static decimal ToFils(decimal jd) => Math.Round(jd, 3, MidpointRounding.AwayFromZero);
97  }
```

| Line(s) | Explanation                                                                                       |
| ------- | ------------------------------------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.Constants`.                                          |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Bills`.                                         |
| 3       | Gives access to the types in `VoltSight.Core.Entities`.                                           |
| 4       | Gives access to the types in `VoltSight.Core.Services`.                                           |
| 6       | The logical folder of this file: `VoltSight.Infrastructure.Services`.                             |
| 8       | Documentation comment, shown in Visual Studio and in the API docs.                                |
| 9       | No dependencies.                                                                                  |
| 11      | 1 JD = 1000 fils.                                                                                 |
| 13      | The public method.                                                                                |
| 15      | Step 1 of the report (current − previous reading) was done in Step 3.                             |
| 16      | The tiers of this category.                                                                       |
| 17      | Split the kWh over them.                                                                          |
| 18      | Their sum.                                                                                        |
| 20      | Only for categories that have them.                                                               |
| 21      | The flag comes from the `subscriber_category` table. `Math.Min`: never more than the bill itself. |
| 22      | After the deduction.                                                                              |
| 23      | For categories with a ceiling:                                                                    |
| 24      | the price of the same kWh without subsidy,                                                        |
| 25      | otherwise null.                                                                                   |
| 26      | Is the bill higher than that? Comparing with null gives false.                                    |
| 27      | Then:                                                                                             |
| 28      | pay only the non-subsidized price.                                                                |
| 30      | The rule for percentages.                                                                         |
| 31      | For each extra charge:                                                                            |
| 32      | always in the same order,                                                                         |
| 33      | calculate the amount,                                                                             |
| 34      | a percentage of the bill or a fixed amount,                                                       |
| 35      | as a list.                                                                                        |
| 36      | Their sum.                                                                                        |
| 38      | The result:                                                                                       |
| 39      | energy part and ceiling,                                                                          |
| 40      | charges, final amount and next tier.                                                              |
| 43      | **The tiers of one category, in order.**                                                          |
| 45      | Filter and sort.                                                                                  |
| 46      | Usually there are some.                                                                           |
| 47      | Return them.                                                                                      |
| 48      | Cannot happen: a tariff without them cannot be activated.                                         |
| 51      | Documentation comment, shown in Visual Studio and in the API docs.                                |
| 52      | **Split the kWh over the tiers.**                                                                 |
| 54      | The result.                                                                                       |
| 55      | Running total, not rounded.                                                                       |
| 56      | Running total, rounded.                                                                           |
| 57      | Every tier that is reached. A tier that starts at 300 is reached above 300.                       |
| 59      | The kWh between the tier's start and its end (or the last kWh).                                   |
| 61      | Section 2.4: round once, at the end.                                                              |
| 62      | kWh × fils ÷ 1000 = JD.                                                                           |
| 63      | This line gets what is missing to the rounded total.                                              |
| 64      | Remember it.                                                                                      |
| 66      | Add the line:                                                                                     |
| 67      | all its values.                                                                                   |
| 69      | Done.                                                                                             |
| 72–75   | Documentation comment.                                                                            |
| 76      | **The fixed deduction.**                                                                          |
| 78      | 200.5 → 201.                                                                                      |
| 79      | Look for the range                                                                                |
| 80      | that contains this number,                                                                        |
| 81      | or 0 if there is none (e.g. below 51 kWh).                                                        |
| 84      | Documentation comment, shown in Visual Studio and in the API docs.                                |
| 85      | **FR-16.**                                                                                        |
| 87      | The last tier that is reached.                                                                    |
| 88      | At 0 kWh none is reached (−1), so take the first.                                                 |
| 89      | The last tier?                                                                                    |
| 90      | Then there is no next one.                                                                        |
| 92      | The tier after it.                                                                                |
| 93      | Its start minus the use = kWh left.                                                               |
| 96      | 3 decimals; half a fils is rounded up.                                                            |

### `VoltsightCore/Services/ITariffValidator.cs`

The structure checks of UC-10 as an interface.

```csharp
 1  using VoltSight.Core.Entities;
 2
 3  namespace VoltSight.Core.Services;
 4
 5  /// <summary>UC-10: checks that a tariff is complete, so a bill can be calculated for every category and any kWh.</summary>
 6  public interface ITariffValidator
 7  {
 8      /// <summary>One message per problem; empty when the tariff is complete.</summary>
 9      IReadOnlyList<string> FindErrors(TariffVersion tariff, IReadOnlyList<SubscriberCategory> categories);
10  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.Entities`.            |
| 3       | The logical folder of this file: `VoltSight.Core.Services`.        |
| 5       | Documentation comment, shown in Visual Studio and in the API docs. |
| 6       | One method.                                                        |
| 8       | Documentation comment, shown in Visual Studio and in the API docs. |
| 9       | Returns sentences that the administrator can read.                 |

### `voltsigtInfra/Services/TariffValidator.cs`

Finds everything that would make a bill wrong or impossible.

```csharp
 1  using System.Globalization;
 2  using VoltSight.Core.Entities;
 3  using VoltSight.Core.Services;
 4
 5  namespace VoltSight.Infrastructure.Services;
 6
 7  /// <summary>The structure checks of UC-10, step 3.</summary>
 8  public class TariffValidator : ITariffValidator
 9  {
10      public IReadOnlyList<string> FindErrors(TariffVersion tariff, IReadOnlyList<SubscriberCategory> categories)
11      {
12          var errors = new List<string>();
13          foreach (var category in categories.OrderBy(c => c.CategoryCode))
14          {
15              var tiers = tariff.Tiers.Where(t => t.CategoryCode == category.CategoryCode).OrderBy(t => t.TierNo).ToList();
16              var deductions = tariff.Deductions.Where(d => d.CategoryCode == category.CategoryCode).OrderBy(d => d.MinKwh).ToList();
17              errors.AddRange(TierErrors(tiers)
18                  .Concat(DeductionErrors(deductions, category.HasFixedDeduction))
19                  .Select(e => $"{category.CategoryCode}: {e}"));
20          }
21          return errors;
22      }
23
24      private static IEnumerable<string> TierErrors(List<TariffTier> tiers)
25      {
26          if (tiers.Count == 0)
27          {
28              yield return "there are no tiers.";
29              yield break;
30          }
31
32          if (tiers[0].LowerKwh != 0)
33              yield return "the first tier must start at 0 kWh.";
34          if (tiers[^1].UpperKwh is not null)
35              yield return "the last tier must be unlimited (upperKwh = null).";
36
37          for (var i = 0; i < tiers.Count; i++)
38          {
39              if (tiers[i].TierNo != i + 1)
40                  yield return $"tier numbers must be 1, 2, 3 and so on (found {tiers[i].TierNo} in place {i + 1}).";
41              if (i == 0)
42                  continue;
43
44              var (end, start) = (tiers[i - 1].UpperKwh, tiers[i].LowerKwh);
45              if (end is null)
46                  yield return $"tier {tiers[i - 1].TierNo} is unlimited but is not the last tier.";
47              else if (end < start)
48                  yield return $"tiers have a gap between {Format(end.Value)} and {Format(start)} kWh.";
49              else if (end > start)
50                  yield return $"tiers overlap between {Format(start)} and {Format(end.Value)} kWh.";
51          }
52      }
53
54      private static IEnumerable<string> DeductionErrors(List<SubsidyDeduction> deductions, bool allowed)
55      {
56          if (deductions.Count > 0 && !allowed)
57              yield return "this category has no fixed deduction.";
58          if (deductions.Any(d => d.MinKwh % 1 != 0 || d.MaxKwh % 1 != 0))
59              yield return "deduction ranges must be in whole kWh.";
60
61          for (var i = 1; i < deductions.Count; i++)
62          {
63              if (deductions[i].MinKwh <= deductions[i - 1].MaxKwh)
64                  yield return $"deduction ranges overlap at {Format(deductions[i].MinKwh)} kWh.";
65          }
66      }
67
68      private static string Format(decimal kwh) => kwh.ToString("0.###", CultureInfo.InvariantCulture);
69  }
```

| Line(s) | Explanation                                                           |
| ------- | --------------------------------------------------------------------- |
| 1       | Gives access to the types in `System.Globalization`.                  |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.               |
| 3       | Gives access to the types in `VoltSight.Core.Services`.               |
| 5       | The logical folder of this file: `VoltSight.Infrastructure.Services`. |
| 7       | Documentation comment, shown in Visual Studio and in the API docs.    |
| 8       | No dependencies.                                                      |
| 10      | The public method.                                                    |
| 12      | The messages.                                                         |
| 13      | Every category needs its own tiers.                                   |
| 15      | Tiers of the category.                                                |
| 16      | Deductions of the category.                                           |
| 17      | Collect the problems                                                  |
| 18      | of both,                                                              |
| 19      | with the category name in front.                                      |
| 21      | Empty = fine.                                                         |
| 24      | **Tier checks.** `yield return` adds one message to the result.       |
| 26      | No tiers at all:                                                      |
| 28      | report it                                                             |
| 29      | and stop; the other checks need tiers.                                |
| 32      | The first kWh must have a price.                                      |
| 33      | Message.                                                              |
| 34      | `^1` is the last one. Any use must have a price.                      |
| 35      | Message.                                                              |
| 37      | Every tier:                                                           |
| 39      | numbered 1, 2, 3…?                                                    |
| 40      | Message.                                                              |
| 41      | The first tier has no tier before it.                                 |
| 42      | Next one.                                                             |
| 44      | End of the previous tier, start of this one.                          |
| 45      | Unlimited tiers cannot be followed by another.                        |
| 46      | Message.                                                              |
| 47      | Some kWh have no price:                                               |
| 48      | gap.                                                                  |
| 49      | Some kWh have two prices:                                             |
| 50      | overlap.                                                              |
| 54      | **Deduction checks.**                                                 |
| 56      | It would be ignored in the calculation, so tell the administrator.    |
| 57      | Message.                                                              |
| 58      | The calculation uses whole kWh.                                       |
| 59      | Message.                                                              |
| 61      | Neighbouring ranges:                                                  |
| 63      | start before the previous one ends?                                   |
| 64      | Message.                                                              |
| 68      | 300.000 → “300”.                                                      |

### `VoltsightCore/DTOs/Bills/BillEstimateResponse.cs`

The full bill, as the app receives it.

```csharp
 1  namespace VoltSight.Core.DTOs.Bills;
 2
 3  /// <summary>FR-13 to FR-16: a full bill. BillId and MeterId are null when the bill is not saved (calculator).</summary>
 4  public record BillEstimateResponse(
 5      long? BillId,
 6      long? MeterId,
 7      DateOnly PeriodStart,
 8      DateOnly PeriodEnd,
 9      bool IsProjection,
10      string CategoryCode,
11      BillTariff Tariff,
12      decimal TotalKwh,
13      IReadOnlyList<BillLineResponse> Lines,
14      decimal EnergyJd,
15      decimal DeductionJd,
16      BillCeiling Ceiling,
17      IReadOnlyList<BillCharge> OtherCharges,
18      decimal OtherChargesJd,
19      decimal TotalJd,
20      NextTier? NextTier,
21      string Disclaimer);
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Bills`.      |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | Immutable class with the fields below.                             |
| 5       | Null in the calculator and before the first reading of the month.  |
| 6       | Null in the calculator.                                            |
| 7       | First day of the month.                                            |
| 8       | Last day.                                                          |
| 9       | False here; true for forecasts (Step 6).                           |
| 10      | The price group.                                                   |
| 11      | The tariff used.                                                   |
| 12      | kWh of the month.                                                  |
| 13      | FR-15.                                                             |
| 14      | Sum of the lines.                                                  |
| 15–16   | FR-14.                                                             |
| 17      | Extra charges.                                                     |
| 18      | Their sum.                                                         |
| 19      | Amount to pay.                                                     |
| 20      | FR-16.                                                             |
| 21      | NFR-06.                                                            |

### `VoltsightCore/DTOs/Bills/BillListItemResponse.cs`

One row of the bill history.

```csharp
 1  namespace VoltSight.Core.DTOs.Bills;
 2
 3  /// <summary>One row of the bill history. IsComplete is true when the readings cover the whole month.</summary>
 4  public record BillListItemResponse(
 5      long BillId,
 6      DateOnly PeriodStart,
 7      DateOnly PeriodEnd,
 8      decimal TotalKwh,
 9      decimal TotalJd,
10      bool IsProjection,
11      bool IsComplete);
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Bills`.      |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | Fewer fields than a full bill.                                     |
| 5       | To open the full bill.                                             |
| 6       | The month.                                                         |
| 7       | Its last day.                                                      |
| 8       | Use.                                                               |
| 9       | Amount.                                                            |
| 10      | False: forecasts are not in the history.                           |
| 11      | Will the bill still grow?                                          |

### `VoltsightCore/DTOs/Bills/BillSummary.cs`

UC-04: the short bill in the answer to a new reading.

```csharp
1  namespace VoltSight.Core.DTOs.Bills;
2
3  /// <summary>UC-04: the current month's bill in short. RemainingKwhInTier is null in the last tier.</summary>
4  public record BillSummary(decimal TotalJd, int CurrentTierNo, decimal? RemainingKwhInTier);
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Bills`.      |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | Three values for a small card in the app.                          |

### `VoltsightCore/DTOs/Bills/CalculateBillRequest.cs`

Body of the bill calculator.

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2
 3  namespace VoltSight.Core.DTOs.Bills;
 4
 5  /// <summary>"What if I use X kWh in a month?"</summary>
 6  public class CalculateBillRequest
 7  {
 8      [Required, StringLength(30)]
 9      public string CategoryCode { get; set; } = null!;
10
11      [Required, Range(typeof(decimal), "0", "1000000", ParseLimitsInInvariantCulture = true)]
12      public decimal? Kwh { get; set; }
13
14      /// <summary>Any day of the month to calculate. Default: today.</summary>
15      public DateOnly? Date { get; set; }
16  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The validation attributes.                                         |
| 3       | The logical folder of this file: `VoltSight.Core.DTOs.Bills`.      |
| 5       | Documentation comment, shown in Visual Studio and in the API docs. |
| 6       | Three fields.                                                      |
| 8       | Required text.                                                     |
| 9       | Which prices.                                                      |
| 11      | 0 to 1 million kWh.                                                |
| 12      | `?` with `[Required]`: a missing value is an error and not 0.      |
| 14      | Documentation comment, shown in Visual Studio and in the API docs. |
| 15      | Which month; today if not sent.                                    |

### `VoltsightCore/DTOs/Consumption/MonthlyUsage.cs`

Input of the saved bills.

```csharp
1  namespace VoltSight.Core.DTOs.Consumption;
2
3  /// <summary>What one meter used in one month; the input of a bill. Not sent to the app.</summary>
4  public record MonthlyUsage(long MeterId, string CategoryCode, DateOnly Month, decimal Kwh);
```

| Line(s) | Explanation                                                         |
| ------- | ------------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Consumption`. |
| 3       | Documentation comment, shown in Visual Studio and in the API docs.  |
| 4       | One meter, one month, its category and kWh.                         |

### `VoltsightCore/DTOs/Readings/ReadingResult.cs`

`BillSummary` is added to the answer of Step 3.

```csharp
1  using VoltSight.Core.DTOs.Bills;
2
3  namespace VoltSight.Core.DTOs.Readings;
4
5  /// <summary>
6  /// Answer to "add reading". ConsumptionSinceLastKwh is null for the first reading and after a meter replacement.
7  /// MonthToDateKwh and BillSummary are for the current month in Jordan. BillSummary is null when no tariff is in force.
8  /// </summary>
9  public record ReadingResult(ReadingResponse Reading, decimal? ConsumptionSinceLastKwh, decimal MonthToDateKwh, BillSummary? BillSummary);
```

| Line(s) | Explanation                                                      |
| ------- | ---------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Bills`.        |
| 3       | The logical folder of this file: `VoltSight.Core.DTOs.Readings`. |
| 5–8     | Documentation comment.                                           |
| 9       | The last value is new.                                           |

### `VoltsightCore/Repositories/IBillEstimateRepository.cs`

The bill queries.

```csharp
 1  using VoltSight.Core.Entities;
 2  using VoltSight.Core.Repositories.Base;
 3
 4  namespace VoltSight.Core.Repositories;
 5
 6  /// <summary>Data access for <see cref="BillEstimate"/>. Actual bills have IsProjection = false; forecasts come in Step 6.</summary>
 7  public interface IBillEstimateRepository : IRepository<BillEstimate>
 8  {
 9      /// <summary>The bill with its meter, only if the meter belongs to the user.</summary>
10      Task<BillEstimate?> GetByUserAsync(long userId, long billId, CancellationToken ct = default);
11
12      /// <summary>The actual bill of the month that starts on <paramref name="month"/>.</summary>
13      Task<BillEstimate?> GetActualAsync(long meterId, DateOnly month, CancellationToken ct = default);
14
15      /// <summary>The actual bills of a year, newest first.</summary>
16      Task<IReadOnlyList<BillEstimate>> ListActualAsync(long meterId, int year, CancellationToken ct = default);
17
18      /// <summary>
19      /// Actual bills with their lines, tracked, so that changes to them are saved.
20      /// Null means: of all meters / from the beginning.
21      /// </summary>
22      Task<IReadOnlyList<BillEstimate>> ListActualForUpdateAsync(long? meterId, DateOnly? from, CancellationToken ct = default);
23  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.Entities`.            |
| 2       | Gives access to the types in `VoltSight.Core.Repositories.Base`.   |
| 4       | The logical folder of this file: `VoltSight.Core.Repositories`.    |
| 6       | Documentation comment, shown in Visual Studio and in the API docs. |
| 7       | Keeps the shared operations.                                       |
| 9       | Documentation comment, shown in Visual Studio and in the API docs. |
| 10      | For one bill; checks the owner.                                    |
| 12      | Documentation comment, shown in Visual Studio and in the API docs. |
| 13      | For the current month.                                             |
| 15      | Documentation comment, shown in Visual Studio and in the API docs. |
| 16      | For the history.                                                   |
| 18–21   | Documentation comment.                                             |
| 22      | For saving.                                                        |

### `voltsigtInfra/Repositories/BillEstimateRepository.cs`

Implements them.

```csharp
 1  using Microsoft.EntityFrameworkCore;
 2  using VoltSight.Core.Entities;
 3  using VoltSight.Core.Repositories;
 4  using VoltSight.Infrastructure.Data;
 5  using VoltSight.Infrastructure.Repositories.Base;
 6
 7  namespace VoltSight.Infrastructure.Repositories;
 8
 9  public class BillEstimateRepository(VoltSightDbContext db) : Repository<BillEstimate>(db), IBillEstimateRepository
10  {
11      private IQueryable<BillEstimate> Actual => Set.Where(b => !b.IsProjection);
12
13      public Task<BillEstimate?> GetByUserAsync(long userId, long billId, CancellationToken ct = default) =>
14          Set.AsNoTracking()
15              .Include(b => b.Meter)
16              .FirstOrDefaultAsync(b => b.BillId == billId && b.Meter.UserId == userId, ct);
17
18      public Task<BillEstimate?> GetActualAsync(long meterId, DateOnly month, CancellationToken ct = default) =>
19          Actual.AsNoTracking().FirstOrDefaultAsync(b => b.MeterId == meterId && b.PeriodStart == month, ct);
20
21      public async Task<IReadOnlyList<BillEstimate>> ListActualAsync(long meterId, int year, CancellationToken ct = default) =>
22          await Actual.AsNoTracking()
23              .Where(b => b.MeterId == meterId && b.PeriodStart.Year == year)
24              .OrderByDescending(b => b.PeriodStart)
25              .ToListAsync(ct);
26
27      public async Task<IReadOnlyList<BillEstimate>> ListActualForUpdateAsync(long? meterId, DateOnly? from, CancellationToken ct = default) =>
28          await Actual
29              .Include(b => b.Lines)
30              .Where(b => (meterId == null || b.MeterId == meterId) && (from == null || b.PeriodStart >= from))
31              .ToListAsync(ct);
32  }
```

| Line(s) | Explanation                                                                |
| ------- | -------------------------------------------------------------------------- |
| 1       | Gives access to the types in `Microsoft.EntityFrameworkCore`.              |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.                    |
| 3       | Gives access to the types in `VoltSight.Core.Repositories`.                |
| 4       | Gives access to the types in `VoltSight.Infrastructure.Data`.              |
| 5       | Gives access to the types in `VoltSight.Infrastructure.Repositories.Base`. |
| 7       | The logical folder of this file: `VoltSight.Infrastructure.Repositories`.  |
| 9       | Shared operations from the base class.                                     |
| 11      | Leaves out forecasts.                                                      |
| 13      | **One bill.**                                                              |
| 14      | Read-only.                                                                 |
| 15      | With its meter (category, owner).                                          |
| 16      | Another user's bill is simply not found.                                   |
| 18      | **The bill of a month.**                                                   |
| 19      | Read-only.                                                                 |
| 21      | **The bills of a year.**                                                   |
| 22      | Read-only.                                                                 |
| 23      | One meter, one year.                                                       |
| 24      | Newest first.                                                              |
| 25      | Runs it.                                                                   |
| 27      | **For saving.**                                                            |
| 28      | No `AsNoTracking`: changes are saved.                                      |
| 29      | With the lines.                                                            |
| 30      | A filter that is null is ignored.                                          |
| 31      | Runs it.                                                                   |

### `VoltsightCore/Repositories/IDailyConsumptionRepository.cs`

One query is added to the Step 3 file.

```csharp
16      /// <summary>The total of every month that has data. Null means: of all meters / from the beginning.</summary>
17      Task<IReadOnlyList<MonthlyUsage>> ListMonthlyUsageAsync(long? meterId, DateOnly? from, CancellationToken ct = default);
18  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 16      | Documentation comment, shown in Visual Studio and in the API docs. |
| 17      | kWh per meter and month.                                           |

### `voltsigtInfra/Repositories/DailyConsumptionRepository.cs`

The new query. The rest is explained in Step 3.

```csharp
21      public async Task<IReadOnlyList<MonthlyUsage>> ListMonthlyUsageAsync(long? meterId, DateOnly? from, CancellationToken ct = default)
22      {
23          var months = await Set
24              .Where(d => (meterId == null || d.MeterId == meterId) && (from == null || d.Day >= from))
25              .Join(Db.Set<Meter>(), d => d.MeterId, m => m.MeterId, (d, m) => new { d.MeterId, m.CategoryCode, d.Day, d.Kwh })
26              .GroupBy(x => new { x.MeterId, x.CategoryCode, x.Day.Year, x.Day.Month })
27              .Select(g => new { g.Key, Kwh = g.Sum(x => x.Kwh) })
28              .ToListAsync(ct);
29
30          return months
31              .Select(x => new MonthlyUsage(x.Key.MeterId, x.Key.CategoryCode, new DateOnly(x.Key.Year, x.Key.Month, 1), x.Kwh))
32              .ToList();
33      }
```

| Line(s) | Explanation                                         |
| ------- | --------------------------------------------------- |
| 21      | The whole calculation runs in PostgreSQL.           |
| 23      | Start with the daily values.                        |
| 24      | One meter or all; from a day or from the beginning. |
| 25      | Add the meter's category.                           |
| 26      | One group per meter and month.                      |
| 27      | The sum of each.                                    |
| 28      | Runs it.                                            |
| 30      | Convert                                             |
| 31      | to the record,                                      |
| 32      | as a list.                                          |

### `voltsigtInfra/Repositories/MeterRepository.cs`

One word changes in `LockAsync` of Step 3.

```csharp
26      public Task LockAsync(long meterId, CancellationToken ct = default) =>
27          Db.Database.ExecuteSqlAsync($"SELECT 1 FROM public.meter WHERE meter_id = {meterId} FOR NO KEY UPDATE", ct);
```

| Line(s) | Explanation                                                                                                                                                                                 |
| ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 26      | Still: one change at a time per meter.                                                                                                                                                      |
| 27      | `FOR NO KEY UPDATE` instead of `FOR UPDATE`: it no longer blocks saving a bill that refers to the meter. Otherwise a new reading and a tariff activation could wait for each other forever. |

### `VoltsightCore/Repositories/ITariffVersionRepository.cs`

The tariff queries and locks.

```csharp
 1  using VoltSight.Core.Entities;
 2  using VoltSight.Core.Repositories.Base;
 3
 4  namespace VoltSight.Core.Repositories;
 5
 6  /// <summary>
 7  /// Data access for <see cref="TariffVersion"/>. "Published" means ACTIVE or ARCHIVED: an archived version
 8  /// is still used for the months before its EffectiveTo.
 9  /// </summary>
10  public interface ITariffVersionRepository : IRepository<TariffVersion>
11  {
12      /// <summary>The published version of that day with its tiers, deductions and charges, or null.</summary>
13      Task<TariffVersion?> GetInForceAsync(DateOnly day, CancellationToken ct = default);
14
15      /// <summary>One version with its tiers, deductions and charges, tracked, so that changes to it are saved.</summary>
16      Task<TariffVersion?> GetWithDetailsAsync(long versionId, CancellationToken ct = default);
17
18      /// <summary>All published versions with their tiers, deductions and charges.</summary>
19      Task<IReadOnlyList<TariffVersion>> ListPublishedAsync(CancellationToken ct = default);
20
21      /// <summary>All versions, newest first, without details.</summary>
22      Task<IReadOnlyList<TariffVersion>> ListNewestFirstAsync(CancellationToken ct = default);
23
24      /// <summary>
25      /// For a transaction that changes tariffs: other changes and bill calculations wait until it ends.
26      /// Call it before reading the tariff.
27      /// </summary>
28      Task LockForChangeAsync(CancellationToken ct = default);
29
30      /// <summary>
31      /// For a transaction that calculates bills: a tariff cannot be activated until it ends.
32      /// Transactions that calculate bills do not wait for each other.
33      /// </summary>
34      Task LockForBillsAsync(CancellationToken ct = default);
35  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.Entities`.            |
| 2       | Gives access to the types in `VoltSight.Core.Repositories.Base`.   |
| 4       | The logical folder of this file: `VoltSight.Core.Repositories`.    |
| 6–9     | Documentation comment.                                             |
| 10      | Keeps the shared operations.                                       |
| 12      | Documentation comment, shown in Visual Studio and in the API docs. |
| 13      | Which tariff on a day?                                             |
| 15      | Documentation comment, shown in Visual Studio and in the API docs. |
| 16      | One version.                                                       |
| 18      | Documentation comment, shown in Visual Studio and in the API docs. |
| 19      | For saving bills of many months.                                   |
| 21      | Documentation comment, shown in Visual Studio and in the API docs. |
| 22      | For the admin list.                                                |
| 24–27   | Documentation comment.                                             |
| 28      | Used by the admin service.                                         |
| 30–33   | Documentation comment.                                             |
| 34      | Used by the bill updater.                                          |

### `voltsigtInfra/Repositories/TariffVersionRepository.cs`

Implements them.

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
10  public class TariffVersionRepository(VoltSightDbContext db) : Repository<TariffVersion>(db), ITariffVersionRepository
11  {
12      private IQueryable<TariffVersion> WithDetails => Set
13          .Include(v => v.Tiers)
14          .Include(v => v.Deductions)
15          .Include(v => v.OtherCharges)
16          .AsSplitQuery();
17
18      private IQueryable<TariffVersion> Published => WithDetails.AsNoTracking().Where(v => v.Status != TariffStatuses.Draft);
19
20      public Task<TariffVersion?> GetInForceAsync(DateOnly day, CancellationToken ct = default) =>
21          Published
22              .OrderBy(v => v.VersionId)
23              .FirstOrDefaultAsync(v => v.EffectiveFrom <= day && (v.EffectiveTo == null || v.EffectiveTo > day), ct);
24
25      public Task<TariffVersion?> GetWithDetailsAsync(long versionId, CancellationToken ct = default) =>
26          WithDetails.OrderBy(v => v.VersionId).FirstOrDefaultAsync(v => v.VersionId == versionId, ct);
27
28      public async Task<IReadOnlyList<TariffVersion>> ListPublishedAsync(CancellationToken ct = default) =>
29          await Published.ToListAsync(ct);
30
31      public async Task<IReadOnlyList<TariffVersion>> ListNewestFirstAsync(CancellationToken ct = default) =>
32          await Set.AsNoTracking()
33              .OrderByDescending(v => v.EffectiveFrom).ThenByDescending(v => v.VersionId)
34              .ToListAsync(ct);
35
36      public Task LockForChangeAsync(CancellationToken ct = default) =>
37          Db.Database.ExecuteSqlAsync($"SELECT 1 FROM public.tariff_version FOR UPDATE", ct);
38
39      public Task LockForBillsAsync(CancellationToken ct = default) =>
40          Db.Database.ExecuteSqlAsync($"SELECT 1 FROM public.tariff_version FOR SHARE", ct);
41  }
```

| Line(s) | Explanation                                                                |
| ------- | -------------------------------------------------------------------------- |
| 1       | Gives access to the types in `Microsoft.EntityFrameworkCore`.              |
| 2       | Gives access to the types in `VoltSight.Core.Constants`.                   |
| 3       | Gives access to the types in `VoltSight.Core.Entities`.                    |
| 4       | Gives access to the types in `VoltSight.Core.Repositories`.                |
| 5       | Gives access to the types in `VoltSight.Infrastructure.Data`.              |
| 6       | Gives access to the types in `VoltSight.Infrastructure.Repositories.Base`. |
| 8       | The logical folder of this file: `VoltSight.Infrastructure.Repositories`.  |
| 10      | Shared operations from the base class.                                     |
| 12      | A version with everything in it:                                           |
| 13      | tiers,                                                                     |
| 14      | deductions,                                                                |
| 15      | charges,                                                                   |
| 16      | in separate queries, so rows are not multiplied.                           |
| 18      | Active or archived, read-only.                                             |
| 20      | **The tariff of a day.**                                                   |
| 21      | Drafts never count.                                                        |
| 22      | A fixed order for “first”.                                                 |
| 23      | Started, and not ended yet.                                                |
| 25      | **One version.**                                                           |
| 26      | Tracked, so it can be changed.                                             |
| 28      | **All published versions.**                                                |
| 29      | Runs it.                                                                   |
| 31      | **The admin list.**                                                        |
| 32      | Read-only, without details.                                                |
| 33      | Newest first.                                                              |
| 34      | Runs it.                                                                   |
| 36      | **Exclusive lock.**                                                        |
| 37      | `FOR UPDATE`: everyone else waits.                                         |
| 39      | **Shared lock.**                                                           |
| 40      | `FOR SHARE`: many bill calculations at once, but no activation in between. |

### `VoltsightCore/Services/IBillUpdater.cs`

Saving bills is separate from showing them. `MeterService` can use this class without a circular dependency.

```csharp
 1  namespace VoltSight.Core.Services;
 2
 3  /// <summary>
 4  /// Keeps the saved bills correct: one bill per meter and month with consumption.
 5  /// Call it inside the transaction that made the change, after saving the change.
 6  /// </summary>
 7  public interface IBillUpdater
 8  {
 9      /// <summary>After a change to the meter's readings or category.</summary>
10      Task UpdateMeterAsync(long meterId, CancellationToken ct = default);
11
12      /// <summary>After a new tariff: the bills of all meters from that month on. Earlier bills are not touched.</summary>
13      Task UpdateAllFromAsync(DateOnly month, CancellationToken ct = default);
14  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.Services`.        |
| 3–6     | Documentation comment.                                             |
| 7       | Two situations:                                                    |
| 9       | Documentation comment, shown in Visual Studio and in the API docs. |
| 10      | one meter, all months;                                             |
| 12      | Documentation comment, shown in Visual Studio and in the API docs. |
| 13      | all meters, from one month on.                                     |

### `voltsigtInfra/Services/BillUpdater.cs`

Makes the saved bills match the consumption.

```csharp
 1  using VoltSight.Core.DTOs.Bills;
 2  using VoltSight.Core.Entities;
 3  using VoltSight.Core.Extensions;
 4  using VoltSight.Core.Repositories;
 5  using VoltSight.Core.Repositories.Base;
 6  using VoltSight.Core.Services;
 7
 8  namespace VoltSight.Infrastructure.Services;
 9
10  /// <summary>UC-04, step 4: saves the bill of every month that has consumption.</summary>
11  public class BillUpdater(
12      IBillEstimateRepository bills,
13      IDailyConsumptionRepository consumption,
14      ITariffVersionRepository tariffs,
15      ISubscriberCategoryRepository categories,
16      IBillCalculator calculator,
17      IUnitOfWork unitOfWork) : IBillUpdater
18  {
19      public Task UpdateMeterAsync(long meterId, CancellationToken ct = default) => UpdateAsync(meterId, null, ct);
20
21      public Task UpdateAllFromAsync(DateOnly month, CancellationToken ct = default) => UpdateAsync(null, month, ct);
22
23      private async Task UpdateAsync(long? meterId, DateOnly? from, CancellationToken ct)
24      {
25          await tariffs.LockForBillsAsync(ct);
26
27          var published = await tariffs.ListPublishedAsync(ct);
28          var categoryByCode = (await categories.ListAllAsync(ct)).ToDictionary(c => c.CategoryCode);
29          var usage = await consumption.ListMonthlyUsageAsync(meterId, from, ct);
30          var saved = (await bills.ListActualForUpdateAsync(meterId, from, ct)).ToDictionary(b => (b.MeterId, b.PeriodStart));
31
32          foreach (var month in usage)
33          {
34              // The tariff of the month decides, so a new tariff does not change older bills.
35              var tariff = published.FirstOrDefault(v =>
36                  v.EffectiveFrom <= month.Month && (v.EffectiveTo is null || v.EffectiveTo > month.Month));
37              if (tariff is null)
38                  continue;
39
40              if (!saved.Remove((month.MeterId, month.Month), out var bill))
41              {
42                  bill = new BillEstimate { MeterId = month.MeterId, PeriodStart = month.Month, PeriodEnd = month.Month.EndOfMonth() };
43                  await bills.AddAsync(bill, ct);
44              }
45              Apply(bill, tariff, calculator.Calculate(tariff, categoryByCode[month.CategoryCode], month.Kwh));
46          }
47
48          // What is left has no consumption any more, e.g. after a reading was deleted.
49          foreach (var bill in saved.Values)
50              bills.Remove(bill);
51
52          await unitOfWork.SaveChangesAsync(ct);
53      }
54
55      /// <summary>Copies the result to the bill. Values that did not change are not written again.</summary>
56      private static void Apply(BillEstimate bill, TariffVersion tariff, BillCalculation result)
57      {
58          bill.VersionId = tariff.VersionId;
59          bill.TotalKwh = result.TotalKwh;
60          bill.DeductionJd = result.DeductionJd;
61          bill.TotalJd = result.TotalJd;
62
63          var existing = bill.Lines.ToDictionary(l => l.LineNo);
64          foreach (var line in result.Lines)
65          {
66              if (!existing.Remove(line.LineNo, out var target))
67              {
68                  target = new BillLine { LineNo = line.LineNo };
69                  bill.Lines.Add(target);
70              }
71              target.TierNo = line.TierNo;
72              target.Kwh = line.Kwh;
73              target.RateFils = line.RateFils;
74              target.AmountJd = line.AmountJd;
75          }
76          foreach (var line in existing.Values)
77              bill.Lines.Remove(line);
78      }
79  }
```

| Line(s) | Explanation                                                           |
| ------- | --------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Bills`.             |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.               |
| 3       | Gives access to the types in `VoltSight.Core.Extensions`.             |
| 4       | Gives access to the types in `VoltSight.Core.Repositories`.           |
| 5       | Gives access to the types in `VoltSight.Core.Repositories.Base`.      |
| 6       | Gives access to the types in `VoltSight.Core.Services`.               |
| 8       | The logical folder of this file: `VoltSight.Infrastructure.Services`. |
| 10      | Documentation comment, shown in Visual Studio and in the API docs.    |
| 11      | Dependencies arrive as interfaces.                                    |
| 12      | Saved bills.                                                          |
| 13      | kWh per month.                                                        |
| 14      | Tariffs.                                                              |
| 15      | Deduction and ceiling flags.                                          |
| 16      | The calculation.                                                      |
| 17      | Saves.                                                                |
| 19      | No start month.                                                       |
| 21      | No meter.                                                             |
| 23      | **Both use this method.**                                             |
| 25      | The tariffs cannot change until we are done.                          |
| 27      | All published tariffs.                                                |
| 28      | Categories by code.                                                   |
| 29      | What should be billed.                                                |
| 30      | What is saved now.                                                    |
| 32      | Every month with consumption:                                         |
| 34      | UC-10: old bills keep the old tariff.                                 |
| 35      | The tariff in force                                                   |
| 36      | on the first day of the month.                                        |
| 37      | None (e.g. before April 2022)?                                        |
| 38      | Then there is no bill.                                                |
| 40      | No bill saved yet? (If there is one, it is taken off the list.)       |
| 42      | Create it                                                             |
| 43      | and mark it as new.                                                   |
| 45      | Calculate and fill in.                                                |
| 48      | These bills have no consumption.                                      |
| 49      | Each of them:                                                         |
| 50      | delete it.                                                            |
| 52      | Writes everything.                                                    |
| 55      | Documentation comment, shown in Visual Studio and in the API docs.    |
| 56      | **Fill in one bill.**                                                 |
| 58      | The tariff used.                                                      |
| 59      | kWh.                                                                  |
| 60      | Deduction.                                                            |
| 61      | Total.                                                                |
| 63      | The lines saved now.                                                  |
| 64      | Every line that should exist:                                         |
| 66      | not there yet?                                                        |
| 68      | Create it                                                             |
| 69      | and add it.                                                           |
| 71      | Tier,                                                                 |
| 72      | kWh,                                                                  |
| 73      | price,                                                                |
| 74      | amount.                                                               |
| 76      | Lines that are no longer needed:                                      |
| 77      | delete them.                                                          |

### `voltsigtInfra/Mappings/BillMappings.cs`

Converts results and saved bills to answers.

```csharp
 1  using VoltSight.Core.Constants;
 2  using VoltSight.Core.DTOs.Bills;
 3  using VoltSight.Core.Entities;
 4  using VoltSight.Core.Extensions;
 5
 6  namespace VoltSight.Infrastructure.Mappings;
 7
 8  /// <summary>Converts bills to response DTOs.</summary>
 9  public static class BillMappings
10  {
11      public static BillEstimateResponse ToResponse(
12          this BillCalculation c, TariffVersion tariff, string categoryCode, DateOnly month,
13          long? billId = null, long? meterId = null, bool isProjection = false) => new(
14              billId,
15              meterId,
16              month.StartOfMonth(),
17              month.EndOfMonth(),
18              isProjection,
19              categoryCode,
20              new BillTariff(tariff.VersionId, tariff.Name, tariff.EffectiveFrom),
21              c.TotalKwh,
22              c.Lines,
23              c.EnergyJd,
24              c.DeductionJd,
25              c.Ceiling,
26              c.OtherCharges,
27              c.OtherChargesJd,
28              c.TotalJd,
29              c.NextTier,
30              BillTexts.Disclaimer);
31
32      public static BillListItemResponse ToListItem(this BillEstimate b, bool isComplete) =>
33          new(b.BillId, b.PeriodStart, b.PeriodEnd, b.TotalKwh, b.TotalJd, b.IsProjection, isComplete);
34  }
```

| Line(s) | Explanation                                                           |
| ------- | --------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.Constants`.              |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Bills`.             |
| 3       | Gives access to the types in `VoltSight.Core.Entities`.               |
| 4       | Gives access to the types in `VoltSight.Core.Extensions`.             |
| 6       | The logical folder of this file: `VoltSight.Infrastructure.Mappings`. |
| 8       | Documentation comment, shown in Visual Studio and in the API docs.    |
| 9       | Extension methods.                                                    |
| 11      | A full bill.                                                          |
| 12      | The result, the tariff, the category and any day of the month.        |
| 13      | Optional values for a saved bill.                                     |
| 14      | Copies the values:                                                    |
| 15      | meter,                                                                |
| 16      | first day,                                                            |
| 17      | last day,                                                             |
| 18      | actual or forecast,                                                   |
| 19      | category,                                                             |
| 20      | tariff,                                                               |
| 21      | kWh,                                                                  |
| 22      | tiers,                                                                |
| 23      | energy,                                                               |
| 24      | deduction,                                                            |
| 25      | ceiling,                                                              |
| 26      | charges,                                                              |
| 27      | their sum,                                                            |
| 28      | total,                                                                |
| 29      | next tier,                                                            |
| 30      | NFR-06.                                                               |
| 32      | A history row.                                                        |
| 33      | Copies 6 fields and `isComplete`.                                     |

### `VoltsightCore/Services/IBillEstimateService.cs`

What the API can do with bills.

```csharp
 1  using VoltSight.Core.DTOs.Bills;
 2  using VoltSight.Core.Entities;
 3  using VoltSight.Core.Services.Base;
 4
 5  namespace VoltSight.Core.Services;
 6
 7  /// <summary>FR-13 to FR-16 and UC-05: the bills of the user's meters.</summary>
 8  public interface IBillEstimateService : IBaseService<BillEstimate>
 9  {
10      /// <summary>The bill of the current month until today.</summary>
11      Task<BillEstimateResponse> GetCurrentAsync(long userId, long meterId, CancellationToken ct = default);
12
13      /// <summary>The current bill in short, or null when no tariff is in force.</summary>
14      Task<BillSummary?> GetCurrentSummaryAsync(long userId, long meterId, CancellationToken ct = default);
15
16      /// <summary>The bills of a year, newest first. Without a year: the current year.</summary>
17      Task<IReadOnlyList<BillListItemResponse>> ListAsync(long userId, long meterId, int? year, CancellationToken ct = default);
18
19      /// <summary>One bill, calculated with the tariff it was saved with.</summary>
20      Task<BillEstimateResponse> GetAsync(long userId, long billId, CancellationToken ct = default);
21
22      /// <summary>Calculates a bill without saving it.</summary>
23      Task<BillEstimateResponse> CalculateAsync(CalculateBillRequest request, CancellationToken ct = default);
24  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Bills`.          |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.            |
| 3       | Gives access to the types in `VoltSight.Core.Services.Base`.       |
| 5       | The logical folder of this file: `VoltSight.Core.Services`.        |
| 7       | Documentation comment, shown in Visual Studio and in the API docs. |
| 8       | Keeps the shared operations.                                       |
| 10      | Documentation comment, shown in Visual Studio and in the API docs. |
| 11      | Bill screen.                                                       |
| 13      | Documentation comment, shown in Visual Studio and in the API docs. |
| 14      | For `ReadingService`.                                              |
| 16      | Documentation comment, shown in Visual Studio and in the API docs. |
| 17      | History.                                                           |
| 19      | Documentation comment, shown in Visual Studio and in the API docs. |
| 20      | One bill.                                                          |
| 22      | Documentation comment, shown in Visual Studio and in the API docs. |
| 23      | “What if?”                                                         |

### `voltsigtInfra/Services/BillEstimateService.cs`

Shows bills.

```csharp
 1  using VoltSight.Core.Constants;
 2  using VoltSight.Core.DTOs.Bills;
 3  using VoltSight.Core.Entities;
 4  using VoltSight.Core.Exceptions;
 5  using VoltSight.Core.Extensions;
 6  using VoltSight.Core.Repositories;
 7  using VoltSight.Core.Repositories.Base;
 8  using VoltSight.Core.Services;
 9  using VoltSight.Infrastructure.Mappings;
10  using VoltSight.Infrastructure.Services.Base;
11
12  namespace VoltSight.Infrastructure.Services;
13
14  /// <summary>FR-13 to FR-16 and UC-05: shows bills. BillUpdater saves them.</summary>
15  public class BillEstimateService(
16      IBillEstimateRepository repository,
17      ITariffVersionRepository tariffs,
18      ISubscriberCategoryRepository categories,
19      IDailyConsumptionRepository consumption,
20      IReadingRepository readings,
21      IMeterService meters,
22      IBillCalculator calculator,
23      IConsumptionCalculator consumptionCalculator,
24      IJordanCalendar calendar,
25      IUnitOfWork unitOfWork)
26      : BaseService<BillEstimate>(repository, unitOfWork), IBillEstimateService
27  {
28      protected new IBillEstimateRepository Repository { get; } = repository;
29
30      public async Task<BillEstimateResponse> GetCurrentAsync(long userId, long meterId, CancellationToken ct = default) =>
31          await FindCurrentAsync(userId, meterId, ct) ?? throw NoTariff(calendar.Today);
32
33      public async Task<BillSummary?> GetCurrentSummaryAsync(long userId, long meterId, CancellationToken ct = default)
34      {
35          var bill = await FindCurrentAsync(userId, meterId, ct);
36          if (bill is null)
37              return null;
38
39          // Without a next tier it is the last tier used, or the only tier when nothing was used.
40          var currentTier = bill.NextTier?.CurrentTierNo ?? bill.Lines.LastOrDefault()?.TierNo ?? 1;
41          return new BillSummary(bill.TotalJd, currentTier, bill.NextTier?.RemainingKwh);
42      }
43
44      public async Task<IReadOnlyList<BillListItemResponse>> ListAsync(long userId, long meterId, int? year, CancellationToken ct = default)
45      {
46          await meters.GetOwnedAsync(userId, meterId, ct);
47
48          var bills = await Repository.ListActualAsync(meterId, year ?? calendar.Today.Year, ct);
49          var allReadings = await readings.ListByMeterAsync(meterId, ct);
50
51          return bills
52              .Select(b => b.ToListItem(consumptionCalculator.IsFullyCovered(
53                  allReadings, calendar.StartOf(b.PeriodStart), calendar.StartOf(b.PeriodEnd.AddDays(1)))))
54              .ToList();
55      }
56
57      public async Task<BillEstimateResponse> GetAsync(long userId, long billId, CancellationToken ct = default)
58      {
59          var bill = await Repository.GetByUserAsync(userId, billId, ct)
60              ?? throw new NotFoundException("The bill was not found.", ErrorCodes.BillNotFound);
61
62          // The foreign key guarantees that the tariff exists.
63          var tariff = (await tariffs.GetWithDetailsAsync(bill.VersionId, ct))!;
64          var result = calculator.Calculate(tariff, await GetCategoryAsync(bill.Meter.CategoryCode, ct), bill.TotalKwh);
65          return result.ToResponse(tariff, bill.Meter.CategoryCode, bill.PeriodStart, bill.BillId, bill.MeterId, bill.IsProjection);
66      }
67
68      public async Task<BillEstimateResponse> CalculateAsync(CalculateBillRequest request, CancellationToken ct = default)
69      {
70          var category = await GetCategoryAsync(request.CategoryCode, ct);
71          var month = (request.Date ?? calendar.Today).StartOfMonth();
72          var tariff = await tariffs.GetInForceAsync(month, ct) ?? throw NoTariff(month);
73          var kwh = Math.Round(request.Kwh!.Value, 3, MidpointRounding.AwayFromZero);
74          return calculator.Calculate(tariff, category, kwh).ToResponse(tariff, category.CategoryCode, month);
75      }
76
77      /// <summary>The bill of the current month, or null when no tariff is in force.</summary>
78      private async Task<BillEstimateResponse?> FindCurrentAsync(long userId, long meterId, CancellationToken ct)
79      {
80          var meter = await meters.GetOwnedAsync(userId, meterId, ct);
81          var month = calendar.Today.StartOfMonth();
82          if (await tariffs.GetInForceAsync(month, ct) is not { } tariff)
83              return null;
84
85          var kwh = (await consumption.ListPeriodAsync(meterId, month, month.EndOfMonth(), ct)).Sum(d => d.Kwh);
86          var saved = await Repository.GetActualAsync(meterId, month, ct);
87          return calculator.Calculate(tariff, await GetCategoryAsync(meter.CategoryCode, ct), kwh)
88              .ToResponse(tariff, meter.CategoryCode, month, saved?.BillId, meterId);
89      }
90
91      private async Task<SubscriberCategory> GetCategoryAsync(string code, CancellationToken ct) =>
92          await categories.GetByIdAsync([code], ct)
93          ?? throw new BusinessRuleException("The selected category does not exist.", ErrorCodes.InvalidReference);
94
95      private static ConflictException NoTariff(DateOnly day) =>
96          new($"No electricity tariff is in force for {day.Year:0000}-{day.Month:00}.", ErrorCodes.NoActiveTariff);
97  }
```

| Line(s) | Explanation                                                                  |
| ------- | ---------------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.Constants`.                     |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Bills`.                    |
| 3       | Gives access to the types in `VoltSight.Core.Entities`.                      |
| 4       | Gives access to the types in `VoltSight.Core.Exceptions`.                    |
| 5       | Gives access to the types in `VoltSight.Core.Extensions`.                    |
| 6       | Gives access to the types in `VoltSight.Core.Repositories`.                  |
| 7       | Gives access to the types in `VoltSight.Core.Repositories.Base`.             |
| 8       | Gives access to the types in `VoltSight.Core.Services`.                      |
| 9       | Gives access to the types in `VoltSight.Infrastructure.Mappings`.            |
| 10      | Gives access to the types in `VoltSight.Infrastructure.Services.Base`.       |
| 12      | The logical folder of this file: `VoltSight.Infrastructure.Services`.        |
| 14      | Documentation comment, shown in Visual Studio and in the API docs.           |
| 15      | Dependencies arrive as interfaces.                                           |
| 16      | Saved bills.                                                                 |
| 17      | Tariffs.                                                                     |
| 18      | Categories.                                                                  |
| 19      | kWh of this month.                                                           |
| 20      | To know whether a month is complete.                                         |
| 21      | Ownership check.                                                             |
| 22      | The calculation.                                                             |
| 23      | `IsFullyCovered` from Step 3.                                                |
| 24      | Today in Jordan.                                                             |
| 25      | Saves.                                                                       |
| 26      | Shared operations.                                                           |
| 28      | Its own repository type.                                                     |
| 30      | **Current bill.**                                                            |
| 31      | 409 when there is no tariff.                                                 |
| 33      | **Short version.**                                                           |
| 35      | The same bill.                                                               |
| 36      | No tariff:                                                                   |
| 37      | a reading can still be saved.                                                |
| 39      | Explains the next line.                                                      |
| 40      | Current tier.                                                                |
| 41      | Three values.                                                                |
| 44      | **History.**                                                                 |
| 46      | Ownership check.                                                             |
| 48      | This year if not given.                                                      |
| 49      | For `IsComplete`.                                                            |
| 51      | For each bill:                                                               |
| 52      | a row,                                                                       |
| 53      | complete if the readings cover the month,                                    |
| 54      | as a list.                                                                   |
| 57      | **One bill.**                                                                |
| 59      | Only my own.                                                                 |
| 60      | 404.                                                                         |
| 62      | So the `!` is safe.                                                          |
| 63      | The version stored with the bill.                                            |
| 64      | Calculate it again for the details (ceiling, next tier) that are not stored. |
| 65      | With its ids.                                                                |
| 68      | **Calculator.**                                                              |
| 70      | 400 if unknown.                                                              |
| 71      | The month to calculate.                                                      |
| 72      | 409 if there is none.                                                        |
| 73      | 3 decimals like a meter.                                                     |
| 74      | Nothing is saved.                                                            |
| 77      | Documentation comment, shown in Visual Studio and in the API docs.           |
| 78      | **Used by the first two methods.**                                           |
| 80      | Ownership check.                                                             |
| 81      | The 1st of this month in Jordan.                                             |
| 82      | No tariff?                                                                   |
| 83      | The caller decides what to do.                                               |
| 85      | kWh until now.                                                               |
| 86      | Only for the bill id.                                                        |
| 87      | Calculate                                                                    |
| 88      | and convert.                                                                 |
| 91      | Small helper.                                                                |
| 92      | Find by code,                                                                |
| 93      | or 400.                                                                      |
| 95      | Small helper.                                                                |
| 96      | Names the month, e.g. 2022-03.                                               |

### `voltsigtInfra/Services/DailyConsumptionService.cs`

Only the own helper `FirstOfMonth` is replaced by `StartOfMonth()`. First of the three places:

```csharp
26      public async Task<IReadOnlyList<DailyConsumptionResponse>> GetDailyAsync(long userId, long meterId, DateRangeQuery period, CancellationToken ct = default)
27      {
28          await meters.GetOwnedAsync(userId, meterId, ct);
29
30          var to = period.To ?? calendar.Today;
31          var from = period.From ?? to.StartOfMonth();
32          new DateRangeQuery { From = from, To = to }.EnsureValid();
33
34          return (await Repository.ListPeriodAsync(meterId, from, to, ct)).Select(d => d.ToResponse()).ToList();
35      }
```

| Line(s) | Explanation                          |
| ------- | ------------------------------------ |
| 26      | Unchanged.                           |
| 28      | Unchanged.                           |
| 30      | Unchanged.                           |
| 31      | **Changed:** uses the shared helper. |
| 32      | Unchanged.                           |
| 34      | Unchanged.                           |

### `voltsigtInfra/Services/ReadingService.cs`

After a reading the bill is updated too. The constructor gets `IBillUpdater billUpdater` and `IBillEstimateService bills`. In `AddAsync`:

```csharp
 67          var sinceLast = previous is null || reading.IsReplacement ? (decimal?)null : reading.ReadingKwh - previous.ReadingKwh;
 68          var bill = await bills.GetCurrentSummaryAsync(userId, meterId, ct);
 69          return new ReadingResult(reading.ToResponse(), sinceLast, monthToDate, bill);
 70      }
```

| Line(s) | Explanation                         |
| ------- | ----------------------------------- |
| 67      | Unchanged.                          |
| 68      | **New:** the current bill in short. |
| 69      | **Changed:** includes it.           |

### `voltsigtInfra/Services/ReadingService.cs`

And in the method that add, delete and simulate share:

```csharp
 95          var monthToDate = 0m;
 96          await UnitOfWork.ExecuteInTransactionAsync(async token =>
 97          {
 98              await meterRepository.LockAsync(meterId, token);
 99              await meters.GetOwnedAsync(userId, meterId, token);
100
101              var all = (await Repository.ListByMeterAsync(meterId, token)).ToList();
102              await change(all);
103              await UnitOfWork.SaveChangesAsync(token);
104
105              monthToDate = await consumption.RebuildAsync(meterId, all.OrderBy(r => r.ReadingAt).ToList(), token);
106              await billUpdater.UpdateMeterAsync(meterId, token);
107          }, ct);
108          return monthToDate;
109      }
```

| Line(s) | Explanation                                                   |
| ------- | ------------------------------------------------------------- |
| 95      | Unchanged.                                                    |
| 96      | Reading, days **and bills** are saved together or not at all. |
| 98–99   | Unchanged.                                                    |
| 101–103 | Unchanged.                                                    |
| 105     | Unchanged.                                                    |
| 106     | **New:** UC-04, step 4.                                       |
| 107     | Commit.                                                       |
| 108     | Unchanged.                                                    |

### `voltsigtInfra/Services/MeterService.cs`

`EditAsync` now runs in a transaction, because a new category changes the bills. The constructor gets `IBillUpdater billUpdater`.

```csharp
 56      public async Task<MeterResponse> EditAsync(long userId, long meterId, UpdateMeterRequest request, CancellationToken ct = default)
 57      {
 58          await UnitOfWork.ExecuteInTransactionAsync(async token =>
 59          {
 60              await Repository.LockAsync(meterId, token);
 61              var meter = await GetOwnedAsync(userId, meterId, token);
 62              var categoryChanged = request.CategoryCode != meter.CategoryCode;
 63
 64              // FR-07: only checked when the meter becomes subsidized, so editing the subsidized meter itself works.
 65              if (categoryChanged
 66                  && request.CategoryCode == SubscriberCategories.Subsidized
 67                  && await Repository.UserHasSubsidizedMeterAsync(userId, token))
 68                  throw new ConflictException("You already have a subsidized meter.", ErrorCodes.SubsidizedMeterExists);
 69
 70              await ApplyAsync(meter, request, token);
 71              await UnitOfWork.SaveChangesAsync(token);
 72
 73              // The category decides the price, so the meter's bills are calculated again.
 74              if (categoryChanged)
 75                  await billUpdater.UpdateMeterAsync(meterId, token);
 76          }, ct);
 77
 78          return await GetAsync(userId, meterId, ct);
 79      }
```

| Line(s) | Explanation                                  |
| ------- | -------------------------------------------- |
| 56      | Same method as in Step 2.                    |
| 58      | **New:** meter and bills are saved together. |
| 60      | **New:** no reading can arrive in between.   |
| 61      | Ownership check.                             |
| 62      | Compare before changing it.                  |
| 64      | As in Step 2.                                |
| 65      | Becomes subsidized                           |
| 66      | and                                          |
| 67      | there is another subsidized meter:           |
| 68      | 409.                                         |
| 70      | Copy the fields.                             |
| 71      | Save.                                        |
| 73      | Why the next line is needed.                 |
| 74      | Only then:                                   |
| 75      | **New:** all bills of this meter.            |
| 76      | Commit.                                      |
| 78      | The meter as it is now.                      |

### `voltsigtInfra/DependencyInjection.cs`

One group is added: `AddBillServices`.

```csharp
 96      /// <summary>Step 4: the bill calculation, the tariff checks and the update of saved bills.</summary>
 97      private static void AddBillServices(this IServiceCollection services)
 98      {
 99          services.AddSingleton<IBillCalculator, BillCalculator>();
100          services.AddSingleton<ITariffValidator, TariffValidator>();
101          services.AddScoped<IBillUpdater, BillUpdater>();
102      }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 96      | Documentation comment, shown in Visual Studio and in the API docs. |
| 97      | Called from `AddInfrastructure`.                                   |
| 99      | `Singleton`: keeps no data.                                        |
| 100     | Same.                                                              |
| 101     | `Scoped`: uses the request's database connection.                  |

### `voltsight/Controllers/BillsController.cs`

The 4 bill endpoints.

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  using Microsoft.AspNetCore.Mvc;
 3  using VoltSight.Core.DTOs.Bills;
 4  using VoltSight.Core.Services;
 5  using VoltSight.Core.Validation;
 6
 7  namespace VoltSight.Api.Controllers;
 8
 9  /// <summary>FR-13 to FR-16: the estimated bills of my meters.</summary>
10  [ApiController]
11  [Route("api")]
12  public class BillsController(IBillEstimateService bills, ICurrentUserService currentUser) : ControllerBase
13  {
14      /// <summary>FR-13: the bill of the current month until today.</summary>
15      [HttpGet("meters/{meterId:long}/bill/current")]
16      [ProducesResponseType<BillEstimateResponse>(StatusCodes.Status200OK)]
17      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
18      [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
19      public async Task<ActionResult<BillEstimateResponse>> Current(long meterId, CancellationToken ct) =>
20          Ok(await bills.GetCurrentAsync(currentUser.UserId, meterId, ct));
21
22      /// <summary>The bill history, newest first. Without a year: the current year.</summary>
23      [HttpGet("meters/{meterId:long}/bills")]
24      [ProducesResponseType<IReadOnlyList<BillListItemResponse>>(StatusCodes.Status200OK)]
25      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
26      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
27      public async Task<ActionResult<IReadOnlyList<BillListItemResponse>>> List(
28          long meterId, [FromQuery, Range(DateRangeRules.MinYear, DateRangeRules.MaxYear)] int? year, CancellationToken ct) =>
29          Ok(await bills.ListAsync(currentUser.UserId, meterId, year, ct));
30
31      /// <summary>FR-15: one saved bill with its tiers.</summary>
32      [HttpGet("bills/{billId:long}")]
33      [ProducesResponseType<BillEstimateResponse>(StatusCodes.Status200OK)]
34      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
35      public async Task<ActionResult<BillEstimateResponse>> Get(long billId, CancellationToken ct) =>
36          Ok(await bills.GetAsync(currentUser.UserId, billId, ct));
37
38      /// <summary>Calculate a bill for any kWh, without saving it.</summary>
39      [HttpPost("bills/calculate")]
40      [ProducesResponseType<BillEstimateResponse>(StatusCodes.Status200OK)]
41      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
42      [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
43      public async Task<ActionResult<BillEstimateResponse>> Calculate(CalculateBillRequest request, CancellationToken ct) =>
44          Ok(await bills.CalculateAsync(request, ct));
45  }
```

| Line(s) | Explanation                                                              |
| ------- | ------------------------------------------------------------------------ |
| 1       | The validation attributes.                                               |
| 2       | Gives access to the types in `Microsoft.AspNetCore.Mvc`.                 |
| 3       | Gives access to the types in `VoltSight.Core.DTOs.Bills`.                |
| 4       | Gives access to the types in `VoltSight.Core.Services`.                  |
| 5       | Gives access to the types in `VoltSight.Core.Validation`.                |
| 7       | The logical folder of this file: `VoltSight.Api.Controllers`.            |
| 9       | Documentation comment, shown in Visual Studio and in the API docs.       |
| 10      | Automatic 400 for invalid input.                                         |
| 11      | The addresses do not all start the same way, so each method has its own. |
| 12      | Same pattern as the other controllers.                                   |
| 14      | Documentation comment, shown in Visual Studio and in the API docs.       |
| 15      | Current bill.                                                            |
| 16      | API docs: can return 200 with `BillEstimateResponse`.                    |
| 17      | API docs: can return 404 with `ProblemDetails`.                          |
| 18      | API docs: can return 409 with `ProblemDetails`.                          |
| 19      | The action method.                                                       |
| 20      | 200, 404 or 409.                                                         |
| 22      | Documentation comment, shown in Visual Studio and in the API docs.       |
| 23      | History.                                                                 |
| 24      | API docs: can return 200 with `IReadOnlyList<BillListItemResponse>`.     |
| 25      | API docs: can return 400 with `ProblemDetails`.                          |
| 26      | API docs: can return 404 with `ProblemDetails`.                          |
| 27      | The action method.                                                       |
| 28      | The year is optional and checked automatically.                          |
| 29      | 200 with a list.                                                         |
| 31      | Documentation comment, shown in Visual Studio and in the API docs.       |
| 32      | One bill.                                                                |
| 33      | API docs: can return 200 with `BillEstimateResponse`.                    |
| 34      | API docs: can return 404 with `ProblemDetails`.                          |
| 35      | The action method.                                                       |
| 36      | 200 or 404.                                                              |
| 38      | Documentation comment, shown in Visual Studio and in the API docs.       |
| 39      | Calculator. POST because it has a body.                                  |
| 40      | API docs: can return 200 with `BillEstimateResponse`.                    |
| 41      | API docs: can return 400 with `ProblemDetails`.                          |
| 42      | API docs: can return 409 with `ProblemDetails`.                          |
| 43      | The action method.                                                       |
| 44      | 200; nothing is saved.                                                   |

### `VoltsightCore/Validation/NoNullItemsAttribute.cs`

A validation rule for lists.

```csharp
 1  using System.Collections;
 2  using System.ComponentModel.DataAnnotations;
 3
 4  namespace VoltSight.Core.Validation;
 5
 6  /// <summary>Refuses a list such as [null].</summary>
 7  public sealed class NoNullItemsAttribute() : ValidationAttribute("The list must not contain null.")
 8  {
 9      public override bool IsValid(object? value) =>
10          value is not IEnumerable items || items.Cast<object?>().All(item => item is not null);
11  }
```

| Line(s) | Explanation                                                                     |
| ------- | ------------------------------------------------------------------------------- |
| 1       | Gives access to the types in `System.Collections`.                              |
| 2       | The validation attributes.                                                      |
| 4       | The logical folder of this file: `VoltSight.Core.Validation`.                   |
| 6       | Documentation comment, shown in Visual Studio and in the API docs.              |
| 7       | The message is passed to the base class.                                        |
| 9       | Called by ASP.NET Core.                                                         |
| 10      | No list is fine here (`[Required]` checks that); otherwise no item may be null. |

### `VoltsightCore/DTOs/Tariffs/TariffTierDto.cs`

One tier, used in requests and answers.

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2
 3  namespace VoltSight.Core.DTOs.Tariffs;
 4
 5  /// <summary>One tier. LowerKwh is exclusive, UpperKwh inclusive; null means unlimited. "required" refuses a missing field.</summary>
 6  public class TariffTierDto
 7  {
 8      [Required, StringLength(30)]
 9      public required string CategoryCode { get; init; }
10
11      [Range(1, 100)]
12      public required int TierNo { get; init; }
13
14      [Range(typeof(decimal), "0", "99999999.999", ParseLimitsInInvariantCulture = true)]
15      public required decimal LowerKwh { get; init; }
16
17      [Range(typeof(decimal), "0", "99999999.999", ParseLimitsInInvariantCulture = true)]
18      public required decimal? UpperKwh { get; init; }
19
20      /// <summary>Price in fils per kWh.</summary>
21      [Range(typeof(decimal), "0", "100000", ParseLimitsInInvariantCulture = true)]
22      public required decimal RateFils { get; init; }
23  }
```

| Line(s) | Explanation                                                                 |
| ------- | --------------------------------------------------------------------------- |
| 1       | The validation attributes.                                                  |
| 3       | The logical folder of this file: `VoltSight.Core.DTOs.Tariffs`.             |
| 5       | Documentation comment, shown in Visual Studio and in the API docs.          |
| 6       | Five fields.                                                                |
| 8       | Required text.                                                              |
| 9       | C# `required`: if the field is missing in the JSON, the request is refused. |
| 11      | Tier number.                                                                |
| 12      | 1, 2, 3…                                                                    |
| 14      | Not negative.                                                               |
| 15      | Start, not included.                                                        |
| 17      | Not negative.                                                               |
| 18      | End, included. It must be sent, but may be null (unlimited).                |
| 20      | Documentation comment, shown in Visual Studio and in the API docs.          |
| 21      | Not negative.                                                               |
| 22      | A forgotten price is an error and never 0.                                  |

### `VoltsightCore/DTOs/Tariffs/TariffDeductionDto.cs`

One fixed deduction.

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2
 3  namespace VoltSight.Core.DTOs.Tariffs;
 4
 5  /// <summary>A fixed deduction for a range of whole kWh; both ends are included.</summary>
 6  public class TariffDeductionDto
 7  {
 8      [Required, StringLength(30)]
 9      public required string CategoryCode { get; init; }
10
11      [Range(typeof(decimal), "0", "99999999.999", ParseLimitsInInvariantCulture = true)]
12      public required decimal MinKwh { get; init; }
13
14      [Range(typeof(decimal), "0", "99999999.999", ParseLimitsInInvariantCulture = true)]
15      public required decimal MaxKwh { get; init; }
16
17      [Range(typeof(decimal), "0", "100000", ParseLimitsInInvariantCulture = true)]
18      public required decimal AmountJd { get; init; }
19  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The validation attributes.                                         |
| 3       | The logical folder of this file: `VoltSight.Core.DTOs.Tariffs`.    |
| 5       | Documentation comment, shown in Visual Studio and in the API docs. |
| 6       | Four fields.                                                       |
| 8       | Required text.                                                     |
| 9       | Category.                                                          |
| 11      | Not negative.                                                      |
| 12      | From, included.                                                    |
| 14      | Not negative.                                                      |
| 15      | To, included.                                                      |
| 17      | Not negative.                                                      |
| 18      | JD to subtract.                                                    |

### `VoltsightCore/DTOs/Tariffs/TariffChargeDto.cs`

One extra charge.

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  using VoltSight.Core.Constants;
 3
 4  namespace VoltSight.Core.DTOs.Tariffs;
 5
 6  /// <summary>FR-25: an extra charge. Value is JD for FIXED and a percentage for PERCENT (5 = 5%).</summary>
 7  public class TariffChargeDto
 8  {
 9      [Required, StringLength(100)]
10      public required string Name { get; init; }
11
12      [Required, AllowedValues(ChargeTypes.Fixed, ChargeTypes.Percent, ErrorMessage = "ChargeType must be FIXED or PERCENT.")]
13      public required string ChargeType { get; init; }
14
15      [Range(typeof(decimal), "0", "100000", ParseLimitsInInvariantCulture = true)]
16      public required decimal Value { get; init; }
17  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The validation attributes.                                         |
| 2       | Gives access to the types in `VoltSight.Core.Constants`.           |
| 4       | The logical folder of this file: `VoltSight.Core.DTOs.Tariffs`.    |
| 6       | Documentation comment, shown in Visual Studio and in the API docs. |
| 7       | Three fields.                                                      |
| 9       | Required text.                                                     |
| 10      | E.g. “TV fee”.                                                     |
| 12      | Only two types exist.                                              |
| 13      | `FIXED` or `PERCENT`.                                              |
| 15      | Not negative.                                                      |
| 16      | JD or percent.                                                     |

### `VoltsightCore/DTOs/Tariffs/TariffVersionRequest.cs`

FR-24: body for adding and editing a draft.

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  using VoltSight.Core.Constants;
 3  using VoltSight.Core.Validation;
 4
 5  namespace VoltSight.Core.DTOs.Tariffs;
 6
 7  /// <summary>
 8  /// FR-24: the fields of a draft. A draft may be incomplete (the test finds that),
 9  /// but it must be something the database can store; Validate checks this.
10  /// </summary>
11  public class TariffVersionRequest : IValidatableObject
12  {
13      [Required, StringLength(150)]
14      public string Name { get; set; } = null!;
15
16      /// <summary>The official decision, e.g. "EMRC decision 2027/14".</summary>
17      [StringLength(500)]
18      public string? DecisionRef { get; set; }
19
20      /// <summary>The first day of the new tariff. Always the first day of a month, because a bill covers a month.</summary>
21      [Required]
22      public DateOnly? EffectiveFrom { get; set; }
23
24      [Required, MinLength(1), MaxLength(100), NoNullItems]
25      public List<TariffTierDto> Tiers { get; set; } = null!;
26
27      [MaxLength(100), NoNullItems]
28      public List<TariffDeductionDto> Deductions { get; set; } = [];
29
30      [MaxLength(20), NoNullItems]
31      public List<TariffChargeDto> OtherCharges { get; set; } = [];
32
33      public IEnumerable<ValidationResult> Validate(ValidationContext context)
34      {
35          if (EffectiveFrom!.Value.Day != 1)
36              yield return new("The tariff must start on the first day of a month.", [nameof(EffectiveFrom)]);
37          if (EffectiveFrom.Value.Year is < DateRangeRules.MinYear or > DateRangeRules.MaxYear)
38              yield return new($"The year must be between {DateRangeRules.MinYear} and {DateRangeRules.MaxYear}.", [nameof(EffectiveFrom)]);
39
40          if (Tiers.Any(t => t.UpperKwh <= t.LowerKwh))
41              yield return new("UpperKwh must be greater than LowerKwh.", [nameof(Tiers)]);
42          if (HasDuplicates(Tiers, t => (t.CategoryCode, t.TierNo)))
43              yield return new("A category has the same tier number twice.", [nameof(Tiers)]);
44
45          if (Deductions.Any(d => d.MaxKwh < d.MinKwh))
46              yield return new("MaxKwh must not be less than MinKwh.", [nameof(Deductions)]);
47          if (HasDuplicates(Deductions, d => (d.CategoryCode, d.MinKwh, d.MaxKwh)))
48              yield return new("A category has the same range twice.", [nameof(Deductions)]);
49
50          if (OtherCharges.Any(c => c.ChargeType == ChargeTypes.Percent && c.Value > 100))
51              yield return new("A percentage must not be more than 100.", [nameof(OtherCharges)]);
52          if (HasDuplicates(OtherCharges, c => c.Name.Trim()))
53              yield return new("Two charges have the same name.", [nameof(OtherCharges)]);
54      }
55
56      private static bool HasDuplicates<T, TKey>(List<T> items, Func<T, TKey> key) =>
57          items.DistinctBy(key).Count() != items.Count;
58  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The validation attributes.                                         |
| 2       | Gives access to the types in `VoltSight.Core.Constants`.           |
| 3       | Gives access to the types in `VoltSight.Core.Validation`.          |
| 5       | The logical folder of this file: `VoltSight.Core.DTOs.Tariffs`.    |
| 7–10    | Documentation comment.                                             |
| 11      | `IValidatableObject`: the class also has its own check method.     |
| 13      | Required text.                                                     |
| 14      | Name of the tariff.                                                |
| 16      | Documentation comment, shown in Visual Studio and in the API docs. |
| 17      | Optional text.                                                     |
| 18      | The official decision.                                             |
| 20      | Documentation comment, shown in Visual Studio and in the API docs. |
| 21      | Required.                                                          |
| 22      | First day.                                                         |
| 24      | 1 to 100 tiers.                                                    |
| 25      | All categories in one list.                                        |
| 27      | Up to 100.                                                         |
| 28      | Empty if not sent.                                                 |
| 30      | Up to 20.                                                          |
| 31      | Empty if not sent.                                                 |
| 33      | Runs after the rules above have passed.                            |
| 35      | A bill covers a month, so a tariff cannot start in the middle.     |
| 36      | Message for this field.                                            |
| 37      | Catches typing mistakes such as 0227.                              |
| 38      | Message.                                                           |
| 40      | End before start?                                                  |
| 41      | Message.                                                           |
| 42      | Same tier twice?                                                   |
| 43      | Message.                                                           |
| 45      | End before start?                                                  |
| 46      | Message.                                                           |
| 47      | Same range twice?                                                  |
| 48      | Message.                                                           |
| 50      | More than 100 %?                                                   |
| 51      | Message.                                                           |
| 52      | Same name twice?                                                   |
| 53      | Message.                                                           |
| 56      | Small helper.                                                      |
| 57      | Fewer different keys than items = duplicates.                      |

### `VoltsightCore/DTOs/Tariffs/TariffVersionResponse.cs`

A complete version.

```csharp
 1  namespace VoltSight.Core.DTOs.Tariffs;
 2
 3  /// <summary>A tariff version with everything in it. EffectiveTo is exclusive; null means open-ended.</summary>
 4  public record TariffVersionResponse(
 5      long VersionId,
 6      string Name,
 7      string? DecisionRef,
 8      DateOnly EffectiveFrom,
 9      DateOnly? EffectiveTo,
10      string Status,
11      IReadOnlyList<TariffTierDto> Tiers,
12      IReadOnlyList<TariffDeductionDto> Deductions,
13      IReadOnlyList<TariffChargeDto> OtherCharges);
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Tariffs`.    |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | Immutable class with the fields below.                             |
| 5       | Number.                                                            |
| 6       | Name.                                                              |
| 7       | Decision.                                                          |
| 8       | First day.                                                         |
| 9       | First day it no longer counts.                                     |
| 10      | DRAFT, ACTIVE or ARCHIVED.                                         |
| 11      | Tiers.                                                             |
| 12      | Deductions.                                                        |
| 13      | Charges.                                                           |

### `VoltsightCore/DTOs/Tariffs/TariffListItemResponse.cs`

One row of the list.

```csharp
1  namespace VoltSight.Core.DTOs.Tariffs;
2
3  /// <summary>One row of the tariff list.</summary>
4  public record TariffListItemResponse(long VersionId, string Name, DateOnly EffectiveFrom, DateOnly? EffectiveTo, string Status);
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Tariffs`.    |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | Without tiers.                                                     |

### `VoltsightCore/DTOs/Tariffs/TariffTestCase.cs`

One expected bill.

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2
 3  namespace VoltSight.Core.DTOs.Tariffs;
 4
 5  /// <summary>UC-10: the bill the administrator expects for a number of kWh, e.g. from an official example.</summary>
 6  public class TariffTestCase
 7  {
 8      [Required, StringLength(30)]
 9      public required string CategoryCode { get; init; }
10
11      [Range(typeof(decimal), "0", "1000000", ParseLimitsInInvariantCulture = true)]
12      public required decimal Kwh { get; init; }
13
14      [Range(typeof(decimal), "0", "99999999.999", ParseLimitsInInvariantCulture = true)]
15      public required decimal ExpectedJd { get; init; }
16  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The validation attributes.                                         |
| 3       | The logical folder of this file: `VoltSight.Core.DTOs.Tariffs`.    |
| 5       | Documentation comment, shown in Visual Studio and in the API docs. |
| 6       | Three fields.                                                      |
| 8       | Required text.                                                     |
| 9       | Category.                                                          |
| 11      | 0 to 1 million.                                                    |
| 12      | Use.                                                               |
| 14      | Not negative.                                                      |
| 15      | What the official example says.                                    |

### `VoltsightCore/DTOs/Tariffs/TariffTestRequest.cs`

Body of test and activate.

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  using VoltSight.Core.Validation;
 3
 4  namespace VoltSight.Core.DTOs.Tariffs;
 5
 6  /// <summary>UC-10: the test cases for a test or an activation.</summary>
 7  public class TariffTestRequest
 8  {
 9      [MaxLength(200), NoNullItems]
10      public List<TariffTestCase> Cases { get; set; } = [];
11  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The validation attributes.                                         |
| 2       | Gives access to the types in `VoltSight.Core.Validation`.          |
| 4       | The logical folder of this file: `VoltSight.Core.DTOs.Tariffs`.    |
| 6       | Documentation comment, shown in Visual Studio and in the API docs. |
| 7       | One list.                                                          |
| 9       | Up to 200 cases.                                                   |
| 10      | Empty if not sent.                                                 |

### `VoltsightCore/DTOs/Tariffs/TariffTestResult.cs`

Answer of the test.

```csharp
1  namespace VoltSight.Core.DTOs.Tariffs;
2
3  /// <summary>Cases is empty when there are structure errors: an incomplete tariff cannot be calculated.</summary>
4  public record TariffTestResult(
5      bool Passed,
6      IReadOnlyList<string> StructureErrors,
7      IReadOnlyList<TariffTestCaseResult> Cases);
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Tariffs`.    |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | Three parts.                                                       |
| 5       | Everything fine?                                                   |
| 6       | From `TariffValidator`.                                            |
| 7       | One result per case.                                               |

### `VoltsightCore/DTOs/Tariffs/TariffTestCaseResult.cs`

Result of one case.

```csharp
1  namespace VoltSight.Core.DTOs.Tariffs;
2
3  public record TariffTestCaseResult(string CategoryCode, decimal Kwh, decimal ExpectedJd, decimal ActualJd, bool Passed);
```

| Line(s) | Explanation                                                     |
| ------- | --------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Tariffs`. |
| 3       | Expected and calculated amount side by side.                    |

### `voltsigtInfra/Mappings/TariffMappings.cs`

Converts tariffs in both directions.

```csharp
 1  using VoltSight.Core.DTOs.Tariffs;
 2  using VoltSight.Core.Entities;
 3
 4  namespace VoltSight.Infrastructure.Mappings;
 5
 6  /// <summary>Converts tariffs between entities and DTOs. Tiers, deductions and charges must be loaded.</summary>
 7  public static class TariffMappings
 8  {
 9      public static TariffListItemResponse ToListItem(this TariffVersion v) =>
10          new(v.VersionId, v.Name, v.EffectiveFrom, v.EffectiveTo, v.Status);
11
12      public static TariffVersionResponse ToResponse(this TariffVersion v) => new(
13          v.VersionId,
14          v.Name,
15          v.DecisionRef,
16          v.EffectiveFrom,
17          v.EffectiveTo,
18          v.Status,
19          v.Tiers.OrderBy(t => t.CategoryCode).ThenBy(t => t.TierNo).Select(t => new TariffTierDto
20          {
21              CategoryCode = t.CategoryCode,
22              TierNo = t.TierNo,
23              LowerKwh = t.LowerKwh,
24              UpperKwh = t.UpperKwh,
25              RateFils = t.RateFils,
26          }).ToList(),
27          v.Deductions.OrderBy(d => d.CategoryCode).ThenBy(d => d.MinKwh).Select(d => new TariffDeductionDto
28          {
29              CategoryCode = d.CategoryCode,
30              MinKwh = d.MinKwh,
31              MaxKwh = d.MaxKwh,
32              AmountJd = d.AmountJd,
33          }).ToList(),
34          v.OtherCharges.OrderBy(c => c.ChargeId).Select(c => new TariffChargeDto
35          {
36              Name = c.Name,
37              ChargeType = c.ChargeType,
38              Value = c.Value,
39          }).ToList());
40
41      public static TariffTier ToEntity(this TariffTierDto t) => new()
42      {
43          CategoryCode = t.CategoryCode,
44          TierNo = t.TierNo,
45          LowerKwh = Round(t.LowerKwh),
46          UpperKwh = t.UpperKwh is { } upper ? Round(upper) : null,
47          RateFils = Round(t.RateFils),
48      };
49
50      public static SubsidyDeduction ToEntity(this TariffDeductionDto d) => new()
51      {
52          CategoryCode = d.CategoryCode,
53          MinKwh = Round(d.MinKwh),
54          MaxKwh = Round(d.MaxKwh),
55          AmountJd = Round(d.AmountJd),
56      };
57
58      public static OtherCharge ToEntity(this TariffChargeDto c) => new()
59      {
60          Name = c.Name.Trim(),
61          ChargeType = c.ChargeType,
62          Value = Round(c.Value),
63      };
64
65      /// <summary>The columns have 3 decimals.</summary>
66      private static decimal Round(decimal value) => Math.Round(value, 3, MidpointRounding.AwayFromZero);
67  }
```

| Line(s) | Explanation                                                           |
| ------- | --------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Tariffs`.           |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.               |
| 4       | The logical folder of this file: `VoltSight.Infrastructure.Mappings`. |
| 6       | Documentation comment, shown in Visual Studio and in the API docs.    |
| 7       | Extension methods.                                                    |
| 9       | A list row.                                                           |
| 10      | Copies 5 fields.                                                      |
| 12      | A complete version:                                                   |
| 13      | number,                                                               |
| 14      | name,                                                                 |
| 15      | decision,                                                             |
| 16      | start,                                                                |
| 17      | end,                                                                  |
| 18      | status,                                                               |
| 19      | tiers in order:                                                       |
| 21      | category,                                                             |
| 22      | number,                                                               |
| 23      | start,                                                                |
| 24      | end,                                                                  |
| 25      | price.                                                                |
| 26      | End of the list.                                                      |
| 27      | Deductions in order:                                                  |
| 29      | category,                                                             |
| 30      | from,                                                                 |
| 31      | to,                                                                   |
| 32      | amount.                                                               |
| 33      | End of the list.                                                      |
| 34      | Charges:                                                              |
| 36      | name,                                                                 |
| 37      | type,                                                                 |
| 38      | value.                                                                |
| 39      | End of the list.                                                      |
| 41      | Tier for the database:                                                |
| 43      | category,                                                             |
| 44      | number,                                                               |
| 45      | start,                                                                |
| 46      | end or null,                                                          |
| 47      | price.                                                                |
| 50      | Deduction for the database:                                           |
| 52      | category,                                                             |
| 53      | from,                                                                 |
| 54      | to,                                                                   |
| 55      | amount.                                                               |
| 58      | Charge for the database:                                              |
| 60      | without spaces around it,                                             |
| 61      | type,                                                                 |
| 62      | value.                                                                |
| 65      | Documentation comment, shown in Visual Studio and in the API docs.    |
| 66      | So the answer equals what is stored.                                  |

### `VoltsightCore/Services/ITariffVersionService.cs`

What administrators can do.

```csharp
 1  using VoltSight.Core.DTOs.Tariffs;
 2  using VoltSight.Core.Entities;
 3  using VoltSight.Core.Services.Base;
 4
 5  namespace VoltSight.Core.Services;
 6
 7  /// <summary>FR-24 and UC-10: tariff versions, for administrators. Only a DRAFT can be changed or deleted.</summary>
 8  public interface ITariffVersionService : IBaseService<TariffVersion>
 9  {
10      Task<IReadOnlyList<TariffListItemResponse>> ListAsync(CancellationToken ct = default);
11
12      Task<TariffVersionResponse> GetAsync(long versionId, CancellationToken ct = default);
13
14      /// <summary>UC-10, steps 1 and 2: saves a new draft.</summary>
15      Task<TariffVersionResponse> AddAsync(TariffVersionRequest request, CancellationToken ct = default);
16
17      /// <summary>Replaces everything in a draft.</summary>
18      Task<TariffVersionResponse> EditAsync(long versionId, TariffVersionRequest request, CancellationToken ct = default);
19
20      Task RemoveAsync(long versionId, CancellationToken ct = default);
21
22      /// <summary>UC-10, step 3: checks the structure and the test cases. Changes nothing.</summary>
23      Task<TariffTestResult> TestAsync(long versionId, TariffTestRequest request, CancellationToken ct = default);
24
25      /// <summary>
26      /// UC-10, step 4: runs the test and, only if it passes, publishes the draft, ends the previous version
27      /// and calculates the bills of the new period again.
28      /// </summary>
29      Task<TariffVersionResponse> ActivateAsync(long versionId, TariffTestRequest request, CancellationToken ct = default);
30  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Tariffs`.        |
| 2       | Gives access to the types in `VoltSight.Core.Entities`.            |
| 3       | Gives access to the types in `VoltSight.Core.Services.Base`.       |
| 5       | The logical folder of this file: `VoltSight.Core.Services`.        |
| 7       | Documentation comment, shown in Visual Studio and in the API docs. |
| 8       | Keeps the shared operations.                                       |
| 10      | All versions.                                                      |
| 12      | One version.                                                       |
| 14      | Documentation comment, shown in Visual Studio and in the API docs. |
| 15      | New draft.                                                         |
| 17      | Documentation comment, shown in Visual Studio and in the API docs. |
| 18      | Change a draft.                                                    |
| 20      | Delete a draft.                                                    |
| 22      | Documentation comment, shown in Visual Studio and in the API docs. |
| 23      | Test.                                                              |
| 25–28   | Documentation comment.                                             |
| 29      | Publish.                                                           |

### `voltsigtInfra/Services/TariffVersionService.cs`

FR-24 and UC-10.

```csharp
  1  using System.Globalization;
  2  using VoltSight.Core.Constants;
  3  using VoltSight.Core.DTOs.Tariffs;
  4  using VoltSight.Core.Entities;
  5  using VoltSight.Core.Exceptions;
  6  using VoltSight.Core.Repositories;
  7  using VoltSight.Core.Repositories.Base;
  8  using VoltSight.Core.Services;
  9  using VoltSight.Infrastructure.Mappings;
 10  using VoltSight.Infrastructure.Services.Base;
 11
 12  namespace VoltSight.Infrastructure.Services;
 13
 14  /// <summary>FR-24 and UC-10: draft → test → active → archived.</summary>
 15  public class TariffVersionService(
 16      ITariffVersionRepository repository,
 17      ISubscriberCategoryRepository categories,
 18      ITariffValidator validator,
 19      IBillCalculator calculator,
 20      IBillUpdater billUpdater,
 21      IUnitOfWork unitOfWork)
 22      : BaseService<TariffVersion>(repository, unitOfWork), ITariffVersionService
 23  {
 24      protected new ITariffVersionRepository Repository { get; } = repository;
 25
 26      public async Task<IReadOnlyList<TariffListItemResponse>> ListAsync(CancellationToken ct = default) =>
 27          (await Repository.ListNewestFirstAsync(ct)).Select(v => v.ToListItem()).ToList();
 28
 29      public async Task<TariffVersionResponse> GetAsync(long versionId, CancellationToken ct = default) =>
 30          (await FindAsync(versionId, ct)).ToResponse();
 31
 32      public async Task<TariffVersionResponse> AddAsync(TariffVersionRequest request, CancellationToken ct = default)
 33      {
 34          await EnsureCategoriesExistAsync(
 35              request.Tiers.Select(t => t.CategoryCode).Concat(request.Deductions.Select(d => d.CategoryCode)), ct);
 36
 37          var version = new TariffVersion();
 38          Fill(version, request);
 39          await Repository.AddAsync(version, ct);
 40          await UnitOfWork.SaveChangesAsync(ct);
 41          return version.ToResponse();
 42      }
 43
 44      public async Task<TariffVersionResponse> EditAsync(long versionId, TariffVersionRequest request, CancellationToken ct = default)
 45      {
 46          await EnsureCategoriesExistAsync(
 47              request.Tiers.Select(t => t.CategoryCode).Concat(request.Deductions.Select(d => d.CategoryCode)), ct);
 48
 49          return await ChangeDraftAsync(versionId, async (version, token) =>
 50          {
 51              // Delete the old rows first: the new ones may have the same tier numbers and names.
 52              version.Tiers.Clear();
 53              version.Deductions.Clear();
 54              version.OtherCharges.Clear();
 55              await UnitOfWork.SaveChangesAsync(token);
 56
 57              Fill(version, request);
 58          }, ct);
 59      }
 60
 61      public Task RemoveAsync(long versionId, CancellationToken ct = default) =>
 62          ChangeDraftAsync(versionId, (version, _) =>
 63          {
 64              Repository.Remove(version);
 65              return Task.CompletedTask;
 66          }, ct);
 67
 68      public async Task<TariffTestResult> TestAsync(long versionId, TariffTestRequest request, CancellationToken ct = default) =>
 69          await RunTestAsync(await FindAsync(versionId, ct), request.Cases, ct);
 70
 71      public Task<TariffVersionResponse> ActivateAsync(long versionId, TariffTestRequest request, CancellationToken ct = default) =>
 72          ChangeDraftAsync(versionId, async (version, token) =>
 73          {
 74              if (request.Cases.Count == 0)
 75                  throw new ConflictException("Send at least one test case to activate a tariff.", ErrorCodes.TariffNotTested);
 76
 77              var test = await RunTestAsync(version, request.Cases, token);
 78              if (!test.Passed)
 79                  throw new ConflictException($"The tariff was not activated. {Describe(test)}", ErrorCodes.TariffTestFailed);
 80
 81              var published = await Repository.ListAsync(v => v.Status != TariffStatuses.Draft, token);
 82              if (published.Any(v => v.EffectiveFrom >= version.EffectiveFrom))
 83                  throw new ConflictException(
 84                      "A published tariff starts on the same day or later. A new tariff must start after it.", ErrorCodes.TariffOverlap);
 85
 86              // End the previous version first: the database refuses two published versions on the same day.
 87              if (await Repository.FirstOrDefaultAsync(v => v.Status == TariffStatuses.Active, token) is { } previous)
 88              {
 89                  previous.EffectiveTo = version.EffectiveFrom;
 90                  previous.Status = TariffStatuses.Archived;
 91                  await UnitOfWork.SaveChangesAsync(token);
 92              }
 93
 94              version.Status = TariffStatuses.Active;
 95              await UnitOfWork.SaveChangesAsync(token);
 96
 97              await billUpdater.UpdateAllFromAsync(version.EffectiveFrom, token);
 98          }, ct);
 99
100      private async Task<TariffVersion> FindAsync(long versionId, CancellationToken ct) =>
101          await Repository.GetWithDetailsAsync(versionId, ct)
102          ?? throw new NotFoundException("The tariff version was not found.", ErrorCodes.TariffNotFound);
103
104      /// <summary>Changes a draft in one transaction. Tariffs are locked first, so a draft cannot change while it is being activated.</summary>
105      private async Task<TariffVersionResponse> ChangeDraftAsync(
106          long versionId, Func<TariffVersion, CancellationToken, Task> change, CancellationToken ct)
107      {
108          TariffVersion version = null!;
109          await UnitOfWork.ExecuteInTransactionAsync(async token =>
110          {
111              await Repository.LockForChangeAsync(token);
112              version = await FindAsync(versionId, token);
113              if (version.Status != TariffStatuses.Draft)
114                  throw new ConflictException("Only a draft can be changed, deleted or activated.", ErrorCodes.TariffNotDraft);
115
116              await change(version, token);
117          }, ct);
118          return version.ToResponse();
119      }
120
121      private static void Fill(TariffVersion version, TariffVersionRequest request)
122      {
123          version.Name = request.Name.Trim();
124          version.DecisionRef = string.IsNullOrWhiteSpace(request.DecisionRef) ? null : request.DecisionRef.Trim();
125          version.EffectiveFrom = request.EffectiveFrom!.Value;
126          version.Tiers = request.Tiers.Select(t => t.ToEntity()).ToList();
127          version.Deductions = request.Deductions.Select(d => d.ToEntity()).ToList();
128          version.OtherCharges = request.OtherCharges.Select(c => c.ToEntity()).ToList();
129      }
130
131      private async Task<TariffTestResult> RunTestAsync(TariffVersion version, List<TariffTestCase> cases, CancellationToken ct)
132      {
133          var all = await EnsureCategoriesExistAsync(cases.Select(c => c.CategoryCode), ct);
134
135          var structureErrors = validator.FindErrors(version, all);
136          if (structureErrors.Count > 0)
137              return new TariffTestResult(false, structureErrors, []);
138
139          var results = cases.Select(c =>
140          {
141              var actual = calculator.Calculate(version, all.First(x => x.CategoryCode == c.CategoryCode), c.Kwh).TotalJd;
142              return new TariffTestCaseResult(c.CategoryCode, c.Kwh, c.ExpectedJd, actual, actual == c.ExpectedJd);
143          }).ToList();
144          return new TariffTestResult(results.All(r => r.Passed), [], results);
145      }
146
147      /// <summary>Returns all categories.</summary>
148      private async Task<IReadOnlyList<SubscriberCategory>> EnsureCategoriesExistAsync(IEnumerable<string> codes, CancellationToken ct)
149      {
150          var all = await categories.ListAllAsync(ct);
151          var unknown = codes.Except(all.Select(c => c.CategoryCode)).FirstOrDefault();
152          return unknown is null
153              ? all
154              : throw new BusinessRuleException($"The category '{unknown}' does not exist.", ErrorCodes.InvalidReference);
155      }
156
157      private static string Describe(TariffTestResult test) => string.Join(" ", test.StructureErrors.Concat(
158          test.Cases.Where(c => !c.Passed).Select(c => string.Create(CultureInfo.InvariantCulture,
159              $"{c.CategoryCode} {c.Kwh:0.###} kWh: expected {c.ExpectedJd:0.000} JD, calculated {c.ActualJd:0.000} JD."))));
160  }
```

| Line(s) | Explanation                                                                      |
| ------- | -------------------------------------------------------------------------------- |
| 1       | Gives access to the types in `System.Globalization`.                             |
| 2       | Gives access to the types in `VoltSight.Core.Constants`.                         |
| 3       | Gives access to the types in `VoltSight.Core.DTOs.Tariffs`.                      |
| 4       | Gives access to the types in `VoltSight.Core.Entities`.                          |
| 5       | Gives access to the types in `VoltSight.Core.Exceptions`.                        |
| 6       | Gives access to the types in `VoltSight.Core.Repositories`.                      |
| 7       | Gives access to the types in `VoltSight.Core.Repositories.Base`.                 |
| 8       | Gives access to the types in `VoltSight.Core.Services`.                          |
| 9       | Gives access to the types in `VoltSight.Infrastructure.Mappings`.                |
| 10      | Gives access to the types in `VoltSight.Infrastructure.Services.Base`.           |
| 12      | The logical folder of this file: `VoltSight.Infrastructure.Services`.            |
| 14      | Documentation comment, shown in Visual Studio and in the API docs.               |
| 15      | Dependencies arrive as interfaces.                                               |
| 16      | Tariffs.                                                                         |
| 17      | Categories.                                                                      |
| 18      | Structure checks.                                                                |
| 19      | **The same calculator that makes the real bills**, so the test proves something. |
| 20      | Updates bills after activation.                                                  |
| 21      | Transactions.                                                                    |
| 22      | Shared operations.                                                               |
| 24      | Its own repository type.                                                         |
| 26      | **List.**                                                                        |
| 27      | Load and convert.                                                                |
| 29      | **One version.**                                                                 |
| 30      | 404 if it does not exist.                                                        |
| 32      | **New draft.**                                                                   |
| 34      | 400 for an unknown category:                                                     |
| 35      | checks the tiers and deductions.                                                 |
| 37      | Status is `DRAFT` by default.                                                    |
| 38      | Copy the fields.                                                                 |
| 39      | Mark as new.                                                                     |
| 40      | Save; the database gives the number.                                             |
| 41      | The answer.                                                                      |
| 44      | **Change a draft.**                                                              |
| 46      | Same check.                                                                      |
| 47      | Same lists.                                                                      |
| 49      | 404 or 409 if it is not a draft.                                                 |
| 51      | Why it is saved twice.                                                           |
| 52      | Remove the old tiers,                                                            |
| 53      | deductions                                                                       |
| 54      | and charges.                                                                     |
| 55      | Delete them now.                                                                 |
| 57      | Add the new ones.                                                                |
| 58      | Commit.                                                                          |
| 61      | **Delete a draft.**                                                              |
| 62      | Same checks.                                                                     |
| 64      | With its tiers, deductions and charges.                                          |
| 65      | Nothing to wait for.                                                             |
| 66      | Commit.                                                                          |
| 68      | **Test.**                                                                        |
| 69      | Reads only.                                                                      |
| 71      | **Publish.**                                                                     |
| 72      | Everything below is one transaction.                                             |
| 74      | UC-10 requires test cases:                                                       |
| 75      | 409.                                                                             |
| 77      | Run them now, on exactly this version.                                           |
| 78      | UC-10, alternative flow:                                                         |
| 79      | 409; it stays a draft.                                                           |
| 81      | All published versions.                                                          |
| 82      | One starts on the same day or later?                                             |
| 83      | 409:                                                                             |
| 84      | explains the rule.                                                               |
| 86      | Why the order matters.                                                           |
| 87      | The current active version, if any:                                              |
| 89      | ends when the new one starts,                                                    |
| 90      | is archived                                                                      |
| 91      | and saved first.                                                                 |
| 94      | Publish the draft.                                                               |
| 95      | Save.                                                                            |
| 97      | Bills of the new period get the new prices. If this fails, nothing is published. |
| 98      | Commit.                                                                          |
| 100     | **Find or 404.**                                                                 |
| 101     | With tiers, deductions and charges.                                              |
| 102     | 404.                                                                             |
| 104     | Documentation comment, shown in Visual Studio and in the API docs.               |
| 105     | **Used by edit, delete and activate.**                                           |
| 106     | `change` is the actual work.                                                     |
| 108     | Filled below.                                                                    |
| 109     | All or nothing.                                                                  |
| 111     | 1. Wait for our turn.                                                            |
| 112     | 2. Load it after the lock.                                                       |
| 113     | 3. Only drafts:                                                                  |
| 114     | 409.                                                                             |
| 116     | 4. Do the work.                                                                  |
| 117     | 5. Commit.                                                                       |
| 118     | The answer.                                                                      |
| 121     | **Copy the request.**                                                            |
| 123     | Name.                                                                            |
| 124     | Empty text becomes null.                                                         |
| 125     | Start.                                                                           |
| 126     | Tiers.                                                                           |
| 127     | Deductions.                                                                      |
| 128     | Charges.                                                                         |
| 131     | **The test.**                                                                    |
| 133     | 400 for an unknown category.                                                     |
| 135     | Structure first.                                                                 |
| 136     | Problems?                                                                        |
| 137     | Then the cases cannot be calculated.                                             |
| 139     | For each case:                                                                   |
| 141     | calculate the bill,                                                              |
| 142     | compare it exactly.                                                              |
| 143     | All results.                                                                     |
| 144     | Passed if every case passed.                                                     |
| 147     | Documentation comment, shown in Visual Studio and in the API docs.               |
| 148     | **Check category codes.**                                                        |
| 150     | All categories.                                                                  |
| 151     | The first code that is not in the table.                                         |
| 152     | None?                                                                            |
| 153     | Return the categories.                                                           |
| 154     | Otherwise 400 with its name.                                                     |
| 157     | **Text for the administrator.**                                                  |
| 158     | Only failed cases;                                                               |
| 159     | e.g. “SUBSIDIZED 300 kWh: expected 14.000 JD, calculated 13.000 JD.”             |

### `voltsight/Controllers/AdminTariffsController.cs`

The 7 tariff endpoints.

```csharp
 1  using Microsoft.AspNetCore.Authorization;
 2  using Microsoft.AspNetCore.Mvc;
 3  using Microsoft.AspNetCore.Mvc.ModelBinding;
 4  using VoltSight.Core.Constants;
 5  using VoltSight.Core.DTOs.Tariffs;
 6  using VoltSight.Core.Services;
 7
 8  namespace VoltSight.Api.Controllers;
 9
10  /// <summary>FR-24, UC-10: tariff versions. Administrators only.</summary>
11  [ApiController]
12  [Authorize(Roles = UserRoles.Admin)]
13  [Route("api/admin/tariffs")]
14  [ProducesResponseType(StatusCodes.Status403Forbidden)]
15  public class AdminTariffsController(ITariffVersionService tariffs) : ControllerBase
16  {
17      /// <summary>All versions, newest first.</summary>
18      [HttpGet]
19      [ProducesResponseType<IReadOnlyList<TariffListItemResponse>>(StatusCodes.Status200OK)]
20      public async Task<ActionResult<IReadOnlyList<TariffListItemResponse>>> List(CancellationToken ct) =>
21          Ok(await tariffs.ListAsync(ct));
22
23      /// <summary>One version with its tiers, deductions and charges.</summary>
24      [HttpGet("{versionId:long}")]
25      [ProducesResponseType<TariffVersionResponse>(StatusCodes.Status200OK)]
26      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
27      public async Task<ActionResult<TariffVersionResponse>> Get(long versionId, CancellationToken ct) =>
28          Ok(await tariffs.GetAsync(versionId, ct));
29
30      /// <summary>FR-24: add a draft.</summary>
31      [HttpPost]
32      [ProducesResponseType<TariffVersionResponse>(StatusCodes.Status201Created)]
33      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
34      public async Task<ActionResult<TariffVersionResponse>> Add(TariffVersionRequest request, CancellationToken ct)
35      {
36          var version = await tariffs.AddAsync(request, ct);
37          return CreatedAtAction(nameof(Get), new { versionId = version.VersionId }, version);
38      }
39
40      /// <summary>Replace a draft.</summary>
41      [HttpPut("{versionId:long}")]
42      [ProducesResponseType<TariffVersionResponse>(StatusCodes.Status200OK)]
43      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
44      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
45      [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
46      public async Task<ActionResult<TariffVersionResponse>> Edit(long versionId, TariffVersionRequest request, CancellationToken ct) =>
47          Ok(await tariffs.EditAsync(versionId, request, ct));
48
49      /// <summary>Delete a draft.</summary>
50      [HttpDelete("{versionId:long}")]
51      [ProducesResponseType(StatusCodes.Status204NoContent)]
52      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
53      [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
54      public async Task<IActionResult> Delete(long versionId, CancellationToken ct)
55      {
56          await tariffs.RemoveAsync(versionId, ct);
57          return NoContent();
58      }
59
60      /// <summary>UC-10, step 3: check the structure and the test cases. Without a body, only the structure is checked.</summary>
61      [HttpPost("{versionId:long}/test")]
62      [ProducesResponseType<TariffTestResult>(StatusCodes.Status200OK)]
63      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
64      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
65      public async Task<ActionResult<TariffTestResult>> Test(
66          long versionId, [FromBody(EmptyBodyBehavior = EmptyBodyBehavior.Allow)] TariffTestRequest? request, CancellationToken ct) =>
67          Ok(await tariffs.TestAsync(versionId, request ?? new TariffTestRequest(), ct));
68
69      /// <summary>UC-10, step 4: run the test cases and publish the draft if all of them pass.</summary>
70      [HttpPost("{versionId:long}/activate")]
71      [ProducesResponseType<TariffVersionResponse>(StatusCodes.Status200OK)]
72      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
73      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
74      [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
75      public async Task<ActionResult<TariffVersionResponse>> Activate(
76          long versionId, [FromBody(EmptyBodyBehavior = EmptyBodyBehavior.Allow)] TariffTestRequest? request, CancellationToken ct) =>
77          Ok(await tariffs.ActivateAsync(versionId, request ?? new TariffTestRequest(), ct));
78  }
```

| Line(s) | Explanation                                                              |
| ------- | ------------------------------------------------------------------------ |
| 1       | Gives access to the types in `Microsoft.AspNetCore.Authorization`.       |
| 2       | Gives access to the types in `Microsoft.AspNetCore.Mvc`.                 |
| 3       | Gives access to the types in `Microsoft.AspNetCore.Mvc.ModelBinding`.    |
| 4       | Gives access to the types in `VoltSight.Core.Constants`.                 |
| 5       | Gives access to the types in `VoltSight.Core.DTOs.Tariffs`.              |
| 6       | Gives access to the types in `VoltSight.Core.Services`.                  |
| 8       | The logical folder of this file: `VoltSight.Api.Controllers`.            |
| 10      | Documentation comment, shown in Visual Studio and in the API docs.       |
| 11      | Automatic 400 for invalid input.                                         |
| 12      | **Only administrators.** The role is in the login token; others get 403. |
| 13      | Common address.                                                          |
| 14      | API docs: can return 403 without a body.                                 |
| 15      | Same pattern as the other controllers.                                   |
| 17      | Documentation comment, shown in Visual Studio and in the API docs.       |
| 18      | Answers `GET` on the base address.                                       |
| 19      | API docs: can return 200 with `IReadOnlyList<TariffListItemResponse>`.   |
| 20      | The action method.                                                       |
| 21      | 200 with a list.                                                         |
| 23      | Documentation comment, shown in Visual Studio and in the API docs.       |
| 24      | Answers `GET` on `…/{versionId:long}`.                                   |
| 25      | API docs: can return 200 with `TariffVersionResponse`.                   |
| 26      | API docs: can return 404 with `ProblemDetails`.                          |
| 27      | The action method.                                                       |
| 28      | 200 or 404.                                                              |
| 30      | Documentation comment, shown in Visual Studio and in the API docs.       |
| 31      | Answers `POST` on the base address.                                      |
| 32      | API docs: can return 201 with `TariffVersionResponse`.                   |
| 33      | API docs: can return 400 with `ProblemDetails`.                          |
| 34      | The body is already validated.                                           |
| 36      | Save the draft.                                                          |
| 37      | 201 with the address of the new version.                                 |
| 40      | Documentation comment, shown in Visual Studio and in the API docs.       |
| 41      | Answers `PUT` on `…/{versionId:long}`.                                   |
| 42      | API docs: can return 200 with `TariffVersionResponse`.                   |
| 43      | API docs: can return 400 with `ProblemDetails`.                          |
| 44      | API docs: can return 404 with `ProblemDetails`.                          |
| 45      | API docs: can return 409 with `ProblemDetails`.                          |
| 46      | The action method.                                                       |
| 47      | 200, 404 or 409.                                                         |
| 49      | Documentation comment, shown in Visual Studio and in the API docs.       |
| 50      | Answers `DELETE` on `…/{versionId:long}`.                                |
| 51      | API docs: can return 204 without a body.                                 |
| 52      | API docs: can return 404 with `ProblemDetails`.                          |
| 53      | API docs: can return 409 with `ProblemDetails`.                          |
| 54      | The action method.                                                       |
| 56      | 404 or 409 if it cannot be deleted.                                      |
| 57      | 204.                                                                     |
| 60      | Documentation comment, shown in Visual Studio and in the API docs.       |
| 61      | Answers `POST` on `…/{versionId:long}/test`.                             |
| 62      | API docs: can return 200 with `TariffTestResult`.                        |
| 63      | API docs: can return 400 with `ProblemDetails`.                          |
| 64      | API docs: can return 404 with `ProblemDetails`.                          |
| 65      | The action method.                                                       |
| 66      | The body may be missing.                                                 |
| 67      | 200, also when the test fails: the answer says so.                       |
| 69      | Documentation comment, shown in Visual Studio and in the API docs.       |
| 70      | Answers `POST` on `…/{versionId:long}/activate`.                         |
| 71      | API docs: can return 200 with `TariffVersionResponse`.                   |
| 72      | API docs: can return 400 with `ProblemDetails`.                          |
| 73      | API docs: can return 404 with `ProblemDetails`.                          |
| 74      | API docs: can return 409 with `ProblemDetails`.                          |
| 75      | The action method.                                                       |
| 76      | May be missing; then the service answers 409.                            |
| 77      | 200 with the active version.                                             |

### `voltsight/Middleware/DatabaseErrors.cs`

One line is added.

```csharp
24          PostgresErrorCodes.ExclusionViolation => Conflict("The dates overlap another published tariff.", ErrorCodes.TariffOverlap),
```

| Line(s) | Explanation                                                                      |
| ------- | -------------------------------------------------------------------------------- |
| 24      | If the database refuses overlapping tariffs, the API answers 409 instead of 500. |

---

## 15. Next step

**Step 5: Analytics and charts (FR-17, FR-18).** Show daily, monthly and yearly charts of kWh and JD, and compare two periods, for example this month with last month.
