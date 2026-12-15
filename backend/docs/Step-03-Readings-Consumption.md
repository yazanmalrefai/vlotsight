# VoltSight Backend — Step 3: Readings & Consumption

| Item              | Value                                                                                                                                             |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Step**          | 3 of 8                                                                                                                                            |
| **Requirements**  | FR-09, FR-10, FR-11, FR-12, first part of UC-04                                                                                                   |
| **Status**        | Done. Tested against a real PostgreSQL database: 43 of 43 API checks and 12 of 12 calculation checks pass. The Step 1 and Step 2 tests still pass |
| **Date**          | 15 December 2026                                                                                                                                  |
| **Branch**        | `feature/backend-readings`                                                                                                                        |
| **Previous step** | [Step 2: Meters & Household Profile](Step-02-Meters-Household.md)                                                                                 |

---

## Contents

1. What this step delivers
2. Requirements coverage
3. Endpoints
4. Adding a reading
5. Calculating consumption
6. Demo meters
7. Error codes
8. Files added and changed
9. Decisions
10. Verification
11. How to test it yourself
12. Known limitations
13. **Line-by-line explanation**
14. Next step

---

## 1. What this step delivers

A user can **enter meter readings**, see their history and delete mistakes. From the readings, the API calculates the **consumption of every day and month**. A demo meter can **generate its own readings**, so the app can be shown without waiting for real data.

No database change, no new package and no extra setup are needed.

---

## 2. Requirements coverage

| Req.  | Text (from the report)                                                      | How it is met                                                                                        | Where                                              |
| ----- | --------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------- | -------------------------------------------------- |
| FR-09 | Enter a meter reading with date and time                                    | `POST …/readings`; older readings can be added later                                                 | `ReadingService.AddAsync`                          |
| FR-10 | Reject a reading lower than the previous one, unless the meter was replaced | 400 `READING_DECREASED`; accepted with `isReplacement: true`                                         | `ReadingService.EnsureFits`                        |
| FR-11 | Generate simulated readings for a demo meter                                | `POST …/readings/simulate`, 1–365 days, 3 levels                                                     | `ReadingService.SimulateAsync`                     |
| FR-12 | Calculate daily and monthly consumption                                     | Recalculated after every change                                                                      | `ConsumptionCalculator`, `DailyConsumptionService` |
| UC-04 | Record Reading                                                              | Steps 1–3 of the main flow and the alternative flow. Step 4 (bill and alerts) comes in Steps 4 and 7 | `ReadingService`                                   |

---

## 3. Endpoints

All of them need a login token, and the meter must belong to the user.

| Method | Address                                      | Success | Errors        |
| ------ | -------------------------------------------- | ------- | ------------- |
| GET    | `/api/meters/{meterId}/readings`             | 200     | 400, 404      |
| POST   | `/api/meters/{meterId}/readings`             | 201     | 400, 404, 409 |
| DELETE | `/api/meters/{meterId}/readings/{readingId}` | 204     | 400, 404      |
| POST   | `/api/meters/{meterId}/readings/simulate`    | 201     | 400, 404, 409 |
| GET    | `/api/meters/{meterId}/consumption/daily`    | 200     | 400, 404      |
| GET    | `/api/meters/{meterId}/consumption/monthly`  | 200     | 400, 404      |

The JSON examples and Dart models are in [`api/API-Contract.md`](api/API-Contract.md), sections 8 and 17.

---

## 4. Adding a reading

```
POST /api/meters/12/readings  { readingKwh, readingAt, isReplacement }
  → fields valid? ................................... no → 400 with "errors"
  → time in the future / older than 5 years? ........ yes → 400
  ┌ transaction
  │  lock the meter (a second request waits here)
  │  my meter? ...................................... no → 404
  │  already a reading at this time? ................ yes → 409
  │  lower than the previous one, not a replacement?  yes → 400 READING_DECREASED
  │  higher than the next one? ...................... yes → 400 READING_ABOVE_NEXT
  │  save the reading
  │  recalculate the days, save what changed
  └ commit (or undo everything if something fails)
  ← 201 { reading, consumptionSinceLastKwh, monthToDateKwh }
```

**The lock** matters when two requests arrive together. Without it, both could calculate with old data and one result would be lost.

---

## 5. Calculating consumption

### 5.1 The problem

A meter shows a total. Two readings give the consumption **between** them, but the charts and the forecast need a value for **every day**, also for days without a reading. The forecast model requires 30 days in a row with no gap.

### 5.2 The solution, with an example

The difference is spread evenly over the time between the two readings. Days are Jordanian days.

| Reading | Time              | Number |
| ------- | ----------------- | ------ |
| 1       | 5 December, 12:00 | 1000   |
| 2       | 9 December, 12:00 | 1040   |

40 kWh in 4 × 24 hours = 10 kWh per 24 hours:

| Day        | Hours | kWh    | `isInterpolated` |
| ---------- | ----- | ------ | ---------------- |
| 5 December | 12    | 5      | false            |
| 6 December | 24    | 10     | **true**         |
| 7 December | 24    | 10     | **true**         |
| 8 December | 24    | 10     | **true**         |
| 9 December | 12    | 5      | false            |
| **Total**  |       | **40** |                  |

The total of the days is always exactly the difference on the meter. Rounding never adds or loses anything.

### 5.3 Meter replacement

| Reading                           | Number | Counted                                                |
| --------------------------------- | ------ | ------------------------------------------------------ |
| Old meter                         | 1040   |                                                        |
| New meter (`isReplacement: true`) | 3      | nothing: what the old meter used after 1040 is unknown |
| New meter                         | 23     | 20                                                     |

### 5.4 Complete months

`isComplete` is `true` when there is a reading at or before the start of the month and one at or after its end, with no replacement in between.

---

## 6. Demo meters

| Level     | About        | Tier reached in a month |
| --------- | ------------ | ----------------------- |
| `LOW`     | 5 kWh a day  | 1                       |
| `TYPICAL` | 12 kWh a day | 2                       |
| `HIGH`    | 23 kWh a day | 3                       |

There is one reading per day at 20:00 (today: now, if it is not 20:00 yet). Summer, winter and weekends use more, and every day varies a little. New readings continue after existing ones and never overwrite them.

Only meters created with `isSimulated: true` can do this.

---

## 7. Error codes

| Code                        | Status | When                                             |
| --------------------------- | ------ | ------------------------------------------------ |
| `READING_DECREASED`         | 400    | Lower than the previous reading                  |
| `READING_ABOVE_NEXT`        | 400    | An older reading is higher than the one after it |
| `READING_IN_FUTURE`         | 400    | More than 5 minutes in the future                |
| `READING_TOO_OLD`           | 400    | More than 5 years old                            |
| `READING_DUPLICATE_TIME`    | 409    | This meter has a reading at that time            |
| `READING_NOT_FOUND`         | 404    | No such reading on this meter                    |
| `READING_MARKS_REPLACEMENT` | 400    | Deleting it would make the number go down        |
| `METER_NOT_SIMULATED`       | 400    | Not a demo meter                                 |
| `READINGS_UP_TO_DATE`       | 409    | Already a reading today                          |
| `INVALID_DATE_RANGE`        | 400    | `from` after `to`, or outside 2000–2100          |

---

## 8. Files added and changed

| Layer | Added                                                                                                                                                  | Changed                                                                                                                                  |
| ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------- |
| Core  | `IJordanCalendar`, `IConsumptionCalculator`, `SimulationProfiles`, `DateRangeRules`, `DTOs/Common/` (2), `DTOs/Readings/` (6), `DTOs/Consumption/` (2) | `ErrorCodes`, `IReadingRepository`, `IMeterRepository`, `IDailyConsumptionRepository`, `IReadingService`, `IDailyConsumptionService`     |
| Infra | `JordanCalendar`, `ConsumptionCalculator`, `ReadingService.Simulation`, `ReadingMappings`                                                              | `ReadingRepository`, `MeterRepository`, `DailyConsumptionRepository`, `ReadingService`, `DailyConsumptionService`, `DependencyInjection` |
| API   | `ReadingsController`, `ConsumptionController`                                                                                                          | —                                                                                                                                        |

---

## 9. Decisions

| Decision                                                    | Why                                                                                                                       |
| ----------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| Spread the consumption evenly                               | Simple, easy to explain, and gives the forecast the unbroken days it needs. Estimated days are marked.                    |
| Store the days instead of calculating them on every request | The Python model reads `daily_consumption` directly.                                                                      |
| Recalculate from all readings after each change             | Always correct, also for older readings and deletions. Changing one reading in a full year took 0.06 seconds in the test. |
| Days in Jordan time                                         | A reading at 00:30 in Amman is 21:30 UTC of the day before; it must count for the new day.                                |
| Nothing counted for a replacement gap                       | An invented number would end up in the bill.                                                                              |
| A separate calculator without a database                    | Can be tested alone, and the bill (Step 4) can follow the same pattern.                                                   |

---

## 10. Verification

| Check                                                                                                            | Result               |
| ---------------------------------------------------------------------------------------------------------------- | -------------------- |
| Build                                                                                                            | 0 warnings, 0 errors |
| Calculation alone: the example above, rounding, replacement, 300 random meters, every midnight from 2015 to 2026 | **12 of 12**         |
| Through the running API, with PostgreSQL                                                                         | **43 of 43**         |
| Step 2 test repeated                                                                                             | **33 of 33**         |
| Step 1 test repeated                                                                                             | **23 of 23**         |
| Unexpected (500) errors                                                                                          | 0                    |

The API test includes 10 readings sent at the same moment, the same reading sent 6 times at once, a second user trying every endpoint, and a full year of simulated readings (0.1 seconds).

---

## 11. How to test it yourself

1. Start the API, open `http://localhost:5254/scalar` and log in (see Step 2, section 10).
2. Create a demo meter with `POST /api/meters`:

   ```json
   { "meterNumber": "DEMO-1", "companyId": 1, "govCode": "AM", "categoryCode": "SUBSIDIZED", "nickname": "Demo", "isSimulated": true }
   ```

3. `POST /api/meters/{meterId}/readings/simulate` with `{ "days": 365, "profile": "TYPICAL" }` → 201.
4. `GET /api/meters/{meterId}/consumption/monthly` → the months of this year.
5. `GET /api/meters/{meterId}/consumption/daily` → the days of this month.
6. `POST /api/meters/{meterId}/readings` with `"readingKwh": 1` and the current time → 400 `READING_DECREASED`.

---

## 12. Known limitations

- The time must be sent with a time zone. Without one, the server uses its own time zone, which is right only on a computer set to Jordan time.
- Consumption is spread evenly, so a holiday or a hot day between two readings is not visible.
- A very large number (a typing mistake such as 184523 instead of 18452.3) is accepted. The user can delete it.
- A reading cannot be edited, only deleted and entered again.
- The bill and the alerts after a reading follow in Steps 4 and 7.

---

## 13. Line-by-line explanation

The code is shown exactly as it is in the repository. Lines with only brackets are not listed.

### `VoltsightCore/Constants/SimulationProfiles.cs`

The 3 usage levels of a demo meter.

```csharp
1  namespace VoltSight.Core.Constants;
2
3  /// <summary>FR-11: how much a demo meter uses.</summary>
4  public static class SimulationProfiles
5  {
6      public const string Low = "LOW";
7      public const string Typical = "TYPICAL";
8      public const string High = "HIGH";
9  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.Constants`.       |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | Constants only.                                                    |
| 6       | Small home.                                                        |
| 7       | Average home.                                                      |
| 8       | Large home with air conditioning.                                  |

### `VoltsightCore/Constants/ErrorCodes.cs`

The Step 3 codes were added at the end. The earlier codes are explained in Steps 1 and 2.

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
22
23      // Step 3: readings
24      public const string ReadingNotFound = "READING_NOT_FOUND";
25      public const string ReadingDecreased = "READING_DECREASED";
26      public const string ReadingAboveNext = "READING_ABOVE_NEXT";
27      public const string ReadingInFuture = "READING_IN_FUTURE";
28      public const string ReadingTooOld = "READING_TOO_OLD";
29      public const string ReadingDuplicateTime = "READING_DUPLICATE_TIME";
30      public const string ReadingMarksReplacement = "READING_MARKS_REPLACEMENT";
31      public const string MeterNotSimulated = "METER_NOT_SIMULATED";
32      public const string ReadingsUpToDate = "READINGS_UP_TO_DATE";
33      public const string InvalidDateRange = "INVALID_DATE_RANGE";
34  }
```

| Line(s) | Explanation                                                          |
| ------- | -------------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.Constants`.         |
| 3       | Documentation comment, shown in Visual Studio and in the API docs.   |
| 4       | All codes in one place.                                              |
| 6       | Step 2.                                                              |
| 8       | Group title.                                                         |
| 9–14    | Step 1.                                                              |
| 16      | Group title.                                                         |
| 17–21   | Step 2.                                                              |
| 23      | **New in this step:**                                                |
| 24      | No such reading on this meter.                                       |
| 25      | FR-10: the number went down. The app asks “Was the meter replaced?”. |
| 26      | An older reading is higher than the one after it.                    |
| 27      | The reading time has not happened yet.                               |
| 28      | More than 5 years old, usually a wrong year.                         |
| 29      | This meter already has a reading at that moment.                     |
| 30      | Deleting it would make the number go down.                           |
| 31      | FR-11 is for demo meters only.                                       |
| 32      | Nothing left to simulate today.                                      |
| 33      | A wrong period.                                                      |

### `VoltsightCore/DTOs/Common/PagedResponse.cs`

One page of a long list. Alerts and notifications (Step 7) will use it too.

```csharp
1  namespace VoltSight.Core.DTOs.Common;
2
3  /// <summary>One page of a long list, plus the size of the whole list.</summary>
4  public record PagedResponse<T>(IReadOnlyList<T> Items, int Page, int PageSize, int TotalCount);
```

| Line(s) | Explanation                                                                                |
| ------- | ------------------------------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Common`.                             |
| 3       | Documentation comment, shown in Visual Studio and in the API docs.                         |
| 4       | `<T>`: works for any kind of item. `TotalCount` lets the app know if there are more pages. |

### `VoltsightCore/DTOs/Common/DateRangeQuery.cs`

The optional `?from=…&to=…` in an address.

```csharp
1  namespace VoltSight.Core.DTOs.Common;
2
3  /// <summary>Optional period in the address: ?from=2026-12-01&amp;to=2026-12-31. Both days are included.</summary>
4  public class DateRangeQuery
5  {
6      public DateOnly? From { get; set; }
7      public DateOnly? To { get; set; }
8  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Common`.     |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | Not a record, so ASP.NET Core can fill it from the address.        |
| 6       | First day. Null = not given.                                       |
| 7       | Last day, included.                                                |

### `VoltsightCore/DTOs/Readings/ReadingListQuery.cs`

The period plus the page of the reading history.

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  using VoltSight.Core.DTOs.Common;
 3
 4  namespace VoltSight.Core.DTOs.Readings;
 5
 6  /// <summary>Filter and page of the reading history.</summary>
 7  public class ReadingListQuery : DateRangeQuery
 8  {
 9      [Range(1, 100_000)]
10      public int Page { get; set; } = 1;
11
12      [Range(1, 200)]
13      public int PageSize { get; set; } = 50;
14  }
```

| Line(s) | Explanation                                                                     |
| ------- | ------------------------------------------------------------------------------- |
| 1       | The validation attributes.                                                      |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Common`.                      |
| 4       | The logical folder of this file: `VoltSight.Core.DTOs.Readings`.                |
| 6       | Documentation comment, shown in Visual Studio and in the API docs.              |
| 7       | Inherits `From` and `To`.                                                       |
| 9       | Pages start at 1. The upper limit keeps the calculation in the repository safe. |
| 10      | The first page if not given.                                                    |
| 12      | At most 200 per page, so nobody can request the whole table.                    |
| 13      | 50 if not given.                                                                |

### `VoltsightCore/DTOs/Readings/AddReadingRequest.cs`

Body of “add a reading” (FR-09).

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2
 3  namespace VoltSight.Core.DTOs.Readings;
 4
 5  /// <summary>FR-09: a number read from the meter. Nullable + [Required], so a missing value is an error and not 0.</summary>
 6  public class AddReadingRequest
 7  {
 8      /// <summary>The number shown on the meter (total kWh since it was installed), saved with 3 decimals.</summary>
 9      [Required, Range(typeof(decimal), "0", "99999999.999", ParseLimitsInInvariantCulture = true)]
10      public decimal? ReadingKwh { get; set; }
11
12      /// <summary>When the meter was read. Send it with a time zone, e.g. 2026-12-13T19:30:00+03:00.</summary>
13      [Required]
14      public DateTimeOffset? ReadingAt { get; set; }
15
16      /// <summary>FR-10: true for the first reading of a new meter that replaced the old one.</summary>
17      public bool IsReplacement { get; set; }
18  }
```

| Line(s) | Explanation                                                                                                                      |
| ------- | -------------------------------------------------------------------------------------------------------------------------------- |
| 1       | The validation attributes.                                                                                                       |
| 3       | The logical folder of this file: `VoltSight.Core.DTOs.Readings`.                                                                 |
| 5       | Documentation comment, shown in Visual Studio and in the API docs.                                                               |
| 6       | Three fields.                                                                                                                    |
| 8       | Documentation comment, shown in Visual Studio and in the API docs.                                                               |
| 9       | From 0 to 8 digits before the decimal point, more than a real meter shows.                                                       |
| 10      | `decimal` is exact. `?` with `[Required]`: if the app forgets the field, it is an error. Without `?` it would silently become 0. |
| 12      | Documentation comment, shown in Visual Studio and in the API docs.                                                               |
| 13      | Same for the time.                                                                                                               |
| 14      | A moment with its time zone.                                                                                                     |
| 16      | Documentation comment, shown in Visual Studio and in the API docs.                                                               |
| 17      | False if not sent.                                                                                                               |

### `VoltsightCore/DTOs/Readings/ReadingResponse.cs`

One reading, as the app receives it.

```csharp
1  namespace VoltSight.Core.DTOs.Readings;
2
3  public record ReadingResponse(
4      long ReadingId,
5      decimal ReadingKwh,
6      DateTimeOffset ReadingAt,
7      string Source,
8      bool IsReplacement);
```

| Line(s) | Explanation                                                      |
| ------- | ---------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Readings`. |
| 3       | Immutable class with the fields below.                           |
| 4       | Needed to delete it.                                             |
| 5       | The number on the meter.                                         |
| 6       | In UTC.                                                          |
| 7       | `MANUAL` or `SIMULATED`.                                         |
| 8       | First reading of a new meter.                                    |

### `VoltsightCore/DTOs/Readings/ReadingResult.cs`

Answer to “add a reading”.

```csharp
1  namespace VoltSight.Core.DTOs.Readings;
2
3  /// <summary>
4  /// Answer to "add reading". ConsumptionSinceLastKwh is null for the first reading and after a meter replacement.
5  /// MonthToDateKwh is for the current month in Jordan.
6  /// </summary>
7  public record ReadingResult(ReadingResponse Reading, decimal? ConsumptionSinceLastKwh, decimal MonthToDateKwh);
```

| Line(s) | Explanation                                                      |
| ------- | ---------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Readings`. |
| 3–6     | Documentation comment.                                           |
| 7       | Steps 4 and 7 will add the bill and the alerts here.             |

### `VoltsightCore/DTOs/Readings/SimulateReadingsRequest.cs`

Body of “simulate” (FR-11).

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  using VoltSight.Core.Constants;
 3
 4  namespace VoltSight.Core.DTOs.Readings;
 5
 6  /// <summary>FR-11: generate readings for a demo meter.</summary>
 7  public class SimulateReadingsRequest
 8  {
 9      /// <summary>How many days, ending today.</summary>
10      [Required, Range(1, 365)]
11      public int Days { get; set; }
12
13      [Required, AllowedValues(SimulationProfiles.Low, SimulationProfiles.Typical, SimulationProfiles.High,
14          ErrorMessage = "Profile must be LOW, TYPICAL or HIGH.")]
15      public string Profile { get; set; } = null!;
16  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The validation attributes.                                         |
| 2       | Gives access to the types in `VoltSight.Core.Constants`.           |
| 4       | The logical folder of this file: `VoltSight.Core.DTOs.Readings`.   |
| 6       | Documentation comment, shown in Visual Studio and in the API docs. |
| 7       | Two fields.                                                        |
| 9       | Documentation comment, shown in Visual Studio and in the API docs. |
| 10      | At most one year.                                                  |
| 11      | One reading per day.                                               |
| 13      | Only the 3 known levels.                                           |
| 14      | Message for any other value.                                       |
| 15      | The level.                                                         |

### `VoltsightCore/DTOs/Readings/SimulationResult.cs`

Answer to “simulate”.

```csharp
1  namespace VoltSight.Core.DTOs.Readings;
2
3  public record SimulationResult(int GeneratedCount, DateOnly From, DateOnly To, decimal AverageDailyKwh);
```

| Line(s) | Explanation                                                      |
| ------- | ---------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Readings`. |
| 3       | How many readings, for which days, and the average use.          |

### `VoltsightCore/DTOs/Consumption/DailyConsumptionResponse.cs`

The consumption of one day.

```csharp
1  namespace VoltSight.Core.DTOs.Consumption;
2
3  /// <summary>IsInterpolated is true when there was no reading that day, so the value is an estimate.</summary>
4  public record DailyConsumptionResponse(DateOnly Day, decimal Kwh, bool IsInterpolated);
```

| Line(s) | Explanation                                                         |
| ------- | ------------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Consumption`. |
| 3       | Documentation comment, shown in Visual Studio and in the API docs.  |
| 4       | `DateOnly` becomes `"2026-12-15"` in JSON.                          |

### `VoltsightCore/DTOs/Consumption/MonthlyConsumptionResponse.cs`

The consumption of one month.

```csharp
1  namespace VoltSight.Core.DTOs.Consumption;
2
3  /// <summary>Month is "2026-12". Days counts the days with data. IsComplete is true when the whole month is known.</summary>
4  public record MonthlyConsumptionResponse(string Month, decimal Kwh, int Days, bool IsComplete);
```

| Line(s) | Explanation                                                               |
| ------- | ------------------------------------------------------------------------- |
| 1       | The logical folder of this file: `VoltSight.Core.DTOs.Consumption`.       |
| 3       | Documentation comment, shown in Visual Studio and in the API docs.        |
| 4       | `IsComplete` tells the app whether the month can be compared with others. |

### `VoltsightCore/Validation/DateRangeRules.cs`

The checks for a period, written once for all endpoints.

```csharp
 1  using VoltSight.Core.Constants;
 2  using VoltSight.Core.DTOs.Common;
 3  using VoltSight.Core.Exceptions;
 4
 5  namespace VoltSight.Core.Validation;
 6
 7  /// <summary>The rules for a period sent by the app.</summary>
 8  public static class DateRangeRules
 9  {
10      public const int MinYear = 2000;
11      public const int MaxYear = 2100;
12
13      /// <summary>Throws BusinessRuleException when the period is backwards or outside 2000-2100.</summary>
14      public static void EnsureValid(this DateRangeQuery period)
15      {
16          if (period.From > period.To)
17              throw new BusinessRuleException("The 'from' date must not be after the 'to' date.", ErrorCodes.InvalidDateRange);
18
19          if (period.From?.Year is < MinYear or > MaxYear || period.To?.Year is < MinYear or > MaxYear)
20              throw new BusinessRuleException($"Dates must be between the years {MinYear} and {MaxYear}.", ErrorCodes.InvalidDateRange);
21      }
22  }
```

| Line(s) | Explanation                                                                            |
| ------- | -------------------------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.Constants`.                               |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Common`.                             |
| 3       | Gives access to the types in `VoltSight.Core.Exceptions`.                              |
| 5       | The logical folder of this file: `VoltSight.Core.Validation`.                          |
| 7       | Documentation comment, shown in Visual Studio and in the API docs.                     |
| 8       | Holds an extension method.                                                             |
| 10      | Earliest year accepted.                                                                |
| 11      | Latest year accepted. The limits also prevent errors at the very ends of the calendar. |
| 13      | Documentation comment, shown in Visual Studio and in the API docs.                     |
| 14      | Callable as `period.EnsureValid()`.                                                    |
| 16      | If one of them is null, this comparison is false, so it passes.                        |
| 17      | 400.                                                                                   |
| 19      | Checks the year of each date that was given.                                           |
| 20      | 400.                                                                                   |

### `VoltsightCore/Services/IJordanCalendar.cs`

The only place that knows about Jordan's time zone.

```csharp
 1  namespace VoltSight.Core.Services;
 2
 3  /// <summary>Days and months as they are in Jordan, whatever the time zone of the server or phone.</summary>
 4  public interface IJordanCalendar
 5  {
 6      /// <summary>The current moment, in UTC.</summary>
 7      DateTimeOffset Now { get; }
 8      DateOnly Today { get; }
 9
10      /// <summary>The Jordanian day on which this moment falls.</summary>
11      DateOnly DayOf(DateTimeOffset moment);
12
13      /// <summary>The moment this time of day happens in Jordan, in UTC.</summary>
14      DateTimeOffset At(DateOnly day, TimeOnly time);
15
16      /// <summary>The moment this day starts in Jordan (midnight), in UTC.</summary>
17      DateTimeOffset StartOf(DateOnly day);
18  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | The logical folder of this file: `VoltSight.Core.Services`.        |
| 3       | Documentation comment, shown in Visual Studio and in the API docs. |
| 4       | A small interface, so tests can use a different clock.             |
| 6       | Documentation comment, shown in Visual Studio and in the API docs. |
| 7       | The current moment.                                                |
| 8       | Today in Jordan. At 22:00 UTC it is already tomorrow in Jordan.    |
| 10      | Documentation comment, shown in Visual Studio and in the API docs. |
| 11      | For “to which day does this reading belong?”.                      |
| 13      | Documentation comment, shown in Visual Studio and in the API docs. |
| 14      | For “20:00 on that day”.                                           |
| 16      | Documentation comment, shown in Visual Studio and in the API docs. |
| 17      | For “where does this day begin?”.                                  |

### `voltsigtInfra/Services/JordanCalendar.cs`

Implements the calendar with the time zone data of .NET.

```csharp
 1  using VoltSight.Core.Services;
 2
 3  namespace VoltSight.Infrastructure.Services;
 4
 5  public class JordanCalendar(TimeProvider clock) : IJordanCalendar
 6  {
 7      private static readonly TimeZoneInfo Zone = TimeZoneInfo.FindSystemTimeZoneById("Asia/Amman");
 8
 9      public DateTimeOffset Now => clock.GetUtcNow();
10
11      public DateOnly Today => DayOf(Now);
12
13      public DateOnly DayOf(DateTimeOffset moment) =>
14          DateOnly.FromDateTime(TimeZoneInfo.ConvertTime(moment, Zone).DateTime);
15
16      public DateTimeOffset At(DateOnly day, TimeOnly time)
17      {
18          var local = day.ToDateTime(time);
19          // When the clock goes back, this time happens twice; the first one is meant.
20          var offset = Zone.IsAmbiguousTime(local)
21              ? Zone.GetAmbiguousTimeOffsets(local).Max()
22              : Zone.GetUtcOffset(local);
23          return new DateTimeOffset(local, offset).ToUniversalTime();
24      }
25
26      public DateTimeOffset StartOf(DateOnly day) => At(day, TimeOnly.MinValue);
27  }
```

| Line(s) | Explanation                                                                  |
| ------- | ---------------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.Services`.                      |
| 3       | The logical folder of this file: `VoltSight.Infrastructure.Services`.        |
| 5       | `TimeProvider` is .NET's clock.                                              |
| 7       | Loaded once. `Asia/Amman` works on Windows and Linux.                        |
| 9       | UTC.                                                                         |
| 11      | The current moment → day.                                                    |
| 13      | The public method.                                                           |
| 14      | Converts to Jordan time, then keeps only the date.                           |
| 16      | The public method.                                                           |
| 18      | Date + time, still without a time zone.                                      |
| 19      | Until 2022 Jordan changed its clocks, and in autumn midnight happened twice. |
| 20      | Difference from UTC at that moment:                                          |
| 21      | the first of the two,                                                        |
| 22      | or simply the normal one (+03:00 today).                                     |
| 23      | Combined and converted to UTC, which PostgreSQL requires.                    |
| 26      | Midnight.                                                                    |

### `VoltsightCore/Services/IConsumptionCalculator.cs`

The FR-12 calculation as a separate interface without a database, so it can be tested alone.

```csharp
 1  using VoltSight.Core.Entities;
 2
 3  namespace VoltSight.Core.Services;
 4
 5  /// <summary>
 6  /// FR-12: turns cumulative readings into consumption. Pure calculation, no database.
 7  /// The readings must belong to one meter and be ordered by time.
 8  /// </summary>
 9  public interface IConsumptionCalculator
10  {
11      /// <summary>
12      /// Consumption of each day. The difference between two readings is spread evenly over the time between them,
13      /// so days without a reading get a value too (IsInterpolated = true).
14      /// Nothing is counted between an old meter's last reading and its replacement's first one: it is unknown.
15      /// </summary>
16      IReadOnlyList<DailyConsumption> CalculateDaily(IReadOnlyList<Reading> readings);
17
18      /// <summary>True when consumption is known for the whole period: readings on both sides and no meter replacement inside.</summary>
19      bool IsFullyCovered(IReadOnlyList<Reading> readings, DateTimeOffset start, DateTimeOffset end);
20  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.Entities`.            |
| 3       | The logical folder of this file: `VoltSight.Core.Services`.        |
| 5–8     | Documentation comment.                                             |
| 9       | Two questions about a list of readings.                            |
| 11–15   | Documentation comment.                                             |
| 16      | How much was used on each day?                                     |
| 18      | Documentation comment, shown in Visual Studio and in the API docs. |
| 19      | Do we know everything about this period?                           |

### `voltsigtInfra/Services/ConsumptionCalculator.cs`

The heart of this step. Section 5.2 has a worked example.

```csharp
 1  using VoltSight.Core.Entities;
 2  using VoltSight.Core.Services;
 3
 4  namespace VoltSight.Infrastructure.Services;
 5
 6  public class ConsumptionCalculator(IJordanCalendar calendar) : IConsumptionCalculator
 7  {
 8      public IReadOnlyList<DailyConsumption> CalculateDaily(IReadOnlyList<Reading> readings)
 9      {
10          var kwhByDay = new SortedDictionary<DateOnly, decimal>();
11
12          for (var i = 1; i < readings.Count; i++)
13          {
14              if (!readings[i].IsReplacement)
15                  Spread(readings[i - 1], readings[i], kwhByDay);
16          }
17
18          var readingDays = readings.Select(r => calendar.DayOf(r.ReadingAt)).ToHashSet();
19          return kwhByDay
20              .Select(x => new DailyConsumption
21              {
22                  MeterId = readings[0].MeterId,
23                  Day = x.Key,
24                  Kwh = x.Value,
25                  IsInterpolated = !readingDays.Contains(x.Key),
26              })
27              .ToList();
28      }
29
30      public bool IsFullyCovered(IReadOnlyList<Reading> readings, DateTimeOffset start, DateTimeOffset end)
31      {
32          if (readings.Count == 0 || readings[0].ReadingAt > start || readings[^1].ReadingAt < end)
33              return false;
34
35          for (var i = 1; i < readings.Count; i++)
36          {
37              if (readings[i].IsReplacement && readings[i - 1].ReadingAt < end && readings[i].ReadingAt > start)
38                  return false;
39          }
40          return true;
41      }
42
43      /// <summary>Splits the consumption between two readings over the days, in proportion to time.</summary>
44      private void Spread(Reading from, Reading to, SortedDictionary<DateOnly, decimal> kwhByDay)
45      {
46          var total = to.ReadingKwh - from.ReadingKwh;
47          var duration = (to.ReadingAt - from.ReadingAt).Ticks;
48          var assigned = 0m;
49
50          for (var day = calendar.DayOf(from.ReadingAt); ; day = day.AddDays(1))
51          {
52              var dayEnd = calendar.StartOf(day.AddDays(1));
53              var end = dayEnd < to.ReadingAt ? dayEnd : to.ReadingAt;
54
55              // Rounding the running total (not each day) keeps the sum equal to the meter's difference.
56              var elapsed = (end - from.ReadingAt).Ticks;
57              var runningTotal = Math.Round(total * elapsed / duration, 3, MidpointRounding.AwayFromZero);
58              kwhByDay[day] = kwhByDay.GetValueOrDefault(day) + runningTotal - assigned;
59              assigned = runningTotal;
60
61              if (end == to.ReadingAt)
62                  return;
63          }
64      }
65  }
```

| Line(s) | Explanation                                                                    |
| ------- | ------------------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.Entities`.                        |
| 2       | Gives access to the types in `VoltSight.Core.Services`.                        |
| 4       | The logical folder of this file: `VoltSight.Infrastructure.Services`.          |
| 6       | Needs only the calendar.                                                       |
| 8       | **kWh per day.**                                                               |
| 10      | Day → kWh, sorted by day.                                                      |
| 12      | Every pair of neighbouring readings.                                           |
| 14      | Old meter → new meter: unknown, so skip.                                       |
| 15      | Otherwise share the difference over the days.                                  |
| 18      | The days that have a reading.                                                  |
| 19      | Turn the result into entities:                                                 |
| 20      | one row per day,                                                               |
| 22      | the meter,                                                                     |
| 23      | the day,                                                                       |
| 24      | the kWh,                                                                       |
| 25      | and whether it is an estimate (no reading that day).                           |
| 27      | Builds the list.                                                               |
| 30      | **Is the period complete?**                                                    |
| 32      | No readings, or they start too late or end too early…                          |
| 33      | …no.                                                                           |
| 35      | Look for a meter replacement…                                                  |
| 37      | …whose gap touches the period.                                                 |
| 38      | Then part of it is unknown.                                                    |
| 40      | Everything is known.                                                           |
| 43      | Documentation comment, shown in Visual Studio and in the API docs.             |
| 44      | **Share one difference over the days.**                                        |
| 46      | kWh between the two readings.                                                  |
| 47      | Time between them, in ticks (whole numbers, so no rounding errors).            |
| 48      | kWh already given to earlier days.                                             |
| 50      | From the first reading's day on. The loop ends with the `return` below.        |
| 52      | Next midnight in Jordan.                                                       |
| 53      | The part of this day that counts ends at midnight or at the second reading.    |
| 55      | Why the running total is rounded.                                              |
| 56      | Time since the first reading.                                                  |
| 57      | kWh used up to this moment, with 3 decimals.                                   |
| 58      | This day gets the increase. A day with several readings adds up several parts. |
| 59      | Remember it for the next day.                                                  |
| 61      | Reached the second reading:                                                    |
| 62      | done.                                                                          |

### `VoltsightCore/Repositories/IReadingRepository.cs`

Two queries are added.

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
11
12      /// <summary>All readings of a meter, oldest first.</summary>
13      Task<IReadOnlyList<Reading>> ListByMeterAsync(long meterId, CancellationToken ct = default);
14
15      /// <summary>One page, newest first, with the total number of matches. <paramref name="before"/> is not included.</summary>
16      Task<(IReadOnlyList<Reading> Items, int TotalCount)> GetPageAsync(
17          long meterId, DateTimeOffset? from, DateTimeOffset? before, int page, int pageSize, CancellationToken ct = default);
18  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.Entities`.            |
| 2       | Gives access to the types in `VoltSight.Core.Repositories.Base`.   |
| 4       | The logical folder of this file: `VoltSight.Core.Repositories`.    |
| 6       | Documentation comment, shown in Visual Studio and in the API docs. |
| 7       | Keeps the shared operations.                                       |
| 9       | Documentation comment, shown in Visual Studio and in the API docs. |
| 10      | From Step 2.                                                       |
| 12      | Documentation comment, shown in Visual Studio and in the API docs. |
| 13      | For the calculation.                                               |
| 15      | Documentation comment, shown in Visual Studio and in the API docs. |
| 16      | For the history. Returns two values at once.                       |
| 17      | The filter and the page.                                           |

### `voltsigtInfra/Repositories/ReadingRepository.cs`

The reading queries.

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
17
18      public async Task<IReadOnlyList<Reading>> ListByMeterAsync(long meterId, CancellationToken ct = default) =>
19          await Set.AsNoTracking()
20              .Where(r => r.MeterId == meterId)
21              .OrderBy(r => r.ReadingAt)
22              .ToListAsync(ct);
23
24      public async Task<(IReadOnlyList<Reading> Items, int TotalCount)> GetPageAsync(
25          long meterId, DateTimeOffset? from, DateTimeOffset? before, int page, int pageSize, CancellationToken ct = default)
26      {
27          var query = Set.AsNoTracking().Where(r => r.MeterId == meterId);
28          if (from is not null)
29              query = query.Where(r => r.ReadingAt >= from);
30          if (before is not null)
31              query = query.Where(r => r.ReadingAt < before);
32
33          var total = await query.CountAsync(ct);
34          var items = await query
35              .OrderByDescending(r => r.ReadingAt)
36              .Skip((page - 1) * pageSize)
37              .Take(pageSize)
38              .ToListAsync(ct);
39          return (items, total);
40      }
41  }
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
| 11      | Step 2: newest reading per meter.                                          |
| 12      | Read-only.                                                                 |
| 13      | The requested meters.                                                      |
| 14      | One group per meter.                                                       |
| 15      | The newest of each.                                                        |
| 16      | Runs it.                                                                   |
| 18      | **All readings, oldest first.**                                            |
| 19      | Read-only.                                                                 |
| 20      | One meter.                                                                 |
| 21      | By time.                                                                   |
| 22      | Runs it.                                                                   |
| 24      | **One page.**                                                              |
| 25      | The filter and the page.                                                   |
| 27      | Start: this meter's readings. Not run yet.                                 |
| 28      | Only if a first day was given:                                             |
| 29      | add a condition.                                                           |
| 30      | Only if a last day was given:                                              |
| 31      | add a condition.                                                           |
| 33      | Query 1: how many in total.                                                |
| 34      | Query 2: the page.                                                         |
| 35      | Newest first.                                                              |
| 36      | Skip the earlier pages.                                                    |
| 37      | Take one page.                                                             |
| 38      | Runs it.                                                                   |
| 39      | Both values.                                                               |

### `VoltsightCore/Repositories/IDailyConsumptionRepository.cs`

The daily consumption queries.

```csharp
 1  using VoltSight.Core.Entities;
 2  using VoltSight.Core.Repositories.Base;
 3
 4  namespace VoltSight.Core.Repositories;
 5
 6  /// <summary>Data access for <see cref="DailyConsumption"/>.</summary>
 7  public interface IDailyConsumptionRepository : IRepository<DailyConsumption>
 8  {
 9      /// <summary>The days of a meter from <paramref name="from"/> to <paramref name="to"/> (both included), oldest first.</summary>
10      Task<IReadOnlyList<DailyConsumption>> ListPeriodAsync(long meterId, DateOnly from, DateOnly to, CancellationToken ct = default);
11
12      /// <summary>All days of a meter, tracked, so that changes to them are saved.</summary>
13      Task<IReadOnlyList<DailyConsumption>> ListForUpdateAsync(long meterId, CancellationToken ct = default);
14  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.Entities`.            |
| 2       | Gives access to the types in `VoltSight.Core.Repositories.Base`.   |
| 4       | The logical folder of this file: `VoltSight.Core.Repositories`.    |
| 6       | Documentation comment, shown in Visual Studio and in the API docs. |
| 7       | Keeps the shared operations.                                       |
| 9       | Documentation comment, shown in Visual Studio and in the API docs. |
| 10      | For showing.                                                       |
| 12      | Documentation comment, shown in Visual Studio and in the API docs. |
| 13      | For changing.                                                      |

### `voltsigtInfra/Repositories/DailyConsumptionRepository.cs`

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
 9  public class DailyConsumptionRepository(VoltSightDbContext db) : Repository<DailyConsumption>(db), IDailyConsumptionRepository
10  {
11      public async Task<IReadOnlyList<DailyConsumption>> ListPeriodAsync(long meterId, DateOnly from, DateOnly to, CancellationToken ct = default) =>
12          await Set.AsNoTracking()
13              .Where(d => d.MeterId == meterId && d.Day >= from && d.Day <= to)
14              .OrderBy(d => d.Day)
15              .ToListAsync(ct);
16
17      public async Task<IReadOnlyList<DailyConsumption>> ListForUpdateAsync(long meterId, CancellationToken ct = default) =>
18          await Set.Where(d => d.MeterId == meterId).ToListAsync(ct);
19  }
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
| 11      | Days of a period.                                                          |
| 12      | Read-only.                                                                 |
| 13      | One meter, both days included.                                             |
| 14      | By day.                                                                    |
| 15      | Runs it.                                                                   |
| 17      | All days of a meter.                                                       |
| 18      | No `AsNoTracking`: EF Core watches these rows and saves what changes.      |

### `voltsigtInfra/Repositories/MeterRepository.cs`

One method is added to the Step 2 file: `LockAsync`.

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
26      public Task LockAsync(long meterId, CancellationToken ct = default) =>
27          Db.Database.ExecuteSqlAsync($"SELECT 1 FROM public.meter WHERE meter_id = {meterId} FOR UPDATE", ct);
28
29      public Task<bool> UserHasSubsidizedMeterAsync(long userId, CancellationToken ct = default) =>
30          Set.AnyAsync(m => m.UserId == userId && m.CategoryCode == SubscriberCategories.Subsidized, ct);
31
32      public Task<bool> NumberExistsAsync(long companyId, string meterNumber, long? exceptMeterId = null, CancellationToken ct = default) =>
33          Set.AnyAsync(m => m.CompanyId == companyId && m.MeterNumber == meterNumber
34                            && (exceptMeterId == null || m.MeterId != exceptMeterId), ct);
35  }
```

| Line(s) | Explanation                                                                                                                          |
| ------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| 1       | Gives access to the types in `Microsoft.EntityFrameworkCore`.                                                                        |
| 2       | Gives access to the types in `VoltSight.Core.Constants`.                                                                             |
| 3       | Gives access to the types in `VoltSight.Core.Entities`.                                                                              |
| 4       | Gives access to the types in `VoltSight.Core.Repositories`.                                                                          |
| 5       | Gives access to the types in `VoltSight.Infrastructure.Data`.                                                                        |
| 6       | Gives access to the types in `VoltSight.Infrastructure.Repositories.Base`.                                                           |
| 8       | The logical folder of this file: `VoltSight.Infrastructure.Repositories`.                                                            |
| 10      | Step 2.                                                                                                                              |
| 12–15   | Step 2.                                                                                                                              |
| 17–21   | Step 2.                                                                                                                              |
| 23–24   | Step 2.                                                                                                                              |
| 26      | **New.** Lets only one request at a time change a meter's readings.                                                                  |
| 27      | `FOR UPDATE` locks the meter's row until the transaction ends. `{meterId}` is sent as a parameter, so SQL injection is not possible. |
| 29–30   | Step 2.                                                                                                                              |
| 32–34   | Step 2.                                                                                                                              |

### `voltsigtInfra/Mappings/ReadingMappings.cs`

Converts readings and days to responses.

```csharp
 1  using VoltSight.Core.DTOs.Consumption;
 2  using VoltSight.Core.DTOs.Readings;
 3  using VoltSight.Core.Entities;
 4
 5  namespace VoltSight.Infrastructure.Mappings;
 6
 7  /// <summary>Converts readings and daily consumption to response DTOs.</summary>
 8  public static class ReadingMappings
 9  {
10      public static ReadingResponse ToResponse(this Reading r) =>
11          new(r.ReadingId, r.ReadingKwh, r.ReadingAt, r.Source, r.IsReplacement);
12
13      public static DailyConsumptionResponse ToResponse(this DailyConsumption d) =>
14          new(d.Day, d.Kwh, d.IsInterpolated);
15  }
```

| Line(s) | Explanation                                                           |
| ------- | --------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Consumption`.       |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Readings`.          |
| 3       | Gives access to the types in `VoltSight.Core.Entities`.               |
| 5       | The logical folder of this file: `VoltSight.Infrastructure.Mappings`. |
| 7       | Documentation comment, shown in Visual Studio and in the API docs.    |
| 8       | Extension methods.                                                    |
| 10      | A reading.                                                            |
| 11      | Copies 5 fields.                                                      |
| 13      | A day.                                                                |
| 14      | Copies 3 fields.                                                      |

### `VoltsightCore/Services/IDailyConsumptionService.cs`

What the API can do with consumption.

```csharp
 1  using VoltSight.Core.DTOs.Common;
 2  using VoltSight.Core.DTOs.Consumption;
 3  using VoltSight.Core.Entities;
 4  using VoltSight.Core.Services.Base;
 5
 6  namespace VoltSight.Core.Services;
 7
 8  /// <summary>FR-12: daily and monthly consumption of the user's meters.</summary>
 9  public interface IDailyConsumptionService : IBaseService<DailyConsumption>
10  {
11      /// <summary>Without a period: the current month until today.</summary>
12      Task<IReadOnlyList<DailyConsumptionResponse>> GetDailyAsync(long userId, long meterId, DateRangeQuery period, CancellationToken ct = default);
13
14      /// <summary>The months of a year that have data. Without a year: the current year.</summary>
15      Task<IReadOnlyList<MonthlyConsumptionResponse>> GetMonthlyAsync(long userId, long meterId, int? year, CancellationToken ct = default);
16
17      /// <summary>
18      /// Brings the stored days in line with the readings and returns the current month's total.
19      /// Call it in the same transaction as the change to the readings.
20      /// </summary>
21      Task<decimal> RebuildAsync(long meterId, IReadOnlyList<Reading> orderedReadings, CancellationToken ct = default);
22  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Common`.         |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Consumption`.    |
| 3       | Gives access to the types in `VoltSight.Core.Entities`.            |
| 4       | Gives access to the types in `VoltSight.Core.Services.Base`.       |
| 6       | The logical folder of this file: `VoltSight.Core.Services`.        |
| 8       | Documentation comment, shown in Visual Studio and in the API docs. |
| 9       | Keeps the shared operations.                                       |
| 11      | Documentation comment, shown in Visual Studio and in the API docs. |
| 12      | FR-12.                                                             |
| 14      | Documentation comment, shown in Visual Studio and in the API docs. |
| 15      | FR-12.                                                             |
| 17–20   | Documentation comment.                                             |
| 21      | For `ReadingService`.                                              |

### `voltsigtInfra/Services/DailyConsumptionService.cs`

Shows the consumption and keeps the stored days correct.

```csharp
 1  using VoltSight.Core.DTOs.Common;
 2  using VoltSight.Core.DTOs.Consumption;
 3  using VoltSight.Core.Entities;
 4  using VoltSight.Core.Repositories;
 5  using VoltSight.Core.Repositories.Base;
 6  using VoltSight.Core.Services;
 7  using VoltSight.Core.Validation;
 8  using VoltSight.Infrastructure.Mappings;
 9  using VoltSight.Infrastructure.Services.Base;
10
11  namespace VoltSight.Infrastructure.Services;
12
13  /// <summary>FR-12: daily and monthly consumption of the user's meters.</summary>
14  public class DailyConsumptionService(
15      IDailyConsumptionRepository repository,
16      IReadingRepository readings,
17      IMeterService meters,
18      IConsumptionCalculator calculator,
19      IJordanCalendar calendar,
20      IUnitOfWork unitOfWork)
21      : BaseService<DailyConsumption>(repository, unitOfWork), IDailyConsumptionService
22  {
23      protected new IDailyConsumptionRepository Repository { get; } = repository;
24
25      public async Task<IReadOnlyList<DailyConsumptionResponse>> GetDailyAsync(long userId, long meterId, DateRangeQuery period, CancellationToken ct = default)
26      {
27          await meters.GetOwnedAsync(userId, meterId, ct);
28
29          var to = period.To ?? calendar.Today;
30          var from = period.From ?? FirstOfMonth(to);
31          new DateRangeQuery { From = from, To = to }.EnsureValid();
32
33          return (await Repository.ListPeriodAsync(meterId, from, to, ct)).Select(d => d.ToResponse()).ToList();
34      }
35
36      public async Task<IReadOnlyList<MonthlyConsumptionResponse>> GetMonthlyAsync(long userId, long meterId, int? year, CancellationToken ct = default)
37      {
38          await meters.GetOwnedAsync(userId, meterId, ct);
39
40          var y = year ?? calendar.Today.Year;
41          var days = await Repository.ListPeriodAsync(meterId, new DateOnly(y, 1, 1), new DateOnly(y, 12, 31), ct);
42          var allReadings = await readings.ListByMeterAsync(meterId, ct);
43
44          return days
45              .GroupBy(d => FirstOfMonth(d.Day))
46              .Select(month => new MonthlyConsumptionResponse(
47                  $"{month.Key.Year:0000}-{month.Key.Month:00}",
48                  month.Sum(d => d.Kwh),
49                  month.Count(),
50                  calculator.IsFullyCovered(allReadings, calendar.StartOf(month.Key), calendar.StartOf(month.Key.AddMonths(1)))))
51              .ToList();
52      }
53
54      public async Task<decimal> RebuildAsync(long meterId, IReadOnlyList<Reading> orderedReadings, CancellationToken ct = default)
55      {
56          var calculated = calculator.CalculateDaily(orderedReadings);
57          var stored = (await Repository.ListForUpdateAsync(meterId, ct)).ToDictionary(d => d.Day);
58
59          // Days that did not change are not written again.
60          foreach (var day in calculated)
61          {
62              if (stored.Remove(day.Day, out var existing))
63              {
64                  existing.Kwh = day.Kwh;
65                  existing.IsInterpolated = day.IsInterpolated;
66              }
67              else
68              {
69                  await Repository.AddAsync(day, ct);
70              }
71          }
72
73          // What is left has no consumption any more, e.g. after a reading was deleted.
74          foreach (var day in stored.Values)
75              Repository.Remove(day);
76
77          await UnitOfWork.SaveChangesAsync(ct);
78
79          var monthStart = FirstOfMonth(calendar.Today);
80          return calculated.Where(d => d.Day >= monthStart).Sum(d => d.Kwh);
81      }
82
83      private static DateOnly FirstOfMonth(DateOnly day) => new(day.Year, day.Month, 1);
84  }
```

| Line(s) | Explanation                                                            |
| ------- | ---------------------------------------------------------------------- |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Common`.             |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Consumption`.        |
| 3       | Gives access to the types in `VoltSight.Core.Entities`.                |
| 4       | Gives access to the types in `VoltSight.Core.Repositories`.            |
| 5       | Gives access to the types in `VoltSight.Core.Repositories.Base`.       |
| 6       | Gives access to the types in `VoltSight.Core.Services`.                |
| 7       | Gives access to the types in `VoltSight.Core.Validation`.              |
| 8       | Gives access to the types in `VoltSight.Infrastructure.Mappings`.      |
| 9       | Gives access to the types in `VoltSight.Infrastructure.Services.Base`. |
| 11      | The logical folder of this file: `VoltSight.Infrastructure.Services`.  |
| 13      | Documentation comment, shown in Visual Studio and in the API docs.     |
| 14      | Dependencies arrive as interfaces.                                     |
| 15      | The stored days.                                                       |
| 16      | To know whether a month is complete.                                   |
| 17      | The ownership check from Step 2.                                       |
| 18      | The calculation.                                                       |
| 19      | Today, month borders.                                                  |
| 20      | Saves.                                                                 |
| 21      | Shared operations.                                                     |
| 23      | Its own repository type.                                               |
| 25      | **Per day.**                                                           |
| 27      | 404 if the meter is not mine.                                          |
| 29      | Until today if not given.                                              |
| 30      | From the 1st of that month if not given.                               |
| 31      | 400 for a wrong period.                                                |
| 33      | Load, convert, return.                                                 |
| 36      | **Per month.**                                                         |
| 38      | Ownership check.                                                       |
| 40      | This year if not given.                                                |
| 41      | All days of the year.                                                  |
| 42      | For `IsComplete`.                                                      |
| 44      | From the days:                                                         |
| 45      | group by month,                                                        |
| 46      | one result per month:                                                  |
| 47      | “2026-12”,                                                             |
| 48      | total kWh,                                                             |
| 49      | number of days with data,                                              |
| 50      | complete or not.                                                       |
| 51      | Builds the list.                                                       |
| 54      | **Update the stored days after a change.**                             |
| 56      | How the days should be.                                                |
| 57      | How they are in the database.                                          |
| 59      | EF Core compares old and new values and writes only real changes.      |
| 60      | Every day that should exist:                                           |
| 62      | already stored? Then take it off the “stored” list,                    |
| 64      | update the kWh                                                         |
| 65      | and the mark.                                                          |
| 67      | Not stored yet:                                                        |
| 69      | add it.                                                                |
| 73      | These days should no longer exist.                                     |
| 74      | Each of them:                                                          |
| 75      | delete it.                                                             |
| 77      | Writes everything.                                                     |
| 79      | The 1st of this month.                                                 |
| 80      | Total of the current month.                                            |
| 83      | Small helper.                                                          |

### `VoltsightCore/Services/IReadingService.cs`

What the API can do with readings.

```csharp
 1  using VoltSight.Core.DTOs.Common;
 2  using VoltSight.Core.DTOs.Readings;
 3  using VoltSight.Core.Entities;
 4  using VoltSight.Core.Services.Base;
 5
 6  namespace VoltSight.Core.Services;
 7
 8  /// <summary>FR-09, FR-10, FR-11 and UC-04: the readings of the user's meters.</summary>
 9  public interface IReadingService : IBaseService<Reading>
10  {
11      /// <summary>The reading history, newest first.</summary>
12      Task<PagedResponse<ReadingResponse>> ListAsync(long userId, long meterId, ReadingListQuery query, CancellationToken ct = default);
13
14      /// <summary>FR-09 / FR-10: saves a reading and updates the consumption. It may be older than the last reading.</summary>
15      Task<ReadingResult> AddAsync(long userId, long meterId, AddReadingRequest request, CancellationToken ct = default);
16
17      /// <summary>Deletes a reading entered by mistake and updates the consumption.</summary>
18      Task RemoveAsync(long userId, long meterId, long readingId, CancellationToken ct = default);
19
20      /// <summary>FR-11: adds one reading per day until today, continuing after the last reading.</summary>
21      Task<SimulationResult> SimulateAsync(long userId, long meterId, SimulateReadingsRequest request, CancellationToken ct = default);
22  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.DTOs.Common`.         |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Readings`.       |
| 3       | Gives access to the types in `VoltSight.Core.Entities`.            |
| 4       | Gives access to the types in `VoltSight.Core.Services.Base`.       |
| 6       | The logical folder of this file: `VoltSight.Core.Services`.        |
| 8       | Documentation comment, shown in Visual Studio and in the API docs. |
| 9       | Keeps the shared operations.                                       |
| 11      | Documentation comment, shown in Visual Studio and in the API docs. |
| 12      | History.                                                           |
| 14      | Documentation comment, shown in Visual Studio and in the API docs. |
| 15      | FR-09 and FR-10.                                                   |
| 17      | Documentation comment, shown in Visual Studio and in the API docs. |
| 18      | Correct a mistake.                                                 |
| 20      | Documentation comment, shown in Visual Studio and in the API docs. |
| 21      | FR-11.                                                             |

### `voltsigtInfra/Services/ReadingService.cs`

All rules for readings.

```csharp
  1  using System.Globalization;
  2  using VoltSight.Core.Constants;
  3  using VoltSight.Core.DTOs.Common;
  4  using VoltSight.Core.DTOs.Readings;
  5  using VoltSight.Core.Entities;
  6  using VoltSight.Core.Exceptions;
  7  using VoltSight.Core.Repositories;
  8  using VoltSight.Core.Repositories.Base;
  9  using VoltSight.Core.Services;
 10  using VoltSight.Core.Validation;
 11  using VoltSight.Infrastructure.Mappings;
 12  using VoltSight.Infrastructure.Services.Base;
 13
 14  namespace VoltSight.Infrastructure.Services;
 15
 16  /// <summary>FR-09, FR-10 and UC-04: the readings of the user's meters. FR-11 is in ReadingService.Simulation.cs.</summary>
 17  public partial class ReadingService(
 18      IReadingRepository repository,
 19      IMeterRepository meterRepository,
 20      IMeterService meters,
 21      IDailyConsumptionService consumption,
 22      IJordanCalendar calendar,
 23      IUnitOfWork unitOfWork)
 24      : BaseService<Reading>(repository, unitOfWork), IReadingService
 25  {
 26      /// <summary>Phone clocks are not exact, so a reading may be slightly ahead of the server.</summary>
 27      private static readonly TimeSpan ClockTolerance = TimeSpan.FromMinutes(5);
 28      private const int MaxAgeYears = 5;
 29
 30      protected new IReadingRepository Repository { get; } = repository;
 31
 32      public async Task<PagedResponse<ReadingResponse>> ListAsync(long userId, long meterId, ReadingListQuery query, CancellationToken ct = default)
 33      {
 34          await meters.GetOwnedAsync(userId, meterId, ct);
 35          query.EnsureValid();
 36
 37          DateTimeOffset? from = query.From is { } first ? calendar.StartOf(first) : null;
 38          DateTimeOffset? before = query.To is { } last ? calendar.StartOf(last.AddDays(1)) : null;
 39
 40          var (items, total) = await Repository.GetPageAsync(meterId, from, before, query.Page, query.PageSize, ct);
 41          return new PagedResponse<ReadingResponse>(items.Select(r => r.ToResponse()).ToList(), query.Page, query.PageSize, total);
 42      }
 43
 44      public async Task<ReadingResult> AddAsync(long userId, long meterId, AddReadingRequest request, CancellationToken ct = default)
 45      {
 46          var reading = new Reading
 47          {
 48              MeterId = meterId,
 49              ReadingKwh = Math.Round(request.ReadingKwh!.Value, 3, MidpointRounding.AwayFromZero),
 50              ReadingAt = ToWholeSecond(request.ReadingAt!.Value),
 51              Source = ReadingSources.Manual,
 52              IsReplacement = request.IsReplacement,
 53          };
 54          EnsureAcceptableTime(reading.ReadingAt);
 55
 56          Reading? previous = null;
 57          var monthToDate = await ChangeReadingsAsync(userId, meterId, async all =>
 58          {
 59              previous = all.LastOrDefault(r => r.ReadingAt < reading.ReadingAt);
 60              EnsureFits(reading, previous, all);
 61              await Repository.AddAsync(reading, ct);
 62              all.Add(reading);
 63          }, ct);
 64
 65          var sinceLast = previous is null || reading.IsReplacement ? (decimal?)null : reading.ReadingKwh - previous.ReadingKwh;
 66          return new ReadingResult(reading.ToResponse(), sinceLast, monthToDate);
 67      }
 68
 69      public Task RemoveAsync(long userId, long meterId, long readingId, CancellationToken ct = default) =>
 70          ChangeReadingsAsync(userId, meterId, all =>
 71          {
 72              var i = all.FindIndex(r => r.ReadingId == readingId);
 73              if (i < 0)
 74                  throw new NotFoundException("The reading was not found.", ErrorCodes.ReadingNotFound);
 75
 76              // Without this reading, the next one would look like a decrease.
 77              if (i > 0 && i < all.Count - 1 && !all[i + 1].IsReplacement && all[i + 1].ReadingKwh < all[i - 1].ReadingKwh)
 78                  throw new BusinessRuleException(
 79                      "This reading marks a meter replacement. Delete the readings after it first.", ErrorCodes.ReadingMarksReplacement);
 80
 81              Repository.Remove(all[i]);
 82              all.RemoveAt(i);
 83              return Task.CompletedTask;
 84          }, ct);
 85
 86      /// <summary>
 87      /// Changes a meter's readings and updates its consumption in one transaction; returns the current month's total.
 88      /// The meter is locked first, so two changes at the same moment run one after the other.
 89      /// </summary>
 90      private async Task<decimal> ChangeReadingsAsync(long userId, long meterId, Func<List<Reading>, Task> change, CancellationToken ct)
 91      {
 92          var monthToDate = 0m;
 93          await UnitOfWork.ExecuteInTransactionAsync(async token =>
 94          {
 95              await meterRepository.LockAsync(meterId, token);
 96              await meters.GetOwnedAsync(userId, meterId, token);
 97
 98              var all = (await Repository.ListByMeterAsync(meterId, token)).ToList();
 99              await change(all);
100              await UnitOfWork.SaveChangesAsync(token);
101
102              monthToDate = await consumption.RebuildAsync(meterId, all.OrderBy(r => r.ReadingAt).ToList(), token);
103          }, ct);
104          return monthToDate;
105      }
106
107      private void EnsureAcceptableTime(DateTimeOffset at)
108      {
109          if (at > calendar.Now + ClockTolerance)
110              throw new BusinessRuleException("The reading time is in the future.", ErrorCodes.ReadingInFuture);
111          if (at < calendar.Now.AddYears(-MaxAgeYears))
112              throw new BusinessRuleException($"The reading is more than {MaxAgeYears} years old.", ErrorCodes.ReadingTooOld);
113      }
114
115      /// <summary>FR-10: the number may not go down, compared with the readings before and after it.</summary>
116      private static void EnsureFits(Reading reading, Reading? previous, List<Reading> all)
117      {
118          if (all.Any(r => r.ReadingAt == reading.ReadingAt))
119              throw new ConflictException("A reading already exists at this time.", ErrorCodes.ReadingDuplicateTime);
120
121          if (!reading.IsReplacement && previous is not null && reading.ReadingKwh < previous.ReadingKwh)
122              throw new BusinessRuleException(
123                  $"The reading is lower than the previous reading ({Format(previous.ReadingKwh)}). Was the meter replaced?",
124                  ErrorCodes.ReadingDecreased);
125
126          var next = all.FirstOrDefault(r => r.ReadingAt > reading.ReadingAt);
127          if (next is { IsReplacement: false } && reading.ReadingKwh > next.ReadingKwh)
128              throw new BusinessRuleException(
129                  $"The reading is higher than the next reading ({Format(next.ReadingKwh)}).", ErrorCodes.ReadingAboveNext);
130      }
131
132      private static DateTimeOffset ToWholeSecond(DateTimeOffset at) =>
133          DateTimeOffset.FromUnixTimeSeconds(at.ToUnixTimeSeconds());
134
135      private static string Format(decimal kwh) => kwh.ToString("0.000", CultureInfo.InvariantCulture);
136  }
```

| Line(s) | Explanation                                                                |
| ------- | -------------------------------------------------------------------------- |
| 1       | Gives access to the types in `System.Globalization`.                       |
| 2       | Gives access to the types in `VoltSight.Core.Constants`.                   |
| 3       | Gives access to the types in `VoltSight.Core.DTOs.Common`.                 |
| 4       | Gives access to the types in `VoltSight.Core.DTOs.Readings`.               |
| 5       | Gives access to the types in `VoltSight.Core.Entities`.                    |
| 6       | Gives access to the types in `VoltSight.Core.Exceptions`.                  |
| 7       | Gives access to the types in `VoltSight.Core.Repositories`.                |
| 8       | Gives access to the types in `VoltSight.Core.Repositories.Base`.           |
| 9       | Gives access to the types in `VoltSight.Core.Services`.                    |
| 10      | Gives access to the types in `VoltSight.Core.Validation`.                  |
| 11      | Gives access to the types in `VoltSight.Infrastructure.Mappings`.          |
| 12      | Gives access to the types in `VoltSight.Infrastructure.Services.Base`.     |
| 14      | The logical folder of this file: `VoltSight.Infrastructure.Services`.      |
| 16      | Documentation comment, shown in Visual Studio and in the API docs.         |
| 17      | `partial`: the class continues in `ReadingService.Simulation.cs`.          |
| 18      | Readings.                                                                  |
| 19      | For the lock.                                                              |
| 20      | For the ownership check.                                                   |
| 21      | To update the days.                                                        |
| 22      | Days and the current time.                                                 |
| 23      | Transactions.                                                              |
| 24      | Shared operations.                                                         |
| 26      | Documentation comment, shown in Visual Studio and in the API docs.         |
| 27      | 5 minutes.                                                                 |
| 28      | 5 years.                                                                   |
| 30      | Its own repository type.                                                   |
| 32      | **History.**                                                               |
| 34      | Ownership check.                                                           |
| 35      | 400 for a wrong period.                                                    |
| 37      | First day → its first moment in Jordan.                                    |
| 38      | Last day → the midnight after it, so the last day is included.             |
| 40      | The page and the total.                                                    |
| 41      | Convert and return.                                                        |
| 44      | **Add a reading.**                                                         |
| 46      | Build the entity:                                                          |
| 48      | the meter,                                                                 |
| 49      | rounded to 3 decimals like the column,                                     |
| 50      | without fractions of a second,                                             |
| 51      | entered by a person,                                                       |
| 52      | new meter or not.                                                          |
| 54      | Not in the future, not too old.                                            |
| 56      | Filled inside the transaction, needed after it.                            |
| 57      | Everything in the braces runs while the meter is locked.                   |
| 59      | The reading just before this one in time.                                  |
| 60      | FR-10.                                                                     |
| 61      | Mark as new.                                                               |
| 62      | Also add it to the list that the calculation uses.                         |
| 63      | The transaction ends here.                                                 |
| 65      | Null for a first reading or a replacement.                                 |
| 66      | The answer.                                                                |
| 69      | **Delete a reading.**                                                      |
| 70      | Same transaction and lock.                                                 |
| 72      | Find it in **this meter's** list. A reading of another meter is not found. |
| 73      | Not there:                                                                 |
| 74      | 404.                                                                       |
| 76      | Explains the check.                                                        |
| 77      | It has neighbours, and the next one is lower than the previous one:        |
| 78      | refuse,                                                                    |
| 79      | with an explanation.                                                       |
| 81      | Mark for deletion.                                                         |
| 82      | Remove it from the list too.                                               |
| 83      | This step has nothing to wait for.                                         |
| 84      | End of the transaction.                                                    |
| 86–89   | Documentation comment.                                                     |
| 90      | **Used by add, delete and simulate.**                                      |
| 92      | The result.                                                                |
| 93      | All or nothing: readings and days can never disagree.                      |
| 95      | 1. Wait for our turn.                                                      |
| 96      | 2. Ownership check.                                                        |
| 98      | 3. All readings, loaded **after** the lock, so they are up to date.        |
| 99      | 4. The actual change.                                                      |
| 100     | 5. Save it. The database triggers check the order once more.               |
| 102     | 6. Update the days.                                                        |
| 103     | 7. Commit.                                                                 |
| 104     | The current month's total.                                                 |
| 107     | **Check the time.**                                                        |
| 109     | More than 5 minutes ahead:                                                 |
| 110     | 400.                                                                       |
| 111     | More than 5 years ago:                                                     |
| 112     | 400.                                                                       |
| 115     | Documentation comment, shown in Visual Studio and in the API docs.         |
| 116     | **FR-10.**                                                                 |
| 118     | Same moment twice:                                                         |
| 119     | 409.                                                                       |
| 121     | Lower than the previous one and not a new meter:                           |
| 122     | 400,                                                                       |
| 123     | with the previous number in the message,                                   |
| 124     | and the code that opens the question in the app.                           |
| 126     | The reading just after this one, if any.                                   |
| 127     | The next one is on the same meter and lower:                               |
| 128     | 400,                                                                       |
| 129     | with its number.                                                           |
| 132     | Small helper.                                                              |
| 133     | Also converts to UTC.                                                      |
| 135     | Always a dot and 3 decimals, whatever the server's language.               |

### `voltsigtInfra/Services/ReadingService.Simulation.cs`

FR-11, in its own file to keep the main file short.

```csharp
 1  using VoltSight.Core.Constants;
 2  using VoltSight.Core.DTOs.Readings;
 3  using VoltSight.Core.Entities;
 4  using VoltSight.Core.Exceptions;
 5
 6  namespace VoltSight.Infrastructure.Services;
 7
 8  /// <summary>FR-11: readings for a demo meter.</summary>
 9  public partial class ReadingService
10  {
11      private static readonly TimeOnly SimulatedReadingTime = new(20, 0);
12
13      public async Task<SimulationResult> SimulateAsync(long userId, long meterId, SimulateReadingsRequest request, CancellationToken ct = default)
14      {
15          var meter = await meters.GetOwnedAsync(userId, meterId, ct);
16          if (!meter.IsSimulated)
17              throw new BusinessRuleException("Readings can only be simulated for a demo meter.", ErrorCodes.MeterNotSimulated);
18
19          var generated = new List<Reading>();
20          Reading? last = null;
21          await ChangeReadingsAsync(userId, meterId, async all =>
22          {
23              last = all.LastOrDefault();
24              generated = Generate(meterId, request, last);
25              await Repository.AddRangeAsync(generated, ct);
26              all.AddRange(generated);
27          }, ct);
28
29          var start = last ?? generated[0];
30          var end = generated[^1];
31          var days = (end.ReadingAt - start.ReadingAt).TotalDays;
32          return new SimulationResult(
33              generated.Count,
34              calendar.DayOf(generated[0].ReadingAt),
35              calendar.DayOf(end.ReadingAt),
36              days > 0 ? Math.Round((end.ReadingKwh - start.ReadingKwh) / (decimal)days, 3) : 0);
37      }
38
39      /// <summary>One reading per day until today. Continues after the last reading; nothing is overwritten.</summary>
40      private List<Reading> Generate(long meterId, SimulateReadingsRequest request, Reading? last)
41      {
42          var today = calendar.Today;
43          var day = today.AddDays(1 - request.Days);
44          if (last is not null && calendar.DayOf(last.ReadingAt) >= day)
45              day = calendar.DayOf(last.ReadingAt).AddDays(1);
46          if (day > today)
47              throw new ConflictException("The meter already has a reading for today.", ErrorCodes.ReadingsUpToDate);
48
49          var now = ToWholeSecond(calendar.Now);
50          var result = new List<Reading>();
51          for (var previous = last; day <= today; day = day.AddDays(1))
52          {
53              var at = calendar.At(day, SimulatedReadingTime);
54              if (at > now)
55                  at = now;   // today, before 20:00
56
57              var kwh = previous is null
58                  ? Random.Shared.Next(1_000, 20_000)
59                  : previous.ReadingKwh + Math.Round((decimal)(DailyKwh(request.Profile, day) * (at - previous.ReadingAt).TotalDays), 3);
60
61              previous = new Reading { MeterId = meterId, ReadingKwh = kwh, ReadingAt = at, Source = ReadingSources.Simulated };
62              result.Add(previous);
63          }
64          return result;
65      }
66
67      /// <summary>A believable day: more in summer and winter, more at the weekend, and some chance.</summary>
68      private static double DailyKwh(string profile, DateOnly day)
69      {
70          var average = profile switch
71          {
72              SimulationProfiles.Low => 5.0,      // about 150 kWh a month: tier 1
73              SimulationProfiles.High => 23.0,    // about 700 kWh a month: tier 3
74              _ => 12.0,                          // about 370 kWh a month: tier 2
75          };
76          var season = day.Month is 12 or 1 or 2 or 7 or 8 ? 1.15 : 0.95;
77          var weekend = day.DayOfWeek is DayOfWeek.Friday or DayOfWeek.Saturday ? 1.1 : 1.0;
78          var chance = 0.85 + Random.Shared.NextDouble() * 0.3;
79          return average * season * weekend * chance;
80      }
81  }
```

| Line(s) | Explanation                                                              |
| ------- | ------------------------------------------------------------------------ |
| 1       | Gives access to the types in `VoltSight.Core.Constants`.                 |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Readings`.             |
| 3       | Gives access to the types in `VoltSight.Core.Entities`.                  |
| 4       | Gives access to the types in `VoltSight.Core.Exceptions`.                |
| 6       | The logical folder of this file: `VoltSight.Infrastructure.Services`.    |
| 8       | Documentation comment, shown in Visual Studio and in the API docs.       |
| 9       | The second part of `ReadingService`.                                     |
| 11      | Every simulated reading is at 20:00.                                     |
| 13      | **The public method.**                                                   |
| 15      | Ownership check.                                                         |
| 16      | A real meter:                                                            |
| 17      | 400, so real data is never mixed with generated data.                    |
| 19      | The new readings.                                                        |
| 20      | The last reading before them.                                            |
| 21      | Same transaction and lock as a normal reading.                           |
| 23      | The newest existing reading, or null.                                    |
| 24      | Create them.                                                             |
| 25      | Mark all as new.                                                         |
| 26      | Add them to the calculation's list.                                      |
| 27      | The days are updated and everything is committed.                        |
| 29      | For the average: start at the existing reading, or at the first new one. |
| 30      | The newest.                                                              |
| 31      | Time between them.                                                       |
| 32      | The answer:                                                              |
| 33      | how many,                                                                |
| 34      | first day,                                                               |
| 35      | last day,                                                                |
| 36      | average per day; 0 if there is only one reading.                         |
| 39      | Documentation comment, shown in Visual Studio and in the API docs.       |
| 40      | **Create the readings.**                                                 |
| 42      | In Jordan.                                                               |
| 43      | The first day: 30 days ending today start 29 days ago.                   |
| 44      | Existing readings reach into this period?                                |
| 45      | Then continue on the day after.                                          |
| 46      | Nothing left to do:                                                      |
| 47      | 409.                                                                     |
| 49      | The current time.                                                        |
| 50      | The list.                                                                |
| 51      | One round per day.                                                       |
| 53      | 20:00 on that day.                                                       |
| 54      | Not 20:00 yet today?                                                     |
| 55      | Then use the current time; a reading cannot be in the future.            |
| 57      | The number on the meter:                                                 |
| 58      | a random start for a new meter,                                          |
| 59      | or the previous number plus the use since then.                          |
| 61      | The reading, marked `SIMULATED`.                                         |
| 62      | Add it.                                                                  |
| 64      | Done.                                                                    |
| 67      | Documentation comment, shown in Visual Studio and in the API docs.       |
| 68      | **How much is used on a day.**                                           |
| 70      | Depends on the level:                                                    |
| 72      | stays in the cheapest tier,                                              |
| 73      | reaches the most expensive tier,                                         |
| 74      | typical: reaches the second tier.                                        |
| 76      | 15 % more in winter and summer, 5 % less in between.                     |
| 77      | 10 % more on Friday and Saturday.                                        |
| 78      | Between −15 % and +15 %.                                                 |
| 79      | All multiplied.                                                          |

### `voltsigtInfra/DependencyInjection.cs`

One group is added: `AddConsumptionServices`. The rest is explained in Steps 0 and 1.

```csharp
 88      /// <summary>Step 3: stateless helpers that turn readings into consumption.</summary>
 89      private static void AddConsumptionServices(this IServiceCollection services)
 90      {
 91          services.AddSingleton<IJordanCalendar, JordanCalendar>();
 92          services.AddSingleton<IConsumptionCalculator, ConsumptionCalculator>();
 93      }
```

| Line(s) | Explanation                                                                  |
| ------- | ---------------------------------------------------------------------------- |
| 88      | Documentation comment, shown in Visual Studio and in the API docs.           |
| 89      | Called from `AddInfrastructure`.                                             |
| 91      | `Singleton`: one object for the whole application, because it keeps no data. |
| 92      | Same.                                                                        |

### `voltsight/Controllers/ReadingsController.cs`

The 4 reading endpoints.

```csharp
 1  using Microsoft.AspNetCore.Mvc;
 2  using VoltSight.Core.DTOs.Common;
 3  using VoltSight.Core.DTOs.Readings;
 4  using VoltSight.Core.Services;
 5
 6  namespace VoltSight.Api.Controllers;
 7
 8  /// <summary>FR-09, FR-10, FR-11: the readings of one of my meters.</summary>
 9  [ApiController]
10  [Route("api/meters/{meterId:long}/readings")]
11  public class ReadingsController(IReadingService readings, ICurrentUserService currentUser) : ControllerBase
12  {
13      /// <summary>FR-09: the reading history, newest first.</summary>
14      [HttpGet]
15      [ProducesResponseType<PagedResponse<ReadingResponse>>(StatusCodes.Status200OK)]
16      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
17      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
18      public async Task<ActionResult<PagedResponse<ReadingResponse>>> List(long meterId, [FromQuery] ReadingListQuery query, CancellationToken ct) =>
19          Ok(await readings.ListAsync(currentUser.UserId, meterId, query, ct));
20
21      /// <summary>FR-09 / FR-10: add a reading. A lower number is refused unless isReplacement is true.</summary>
22      [HttpPost]
23      [ProducesResponseType<ReadingResult>(StatusCodes.Status201Created)]
24      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
25      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
26      [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
27      public async Task<ActionResult<ReadingResult>> Add(long meterId, AddReadingRequest request, CancellationToken ct) =>
28          StatusCode(StatusCodes.Status201Created, await readings.AddAsync(currentUser.UserId, meterId, request, ct));
29
30      /// <summary>Delete a reading entered by mistake.</summary>
31      [HttpDelete("{readingId:long}")]
32      [ProducesResponseType(StatusCodes.Status204NoContent)]
33      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
34      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
35      public async Task<IActionResult> Delete(long meterId, long readingId, CancellationToken ct)
36      {
37          await readings.RemoveAsync(currentUser.UserId, meterId, readingId, ct);
38          return NoContent();
39      }
40
41      /// <summary>FR-11: generate daily readings for a demo meter.</summary>
42      [HttpPost("simulate")]
43      [ProducesResponseType<SimulationResult>(StatusCodes.Status201Created)]
44      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
45      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
46      [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
47      public async Task<ActionResult<SimulationResult>> Simulate(long meterId, SimulateReadingsRequest request, CancellationToken ct) =>
48          StatusCode(StatusCodes.Status201Created, await readings.SimulateAsync(currentUser.UserId, meterId, request, ct));
49  }
```

| Line(s) | Explanation                                                        |
| ------- | ------------------------------------------------------------------ |
| 1       | Gives access to the types in `Microsoft.AspNetCore.Mvc`.           |
| 2       | Gives access to the types in `VoltSight.Core.DTOs.Common`.         |
| 3       | Gives access to the types in `VoltSight.Core.DTOs.Readings`.       |
| 4       | Gives access to the types in `VoltSight.Core.Services`.            |
| 6       | The logical folder of this file: `VoltSight.Api.Controllers`.      |
| 8       | Documentation comment, shown in Visual Studio and in the API docs. |
| 9       | Automatic 400 for invalid input.                                   |
| 10      | Readings live under their meter.                                   |
| 11      | Same pattern as the other controllers.                             |
| 13      | Documentation comment, shown in Visual Studio and in the API docs. |
| 14      | Answers `GET` on the base address.                                 |
| 15      | API docs: can return 200 with `PagedResponse<ReadingResponse>`.    |
| 16      | API docs: can return 400 with `ProblemDetails`.                    |
| 17      | API docs: can return 404 with `ProblemDetails`.                    |
| 18      | `[FromQuery]` fills the object from `?from=…&page=…`.              |
| 19      | 200 with a page.                                                   |
| 21      | Documentation comment, shown in Visual Studio and in the API docs. |
| 22      | Answers `POST` on the base address.                                |
| 23      | API docs: can return 201 with `ReadingResult`.                     |
| 24      | API docs: can return 400 with `ProblemDetails`.                    |
| 25      | API docs: can return 404 with `ProblemDetails`.                    |
| 26      | API docs: can return 409 with `ProblemDetails`.                    |
| 27      | The body is already validated.                                     |
| 28      | 201 with the result.                                               |
| 30      | Documentation comment, shown in Visual Studio and in the API docs. |
| 31      | Answers `DELETE` on `…/{readingId:long}`.                          |
| 32      | API docs: can return 204 without a body.                           |
| 33      | API docs: can return 400 with `ProblemDetails`.                    |
| 34      | API docs: can return 404 with `ProblemDetails`.                    |
| 35      | Both ids from the address.                                         |
| 37      | 404 or 400 if it cannot be deleted.                                |
| 38      | 204.                                                               |
| 41      | Documentation comment, shown in Visual Studio and in the API docs. |
| 42      | Answers `POST` on `…/simulate`.                                    |
| 43      | API docs: can return 201 with `SimulationResult`.                  |
| 44      | API docs: can return 400 with `ProblemDetails`.                    |
| 45      | API docs: can return 404 with `ProblemDetails`.                    |
| 46      | API docs: can return 409 with `ProblemDetails`.                    |
| 47      | The action method.                                                 |
| 48      | 201 with a summary.                                                |

### `voltsight/Controllers/ConsumptionController.cs`

The 2 consumption endpoints.

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  using Microsoft.AspNetCore.Mvc;
 3  using VoltSight.Core.DTOs.Common;
 4  using VoltSight.Core.DTOs.Consumption;
 5  using VoltSight.Core.Services;
 6  using VoltSight.Core.Validation;
 7
 8  namespace VoltSight.Api.Controllers;
 9
10  /// <summary>FR-12: the consumption of one of my meters.</summary>
11  [ApiController]
12  [Route("api/meters/{meterId:long}/consumption")]
13  public class ConsumptionController(IDailyConsumptionService consumption, ICurrentUserService currentUser) : ControllerBase
14  {
15      /// <summary>FR-12: kWh per day. Without dates: the current month.</summary>
16      [HttpGet("daily")]
17      [ProducesResponseType<IReadOnlyList<DailyConsumptionResponse>>(StatusCodes.Status200OK)]
18      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
19      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
20      public async Task<ActionResult<IReadOnlyList<DailyConsumptionResponse>>> Daily(long meterId, [FromQuery] DateRangeQuery period, CancellationToken ct) =>
21          Ok(await consumption.GetDailyAsync(currentUser.UserId, meterId, period, ct));
22
23      /// <summary>FR-12: kWh per month. Without a year: the current year.</summary>
24      [HttpGet("monthly")]
25      [ProducesResponseType<IReadOnlyList<MonthlyConsumptionResponse>>(StatusCodes.Status200OK)]
26      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
27      [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
28      public async Task<ActionResult<IReadOnlyList<MonthlyConsumptionResponse>>> Monthly(
29          long meterId, [FromQuery, Range(DateRangeRules.MinYear, DateRangeRules.MaxYear)] int? year, CancellationToken ct) =>
30          Ok(await consumption.GetMonthlyAsync(currentUser.UserId, meterId, year, ct));
31  }
```

| Line(s) | Explanation                                                                |
| ------- | -------------------------------------------------------------------------- |
| 1       | The validation attributes.                                                 |
| 2       | Gives access to the types in `Microsoft.AspNetCore.Mvc`.                   |
| 3       | Gives access to the types in `VoltSight.Core.DTOs.Common`.                 |
| 4       | Gives access to the types in `VoltSight.Core.DTOs.Consumption`.            |
| 5       | Gives access to the types in `VoltSight.Core.Services`.                    |
| 6       | Gives access to the types in `VoltSight.Core.Validation`.                  |
| 8       | The logical folder of this file: `VoltSight.Api.Controllers`.              |
| 10      | Documentation comment, shown in Visual Studio and in the API docs.         |
| 11      | Automatic 400 for invalid input.                                           |
| 12      | Under the meter's address.                                                 |
| 13      | Same pattern.                                                              |
| 15      | Documentation comment, shown in Visual Studio and in the API docs.         |
| 16      | Answers `GET` on `…/daily`.                                                |
| 17      | API docs: can return 200 with `IReadOnlyList<DailyConsumptionResponse>`.   |
| 18      | API docs: can return 400 with `ProblemDetails`.                            |
| 19      | API docs: can return 404 with `ProblemDetails`.                            |
| 20      | Period from the address.                                                   |
| 21      | 200 with the days.                                                         |
| 23      | Documentation comment, shown in Visual Studio and in the API docs.         |
| 24      | Answers `GET` on `…/monthly`.                                              |
| 25      | API docs: can return 200 with `IReadOnlyList<MonthlyConsumptionResponse>`. |
| 26      | API docs: can return 400 with `ProblemDetails`.                            |
| 27      | API docs: can return 404 with `ProblemDetails`.                            |
| 28      | The action method.                                                         |
| 29      | The year is optional and checked automatically.                            |
| 30      | 200 with the months.                                                       |

---

## 14. Next step

**Step 4: Tariffs and the bill (FR-13 to FR-16, FR-24).** Calculate the monthly bill from the official tariff: tiers, fixed deduction, ceiling, and the kWh left before the next tier. The results must match the test table in Section 2.5 of the report exactly. An administrator can add a new tariff version with a start date (FR-24).
