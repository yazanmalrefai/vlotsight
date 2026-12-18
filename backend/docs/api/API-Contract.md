# VoltSight API Contract (for the Flutter app)

| Item                               | Value                                                                                                 |
| ---------------------------------- | ----------------------------------------------------------------------------------------------------- |
| **Version**                        | 3.2.1: full project (FR-01 to FR-26); all 68 endpoints LIVE, including the meter simulator (7.8, 13A) |
| **Date**                           | 19 December 2026                                                                                      |
| **Machine-readable spec**          | [`openapi.json`](openapi.json): **LIVE endpoints only** (generated from the running API)              |
| **Live docs (while the API runs)** | `http://localhost:5254/scalar`                                                                        |

### Status labels

| Label        | Meaning                                                                                                                                                                                                      |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 🟢 **LIVE**  | Built, tested, callable now. Will not change without a new contract version.                                                                                                                                 |
| 🟡 **DRAFT** | Designed from the report and the database schema; **not built yet**. Build screens against it (with fake data); small changes may happen when the backend step is built and will be listed in the changelog. |
| 🔒 **ADMIN** | Only for administrators (role `ADMIN`); the app for normal users does not call it.                                                                                                                           |

### Where the readings come from (since 3.0.0)

The user **does not type readings**. A separate program, the **meter simulator**, acts like a smart meter: it sends the meter's number (cumulative kWh) to the server every hour (Section 13A). The server then does what it did before: it calculates the consumption and the bill, checks the alert rules and sends push notifications.

| Who                  | Does what with readings                                                                                     |
| -------------------- | ----------------------------------------------------------------------------------------------------------- |
| Meter simulator      | Sends new readings with `POST /api/device/readings` (Section 13A)                                           |
| App: connect a meter | Creates the meter's device key, shows it once, and shows if the meter is sending (Section 7.8)              |
| App: show the data   | Reading history, consumption, charts, bill, forecast and alerts, as before                                  |
| App: demo history    | Fills up to a year of past readings for a demo meter at once (Section 8.4), so charts and forecast work now |

Removed from the app: the add-reading screen, the "Was the meter replaced?" dialog and deleting a reading.

---

## Contents

1. Connection and conventions
2. Authentication
3. Requirements → endpoints map
4. All endpoints (summary)
5. Accounts and profile: FR-01 to FR-05 🟢
6. Lookups (dropdown data) 🟢
7. Meters and household profile: FR-06 to FR-08 🟢
8. Readings and consumption: FR-09 to FR-12 🟢
9. Bill estimate: FR-13 to FR-16 🟢
10. Charts and comparison: FR-17, FR-18 🟢
11. Forecast: FR-19 🟢
12. Home dashboard 🟢
13. Alerts and notifications: FR-20 to FR-22 🟢
13A. Device API (for the meter simulator): FR-09, FR-10 🟢
14. Appliances: FR-23 🟢
15. Administration: FR-24 🟢, FR-25 🟢, FR-26 🟢
16. Errors
17. Dart models
18. Example client (Dio)
19. Client-side validation
20. Changelog

---

## 1. Connection and conventions

| Where the app runs                  | Base URL                        |
| ----------------------------------- | ------------------------------- |
| Android emulator                    | `http://10.0.2.2:5254`          |
| iOS simulator, Flutter web, desktop | `http://localhost:5254`         |
| Real phone on the same Wi-Fi        | `http://<PC's IP address>:5254` |

| Topic           | Rule                                                                      |
| --------------- | ------------------------------------------------------------------------- |
| Body format     | JSON, `Content-Type: application/json`                                    |
| Field names     | camelCase (`meterId`, `totalJd`)                                          |
| IDs             | JSON numbers (64-bit) → Dart `int`                                        |
| Timestamps      | ISO 8601 with offset: `"2026-12-14T10:00:00+00:00"` → `DateTime.parse`    |
| Dates (no time) | `"2026-12-14"` (`YYYY-MM-DD`)                                             |
| Months          | `"2026-12"` (`YYYY-MM`)                                                   |
| Energy          | kWh, number with up to 3 decimals: `412.375`                              |
| Money           | Jordanian Dinar (JD), number with 3 decimals (1 JD = 1000 fils): `27.480` |
| Tariff rates    | fils per kWh: `50`, `100`, `200`                                          |
| Codes           | UPPER_SNAKE strings: `"SUBSIDIZED"`, `"BUDGET_JD"`                        |
| Time zone       | Days and months are calculated in Jordan time (`Asia/Amman`)              |
| Empty results   | Lists return `[]`, never `null`                                           |
| Android dev     | `android:usesCleartextTraffic="true"` (debug only) for `http://`          |

### Paged lists

Endpoints marked *paged* accept `?page=1&pageSize=50` (max 200) and return:

```json
{ "items": [ ... ], "page": 1, "pageSize": 50, "totalCount": 134 }
```

### Bill disclaimer (NFR-06)

Every bill and forecast response contains:

```json
"disclaimer": "Estimate – not an official bill"
```

Show it on every bill screen. Arabic text for the app: **"تقدير – ليست فاتورة رسمية"**.

---

## 2. Authentication

1. **Register** or **login** → `accessToken` + `expiresAt`.
2. Store the token securely (`flutter_secure_storage`).
3. Send on every request except public ones: `Authorization: Bearer <accessToken>`
4. Token lifetime: **60 minutes**. On expiry or **401**, go to the login screen.
5. **Logout:** `POST /api/auth/logout`, then delete the token.

**Public endpoints:** register, login, forgot-password, reset-password, health.
**Admin endpoints** (`/api/admin/...`) need a token whose user has `role = "ADMIN"`, otherwise **403**.
**Device endpoints** (`/api/device/...`) are only for the meter simulator. They use the header `X-Device-Key: <deviceKey>` instead of a token (Section 13A). The app never calls them.

### Ownership rule

A user can only see and change **their own** meters and everything under them (readings, bills, alerts, appliances). Another user's id → **404** (the API does not reveal that it exists).

---

## 3. Requirements → endpoints map

| FR     | Requirement (report)                                      | Priority | Endpoint(s)                                                              | Status |
| ------ | --------------------------------------------------------- | -------- | ------------------------------------------------------------------------ | ------ |
| FR-01  | Register with name, email, mobile, password               | M        | `POST /api/auth/register`                                                | 🟢     |
| FR-02  | Accept privacy notice before account creation             | M        | `POST /api/auth/register` (`acceptPrivacyNotice`)                        | 🟢     |
| FR-03  | Log in, log out, reset password                           | M        | `POST /api/auth/login`, `/logout`, `/forgot-password`, `/reset-password` | 🟢     |
| FR-04  | Edit profile and language                                 | S        | `GET`/`PUT /api/users/me`                                                | 🟢     |
| FR-05  | Delete account and all data                               | M        | `DELETE /api/users/me`                                                   | 🟢     |
| FR-06  | Add, edit, delete meters                                  | M        | `/api/meters` (GET, POST, PUT, DELETE) + `/api/lookups/*`                | 🟢     |
| FR-07  | Only one subsidized meter per user                        | M        | `POST`/`PUT /api/meters` (rule)                                          | 🟢     |
| FR-08  | Household profile per meter                               | S        | `GET`/`PUT /api/meters/{id}/household-profile`                           | 🟢     |
| FR-09  | Readings with date and time (sent by the meter simulator) | M        | `POST /api/device/readings`, pairing: `/api/meters/{id}/device`          | 🟢     |
| FR-10  | Reject lower reading unless meter replaced                | M        | `POST /api/device/readings` (`isReplacement`)                            | 🟢     |
| FR-11  | Simulated readings for a demo meter                       | M        | `POST /api/meters/{id}/readings/simulate`                                | 🟢     |
| FR-12  | Daily and monthly consumption                             | M        | `GET .../consumption/daily`, `.../consumption/monthly`                   | 🟢     |
| FR-13  | Monthly bill with EMRC tariff                             | M        | `GET /api/meters/{id}/bill/current`, `POST /api/bills/calculate`         | 🟢     |
| FR-14  | Fixed deduction and ceiling (subsidized)                  | M        | in every bill response                                                   | 🟢     |
| FR-15  | Bill breakdown per tier                                   | M        | `lines` in every bill response                                           | 🟢     |
| FR-16  | kWh left before the next tier                             | S        | `nextTier` in the bill response                                          | 🟢     |
| FR-17  | Daily, monthly, yearly charts                             | M        | `GET /api/meters/{id}/analytics/chart`                                   | 🟢     |
| FR-18  | Compare two periods                                       | M        | `GET /api/meters/{id}/analytics/compare`                                 | 🟢     |
| FR-19  | Month-end forecast with range                             | M        | `GET /api/meters/{id}/forecast`                                          | 🟢     |
| FR-20  | User alert rules: kWh, JD budget, tier warning            | M        | `/api/meters/{id}/alert-rules`, `/api/alert-rules/{id}`                  | 🟢     |
| FR-21  | Alert when use is above the forecast's high               | M        | rule type `ABOVE_FORECAST`                                               | 🟢     |
| FR-22  | Push notifications, kept in the app                       | M        | `/api/notifications`, `/api/devices`                                     | 🟢     |
| FR-23  | (Optional) appliances vs reference values                 | C        | `/api/meters/{id}/appliances`, `/api/lookups/appliance-references`       | 🟢     |
| FR-24  | New tariff version with effective date                    | M        | `/api/admin/tariffs` (+ `/test`, `/activate`)                            | 🟢     |
| FR-25  | Manage reference appliances, other charges                | S        | `/api/admin/appliance-references`, tariff `otherCharges`                 | 🟢     |
| FR-26  | Register model version, set active                        | S        | `/api/admin/models` (+ `/activate`)                                      | 🟢     |
| NFR-06 | “Estimate – not an official bill”                         | —        | `disclaimer` field                                                       | 🟢     |

---

## 4. All endpoints (summary)

#### Accounts

| #   | Method | Path                            | Token | FR     | Status |
| --- | ------ | ------------------------------- | ----- | ------ | ------ |
| 1   | POST   | `/api/auth/register`            | —     | 01, 02 | 🟢     |
| 2   | POST   | `/api/auth/login`               | —     | 03     | 🟢     |
| 3   | POST   | `/api/auth/logout`              | User  | 03     | 🟢     |
| 4   | POST   | `/api/auth/forgot-password`     | —     | 03     | 🟢     |
| 5   | POST   | `/api/auth/reset-password`      | —     | 03     | 🟢     |
| 6   | GET    | `/api/users/me`                 | User  | 04     | 🟢     |
| 7   | PUT    | `/api/users/me`                 | User  | 04     | 🟢     |
| 8   | POST   | `/api/users/me/change-password` | User  | —      | 🟢     |
| 9   | DELETE | `/api/users/me`                 | User  | 05     | 🟢     |
| 10  | GET    | `/api/health/db`                | —     | —      | 🟢     |

#### Lookups

| #   | Method | Path                                | Token | FR  | Status |
| --- | ------ | ----------------------------------- | ----- | --- | ------ |
| 11  | GET    | `/api/lookups/governorates`         | User  | 06  | 🟢     |
| 12  | GET    | `/api/lookups/companies`            | User  | 06  | 🟢     |
| 13  | GET    | `/api/lookups/categories`           | User  | 06  | 🟢     |
| 14  | GET    | `/api/lookups/appliance-references` | User  | 23  | 🟢     |

#### Meters

| #   | Method | Path                                      | Token | FR     | Status |
| --- | ------ | ----------------------------------------- | ----- | ------ | ------ |
| 15  | GET    | `/api/meters`                             | User  | 06     | 🟢     |
| 16  | GET    | `/api/meters/{meterId}`                   | User  | 06     | 🟢     |
| 17  | POST   | `/api/meters`                             | User  | 06, 07 | 🟢     |
| 18  | PUT    | `/api/meters/{meterId}`                   | User  | 06, 07 | 🟢     |
| 19  | DELETE | `/api/meters/{meterId}`                   | User  | 06     | 🟢     |
| 20  | GET    | `/api/meters/{meterId}/household-profile` | User  | 08     | 🟢     |
| 21  | PUT    | `/api/meters/{meterId}/household-profile` | User  | 08     | 🟢     |
| 65  | GET    | `/api/meters/{meterId}/device`            | User  | 09     | 🟢     |
| 66  | POST   | `/api/meters/{meterId}/device/key`        | User  | 09     | 🟢     |
| 67  | DELETE | `/api/meters/{meterId}/device`            | User  | 09     | 🟢     |

#### Readings & consumption

| #   | Method | Path                                        | Token | FR  | Status |
| --- | ------ | ------------------------------------------- | ----- | --- | ------ |
| 23  | GET    | `/api/meters/{meterId}/readings` *(paged)*  | User  | 09  | 🟢     |
| 25  | POST   | `/api/meters/{meterId}/readings/simulate`   | User  | 11  | 🟢     |
| 26  | GET    | `/api/meters/{meterId}/consumption/daily`   | User  | 12  | 🟢     |
| 27  | GET    | `/api/meters/{meterId}/consumption/monthly` | User  | 12  | 🟢     |

#### Bills

| #   | Method | Path                                 | Token | FR     | Status |
| --- | ------ | ------------------------------------ | ----- | ------ | ------ |
| 28  | GET    | `/api/meters/{meterId}/bill/current` | User  | 13–16  | 🟢     |
| 29  | GET    | `/api/meters/{meterId}/bills`        | User  | 13     | 🟢     |
| 30  | GET    | `/api/bills/{billId}`                | User  | 13, 15 | 🟢     |
| 31  | POST   | `/api/bills/calculate`               | User  | 13–16  | 🟢     |

#### Analytics & forecast

| #   | Method | Path                                      | Token | FR             | Status |
| --- | ------ | ----------------------------------------- | ----- | -------------- | ------ |
| 32  | GET    | `/api/meters/{meterId}/analytics/chart`   | User  | 17             | 🟢     |
| 33  | GET    | `/api/meters/{meterId}/analytics/compare` | User  | 18             | 🟢     |
| 34  | GET    | `/api/meters/{meterId}/forecast`          | User  | 19             | 🟢     |
| 35  | GET    | `/api/meters/{meterId}/dashboard`         | User  | 13, 16, 19, 22 | 🟢     |

#### Alerts & notifications

| #   | Method | Path                                       | Token | FR     | Status |
| --- | ------ | ------------------------------------------ | ----- | ------ | ------ |
| 36  | GET    | `/api/meters/{meterId}/alert-rules`        | User  | 20     | 🟢     |
| 37  | POST   | `/api/meters/{meterId}/alert-rules`        | User  | 20, 21 | 🟢     |
| 38  | PUT    | `/api/alert-rules/{ruleId}`                | User  | 20     | 🟢     |
| 39  | DELETE | `/api/alert-rules/{ruleId}`                | User  | 20     | 🟢     |
| 40  | GET    | `/api/alerts` *(paged)*                    | User  | 21     | 🟢     |
| 41  | GET    | `/api/notifications` *(paged)*             | User  | 22     | 🟢     |
| 42  | GET    | `/api/notifications/unread-count`          | User  | 22     | 🟢     |
| 43  | POST   | `/api/notifications/{notificationId}/read` | User  | 22     | 🟢     |
| 44  | POST   | `/api/notifications/read-all`              | User  | 22     | 🟢     |
| 45  | PUT    | `/api/devices`                             | User  | 22     | 🟢     |
| 46  | DELETE | `/api/devices/{fcmToken}`                  | User  | 22     | 🟢     |

#### Device API (meter simulator only, not the app)

| #   | Method | Path                   | Token                 | FR     | Status |
| --- | ------ | ---------------------- | --------------------- | ------ | ------ |
| 68  | POST   | `/api/device/readings` | `X-Device-Key` header | 09, 10 | 🟢     |

#### Appliances

| #   | Method | Path                               | Token | FR  | Status |
| --- | ------ | ---------------------------------- | ----- | --- | ------ |
| 47  | GET    | `/api/meters/{meterId}/appliances` | User  | 23  | 🟢     |
| 48  | POST   | `/api/meters/{meterId}/appliances` | User  | 23  | 🟢     |
| 49  | PUT    | `/api/appliances/{applianceId}`    | User  | 23  | 🟢     |
| 50  | DELETE | `/api/appliances/{applianceId}`    | User  | 23  | 🟢     |

#### Administration

| #   | Method | Path                                               | Token | FR     | Status |
| --- | ------ | -------------------------------------------------- | ----- | ------ | ------ |
| 51  | GET    | `/api/admin/tariffs`                               | Admin | 24     | 🟢     |
| 52  | GET    | `/api/admin/tariffs/{versionId}`                   | Admin | 24     | 🟢     |
| 53  | POST   | `/api/admin/tariffs`                               | Admin | 24, 25 | 🟢     |
| 54  | PUT    | `/api/admin/tariffs/{versionId}`                   | Admin | 24, 25 | 🟢     |
| 55  | DELETE | `/api/admin/tariffs/{versionId}`                   | Admin | 24     | 🟢     |
| 56  | POST   | `/api/admin/tariffs/{versionId}/test`              | Admin | 24     | 🟢     |
| 57  | POST   | `/api/admin/tariffs/{versionId}/activate`          | Admin | 24     | 🟢     |
| 58  | GET    | `/api/admin/appliance-references`                  | Admin | 25     | 🟢     |
| 59  | POST   | `/api/admin/appliance-references`                  | Admin | 25     | 🟢     |
| 60  | PUT    | `/api/admin/appliance-references/{refId}`          | Admin | 25     | 🟢     |
| 61  | DELETE | `/api/admin/appliance-references/{refId}`          | Admin | 25     | 🟢     |
| 62  | GET    | `/api/admin/models`                                | Admin | 26     | 🟢     |
| 63  | POST   | `/api/admin/models`                                | Admin | 26     | 🟢     |
| 64  | POST   | `/api/admin/models/{modelId}/activate`             | Admin | 26     | 🟢     |
| 22  | POST   | `/api/admin/meters/{meterId}/readings`             | Admin | 09, 10 | 🟢     |
| 24  | DELETE | `/api/admin/meters/{meterId}/readings/{readingId}` | Admin | 09     | 🟢     |

---

## 5. Accounts and profile: FR-01 to FR-05 🟢 LIVE

### 5.1 Register: `POST /api/auth/register`

```json
{
  "fullName": "Yamen Albashaireh",
  "email": "yamen@example.com",
  "mobile": "0791234567",
  "password": "secret123",
  "language": "ar",
  "acceptPrivacyNotice": true
}
```

| Field                 | Type   | Required | Rules                                         |
| --------------------- | ------ | -------- | --------------------------------------------- |
| `fullName`            | string | yes      | 2–150 characters                              |
| `email`               | string | yes      | valid email, max 255; case-insensitive        |
| `mobile`              | string | yes      | `07[789]XXXXXXX` or `+9627[789]XXXXXXX`       |
| `password`            | string | yes      | 8–64 chars, at least one letter and one digit |
| `language`            | string | no       | `"ar"` (default) or `"en"`                    |
| `acceptPrivacyNotice` | bool   | yes      | must be `true`                                |

**201 → `AuthResponse`**

```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresAt": "2026-12-14T11:00:00+00:00",
  "user": {
    "userId": 1, "fullName": "Yamen Albashaireh", "email": "yamen@example.com",
    "mobile": "0791234567", "language": "ar", "role": "USER",
    "consentAt": "2026-12-14T10:00:00+00:00"
  }
}
```

Errors: **400** field `errors` · **400** "You must accept the privacy notice to create an account." · **409** "An account with this email already exists." · **429**.

### 5.2 Login: `POST /api/auth/login`

```json
{ "email": "yamen@example.com", "password": "secret123" }
```

**200 → `AuthResponse`**. Errors: **401** "Invalid email or password." · **401** "This account is disabled." · **429**.

### 5.3 Logout: `POST /api/auth/logout`

Token, no body → **204**. The token is rejected afterwards.

### 5.4 Forgot password: `POST /api/auth/forgot-password`

```json
{ "email": "yamen@example.com" }
```

**202 always** (even for unknown emails). Show: "If this email is registered, a reset code has been sent."

> Development: emails are printed in the API console (`EMAIL to …`), not sent.

### 5.5 Reset password: `POST /api/auth/reset-password`

```json
{ "token": "<code from the email>", "newPassword": "newpass123" }
```

**204**. **400** "The reset code is invalid or has expired." (30 minutes, single use).

### 5.6 My profile: `GET /api/users/me` → **200 `UserProfile`**

```json
{
  "userId": 1, "fullName": "Yamen Albashaireh", "email": "yamen@example.com",
  "mobile": "0791234567", "language": "ar", "role": "USER",
  "consentAt": "2026-12-14T10:00:00+00:00"
}
```

### 5.7 Update profile: `PUT /api/users/me`

All three fields required; email cannot be changed.

```json
{ "fullName": "Yamen B.", "mobile": "+962781234567", "language": "en" }
```

**200 → `UserProfile`**.

### 5.8 Change password: `POST /api/users/me/change-password`

```json
{ "currentPassword": "secret123", "newPassword": "newpass123" }
```

**204**. **400** "The current password is incorrect."

### 5.9 Delete account: `DELETE /api/users/me` (**has a body**)

```json
{ "password": "secret123" }
```

**204**: account and all data deleted; token revoked. **400** "The password is incorrect."

### 5.10 Health: `GET /api/health/db`

```json
{ "status": "connected", "categories": ["NON_SUBSIDIZED","SERVICE_METER","SUBSIDIZED"], "hasSubsidized": true }
```

---

## 6. Lookups (dropdown data) 🟢 LIVE

Small lists for the app's pickers. Cache them for the session.

### 6.1 `GET /api/lookups/governorates` → 200

```json
[
  { "govCode": "AM", "nameEn": "Amman", "nameAr": "عمّان" },
  { "govCode": "IR", "nameEn": "Irbid", "nameAr": "إربد" }
]
```

### 6.2 `GET /api/lookups/companies` → 200

```json
[
  { "companyId": 1, "code": "JEPCO", "name": "Jordan Electric Power Company" },
  { "companyId": 2, "code": "IDECO", "name": "Irbid District Electricity Company" },
  { "companyId": 3, "code": "EDCO",  "name": "Electricity Distribution Company" }
]
```

### 6.3 `GET /api/lookups/categories` → 200

```json
[
  { "categoryCode": "SUBSIDIZED", "nameEn": "Subsidized", "nameAr": "مدعوم",
    "hasFixedDeduction": true, "applyCeiling": true },
  { "categoryCode": "NON_SUBSIDIZED", "nameEn": "Non-subsidized", "nameAr": "غير مدعوم",
    "hasFixedDeduction": false, "applyCeiling": false },
  { "categoryCode": "SERVICE_METER", "nameEn": "Service meter", "nameAr": "عداد خدمات",
    "hasFixedDeduction": false, "applyCeiling": false }
]
```

### 6.4 `GET /api/lookups/appliance-references?type=AIR_CONDITIONER` → 200 (FR-23)

Typical appliance models to compare with (Section 14). `type` is optional; an unknown type → **400**. Ordered by type, brand, model and power. `brand` and `model` can be `null`. The list is managed by administrators (Section 15.2); `backend/database/seed_appliance_references.sql` fills 19 typical sizes (no brand).

```json
[
  { "refId": 4, "applianceType": "AIR_CONDITIONER", "brand": "Gree", "model": "GWH18", "ratedPowerW": 1650 }
]
```

**Appliance types:** `AIR_CONDITIONER`, `REFRIGERATOR`, `WASHING_MACHINE`, `WATER_HEATER`, `ELECTRIC_HEATER`, `TELEVISION`, `OVEN`, `MICROWAVE`, `IRON`, `LIGHTING`, `WATER_PUMP`, `OTHER`.

---

## 7. Meters and household profile: FR-06 to FR-08 🟢 LIVE

### 7.1 `Meter` object

```json
{
  "meterId": 12,
  "meterNumber": "JE-4471029",
  "nickname": "Home",
  "categoryCode": "SUBSIDIZED",
  "company": { "companyId": 1, "code": "JEPCO", "name": "Jordan Electric Power Company" },
  "governorate": { "govCode": "AM", "nameEn": "Amman", "nameAr": "عمّان" },
  "isSimulated": false,
  "hasHouseholdProfile": true,
  "lastReading": { "readingId": 305, "readingKwh": 18452.300, "readingAt": "2026-12-13T16:30:00+00:00" },
  "deviceStatus": "ONLINE"
}
```

Times are returned in UTC (`+00:00`); call `.toLocal()` in Dart to show them in Jordan time.
`lastReading` is `null` until the first reading.
`deviceStatus`: whether the simulator sends readings for this meter. Values in Section 7.8.

### 7.2 List: `GET /api/meters` → 200 `Meter[]`

### 7.3 One: `GET /api/meters/{meterId}` → 200 `Meter` · 404

### 7.4 Add: `POST /api/meters` (FR-06, FR-07)

```json
{
  "meterNumber": "JE-4471029",
  "companyId": 1,
  "govCode": "AM",
  "categoryCode": "SUBSIDIZED",
  "nickname": "Home",
  "isSimulated": false
}
```

| Field                                  | Rules                                                                                                            |
| -------------------------------------- | ---------------------------------------------------------------------------------------------------------------- |
| `meterNumber`                          | required, 1–50 chars; unique per company                                                                         |
| `companyId`, `govCode`, `categoryCode` | required, from the lookups                                                                                       |
| `nickname`                             | optional, max 100                                                                                                |
| `isSimulated`                          | optional, default `false`. `true` = demo meter that can get a year of past readings at once (FR-11, Section 8.4) |

**201 → `MeterCreatedResponse`**

```json
{
  "meter": { "...": "Meter object" },
  "categoryAdjusted": false,
  "notice": null
}
```

**FR-07 (UC-03 alternative flow):** if the user already has a `SUBSIDIZED` meter and adds another as `SUBSIDIZED`, the meter is **saved as `NON_SUBSIDIZED`**:

```json
{
  "meter": { "...": "categoryCode is NON_SUBSIDIZED" },
  "categoryAdjusted": true,
  "notice": "You already have a subsidized meter. This meter was saved as non-subsidized."
}
```

Show `notice` to the user when `categoryAdjusted` is `true`.

The `Location` header contains the address of the new meter. `notice` is in English; when the app is in Arabic, show your own text when `categoryAdjusted` is `true`.

Errors: **400** fields · **400** `INVALID_REFERENCE` (unknown company, governorate or category) · **409** `METER_NUMBER_TAKEN` "This meter number is already registered for this company." · rarely **409** `SUBSIDIZED_METER_EXISTS`, when two subsidized meters are added at the same moment: send the request again.

### 7.5 Edit: `PUT /api/meters/{meterId}`

Same body as add, without `isSimulated`. **200 → `Meter`**.
Changing to `SUBSIDIZED` while another meter is subsidized → **409** `SUBSIDIZED_METER_EXISTS` "You already have a subsidized meter." (on edit the category is not changed silently).

### 7.6 Delete: `DELETE /api/meters/{meterId}` → **204**

Deletes the meter and all its readings, bills, alert rules, alerts and appliances, and its device key: the simulator can no longer send for it. Ask for confirmation.

### 7.7 Household profile: FR-08

`GET /api/meters/{meterId}/household-profile` → **200**, or **404** `HOUSEHOLD_PROFILE_NOT_FOUND` (not filled in yet: show an empty form).

`PUT /api/meters/{meterId}/household-profile` (creates or replaces) → **200** with the saved profile. Fields left out are cleared, so always send all of them:

```json
{
  "occupants": 5,
  "areaM2": 140,
  "hasAc": true,
  "waterHeaterType": "SOLAR",
  "heatingType": "GAS"
}
```

| Field             | Rules                                          |
| ----------------- | ---------------------------------------------- |
| `occupants`       | optional, integer ≥ 1                          |
| `areaM2`          | optional, number ≥ 0.01, saved with 2 decimals |
| `hasAc`           | optional, bool                                 |
| `waterHeaterType` | optional: `ELECTRIC`, `SOLAR`, `GAS`, `NONE`   |
| `heatingType`     | optional: `ELECTRIC`, `GAS`, `DIESEL`, `NONE`  |

### 7.8 Connect the meter simulator: FR-09 🟢 LIVE

Every meter gets its readings from the meter simulator (Section 13A). To connect them, the app creates a **device key** for the meter and the user copies it into the simulator. The key works only for this one meter.

**Device status:** `GET /api/meters/{meterId}/device` → **200**

```json
{
  "status": "ONLINE",
  "keyCreatedAt": "2026-12-18T09:00:00+00:00",
  "keyHint": "7Qx2",
  "lastReadingAt": "2026-12-18T12:00:00+00:00"
}
```

| `status`        | Meaning                                                         | App shows                           |
| --------------- | --------------------------------------------------------------- | ----------------------------------- |
| `NOT_CONNECTED` | No device key yet                                               | "Connect the simulator" button      |
| `WAITING`       | Key created, the simulator has not sent a reading yet           | "Waiting for the first reading"     |
| `ONLINE`        | The last reading from the simulator is at most 3 hours old      | Green dot                           |
| `OFFLINE`       | Key created, but no reading from the simulator for over 3 hours | "The meter is not sending readings" |

`keyCreatedAt`, `keyHint` (last 4 characters of the key; show it as "…7Qx2") and `lastReadingAt` are `null` when the status is `NOT_CONNECTED`. `lastReadingAt` is the time of the newest reading the simulator sent (not the time it was received); readings from the demo history or an administrator do not count. A new key starts again as `WAITING`.

**Create or replace the key:** `POST /api/meters/{meterId}/device/key` (no body) → **201**

```json
{
  "meterId": 12,
  "deviceKey": "vsdk_12_9fK2mQ8sLw0aZt4nV1yR7Qx2",
  "keyCreatedAt": "2026-12-18T09:00:00+00:00"
}
```

The full `deviceKey` is shown **only in this answer**; the server keeps only a hash of it. Show it with a copy button (or a QR code) and the text "Copy this key into the meter simulator. It is shown only once." Calling it again makes a new key, and the old key stops working at once (use it when the key was lost).

**Disconnect:** `DELETE /api/meters/{meterId}/device` → **204**. The key stops working. Readings already saved stay.

Errors: **404** `METER_NOT_FOUND`.

---

## 8. Readings and consumption: FR-09 to FR-12 🟢 LIVE

A **reading** is the number shown on the meter (cumulative kWh), not the usage. The server computes usage from the difference between readings.

Readings come from the **meter simulator** (Section 13A), not from the user. The app only shows them. After each new reading the server updates the consumption, the bill and the forecast, and checks the alert rules; the user learns about alerts through push notifications and the notification list (Section 13.7).

### 8.1 Correct a reading (administrators): `POST /api/admin/meters/{meterId}/readings` 🔒

The user does not type readings: the app has **no add-reading screen and no "Was the meter replaced?" dialog**. Until 3.1.0 this was `POST /api/meters/{meterId}/readings`; that address is gone (**405**).

An administrator can add a reading to **any** meter, for example when the simulator sent a wrong number. Body `{ "readingKwh": 18452.3, "readingAt": "2026-12-18T10:00:00Z", "isReplacement": false }` → **201** with the reading (`source: "MANUAL"`), `consumptionSinceLastKwh`, `monthToDateKwh`, `billSummary` and `alertsTriggered`. The rules are the same as for the simulator (Section 13A). It does not change the meter's `deviceStatus`. Errors: **403** (not an administrator) · **404** `METER_NOT_FOUND` · the reading codes of Section 16.3.

### 8.2 Reading history: `GET /api/meters/{meterId}/readings?from=2026-12-01&to=2026-12-31&page=1&pageSize=50` *(paged)*

Newest first. `from`/`to` are optional days in Jordan, both included. **400** `INVALID_DATE_RANGE` if `from` is after `to`.

```json
{ "items": [ { "readingId": 306, "readingKwh": 18452.300, "readingAt": "2026-12-13T16:30:00+00:00",
               "source": "SIMULATED", "isReplacement": false } ],
  "page": 1, "pageSize": 50, "totalCount": 13 }
```

| `source`    | Meaning                                                                         |
| ----------- | ------------------------------------------------------------------------------- |
| `SIMULATED` | Sent by the meter simulator, or made by the demo history (8.4). Normal from now |
| `MANUAL`    | Typed by a user before 3.0.0, or added in tests. Show it like the others        |

The list is read-only in the app: no edit or delete buttons. `isReplacement: true` marks the first reading of a new meter: show a small "Meter replaced" label.

### 8.3 Delete a reading (administrators): `DELETE /api/admin/meters/{meterId}/readings/{readingId}` 🔒

The app has no delete button. An administrator can delete a wrong reading of any meter → **204**; the consumption, bills and alerts are calculated again. Until 3.1.0 this was `DELETE /api/meters/{meterId}/readings/{readingId}`; that address is gone. Errors: **403** · **404** `METER_NOT_FOUND`, `READING_NOT_FOUND` · **400** `READING_MARKS_REPLACEMENT`.

### 8.4 Demo history: `POST /api/meters/{meterId}/readings/simulate` (FR-11)

Fills up to a year of **past** readings at once, so a new demo meter has charts and a forecast right away. The meter simulator (Section 13A) then sends the new readings from now on: it cannot send past days.

Only for meters with `isSimulated: true` (otherwise **400** `METER_NOT_SIMULATED`).

```json
{ "days": 30, "profile": "TYPICAL" }
```

| Field     | Rules                                                              |
| --------- | ------------------------------------------------------------------ |
| `days`    | 1–365; one reading per day, the last one today                     |
| `profile` | `LOW` (about 5 kWh a day), `TYPICAL` (about 12), `HIGH` (about 23) |

**201**

```json
{ "generatedCount": 30, "from": "2026-11-16", "to": "2026-12-15", "averageDailyKwh": 12.8 }
```

If the meter already has readings, the new ones continue after the last one, so `generatedCount` can be smaller than `days`. If there is already a reading today → **409** `READINGS_UP_TO_DATE`.

> Use **365 days** for a demo: it fills the charts and gives the forecast enough history.
>
> **Order:** add the meter → demo history (once) → connect the simulator (7.8). If the simulator has already sent a reading today, the demo history answers **409** `READINGS_UP_TO_DATE`.

### 8.5 Daily consumption: `GET /api/meters/{meterId}/consumption/daily?from=2026-12-01&to=2026-12-14` (FR-12)

```json
[
  { "day": "2026-12-12", "kwh": 9.400, "isInterpolated": false },
  { "day": "2026-12-13", "kwh": 11.100, "isInterpolated": true }
]
```

Without `from`/`to`: the current month. Days without data are left out. **400** `INVALID_DATE_RANGE`.

`isInterpolated: true` = no reading that day; the value was spread from the readings around it. Show it lighter or dashed.

### 8.6 Monthly consumption: `GET /api/meters/{meterId}/consumption/monthly?year=2026` (FR-12)

```json
[
  { "month": "2026-11", "kwh": 298.400, "days": 30, "isComplete": true },
  { "month": "2026-12", "kwh": 131.300, "days": 14, "isComplete": false }
]
```

Without `year`: the current year. Months without data are left out. `isComplete` is `true` only when the readings cover the whole month, with no meter replacement in it: compare only complete months.

---

## 9. Bill estimate: FR-13 to FR-16 🟢 LIVE

### 9.1 `BillEstimate` object

Example: subsidized meter, 420 kWh this month.

```json
{
  "billId": 57,
  "meterId": 12,
  "periodStart": "2026-12-01",
  "periodEnd": "2026-12-31",
  "isProjection": false,
  "categoryCode": "SUBSIDIZED",
  "tariff": { "versionId": 1, "name": "EMRC 2022 - report example", "effectiveFrom": "2022-04-01" },
  "totalKwh": 420.000,
  "lines": [
    { "lineNo": 1, "tierNo": 1, "fromKwh": 0,   "toKwh": 300,  "kwh": 300.000, "rateFils": 50,  "amountJd": 15.000 },
    { "lineNo": 2, "tierNo": 2, "fromKwh": 300, "toKwh": 600,  "kwh": 120.000, "rateFils": 100, "amountJd": 12.000 }
  ],
  "energyJd": 27.000,
  "deductionJd": 2.000,
  "ceiling": { "applied": false, "nonSubsidizedJd": 50.400 },
  "otherCharges": [],
  "otherChargesJd": 0.000,
  "totalJd": 25.000,
  "nextTier": { "currentTierNo": 2, "nextTierNo": 3, "startsAfterKwh": 600, "remainingKwh": 180.000, "nextRateFils": 200 },
  "disclaimer": "Estimate – not an official bill"
}
```

| Field                     | Meaning                                                                                                                                                                            |
| ------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `lines`                   | FR-15: one line per tier used. `toKwh` is `null` for the last (unlimited) tier                                                                                                     |
| `energyJd`                | Sum of `lines.amountJd`                                                                                                                                                            |
| `deductionJd`             | FR-14: fixed subsidy deduction (2.5 JD for 51–200 kWh, 2.0 JD for 201–600 kWh, else 0). Always 0 for non-subsidized and service meters                                             |
| `ceiling.applied`         | FR-14: `true` when the subsidized amount was capped at the non-subsidized amount (happens above ≈ 937.5 kWh)                                                                       |
| `ceiling.nonSubsidizedJd` | What the same kWh would cost non-subsidized (subsidized meters only; else `null`)                                                                                                  |
| `otherCharges`            | Extra charges of the tariff: `[{ "name": "...", "chargeType": "FIXED", "value": 1.000, "amountJd": 1.000 }]`. `PERCENT` is taken from the bill after the deduction and the ceiling |
| `totalJd`                 | `energyJd − deductionJd`, capped by the ceiling, `+ otherChargesJd`, rounded to fils                                                                                               |
| `nextTier`                | FR-16: kWh left before the next, more expensive tier. `null` when already in the last tier                                                                                         |

**Reference results (from the tariff in the analysis report).** The API must return exactly these `totalJd` values:

| kWh  | SUBSIDIZED        | NON_SUBSIDIZED | SERVICE_METER |
| ---- | ----------------- | -------------- | ------------- |
| 100  | 2.500             | 12.000         | 5.000         |
| 200  | 7.500             | 24.000         | 10.000        |
| 300  | 13.000            | 36.000         | 15.000        |
| 600  | 43.000            | 72.000         | 45.000        |
| 800  | 85.000            | 96.000         | 85.000        |
| 1000 | 120.000 (ceiling) | 120.000        | 125.000       |

### 9.2 Rules

- One bill per meter and calendar month (Jordan time). It is updated after every change to the readings.
- A month uses the tariff in force on its first day, so **old bills keep their old tariff**.
- Changing the meter's category recalculates all bills of that meter.
- No tariff in force → **409** `NO_ACTIVE_TARIFF`. Show "The bill cannot be calculated yet".

### 9.3 Current month: `GET /api/meters/{meterId}/bill/current` → 200 `BillEstimate`

The bill until today. Before any reading this month, `totalKwh` is `0`, `lines` is `[]` and `billId` is `null`.

### 9.4 History: `GET /api/meters/{meterId}/bills?year=2026` → 200

Summaries, newest first:

```json
[
  { "billId": 57, "periodStart": "2026-12-01", "periodEnd": "2026-12-31", "totalKwh": 420.000,
    "totalJd": 25.000, "isProjection": false, "isComplete": false },
  { "billId": 49, "periodStart": "2026-11-01", "periodEnd": "2026-11-30", "totalKwh": 298.400,
    "totalJd": 12.920, "isProjection": false, "isComplete": true }
]
```

Without `year`: the current year. `isComplete` is `true` when the readings cover the whole month, so the bill will not grow any more.

### 9.5 One bill: `GET /api/bills/{billId}` → 200 `BillEstimate`

Error: **404** `BILL_NOT_FOUND` (does not exist, or belongs to another user).

### 9.6 Bill calculator: `POST /api/bills/calculate`

Calculates without saving: for a "what if I use X kWh?" screen.

```json
{ "categoryCode": "SUBSIDIZED", "kwh": 420, "date": "2026-12-14" }
```

| Field          | Rules                                                       |
| -------------- | ----------------------------------------------------------- |
| `categoryCode` | required: `SUBSIDIZED`, `NON_SUBSIDIZED` or `SERVICE_METER` |
| `kwh`          | required, 0 to 1000000: the use of a whole month            |
| `date`         | optional, default today: any day of the month to calculate  |

**200 → `BillEstimate`** with `billId: null` and `meterId: null`. Errors: **400** `INVALID_REFERENCE` (unknown category) · **409** `NO_ACTIVE_TARIFF`.

---

## 10. Charts and comparison: FR-17, FR-18 🟢 LIVE

### 10.1 Chart data: `GET /api/meters/{meterId}/analytics/chart?granularity=daily&from=2026-12-12&to=2026-12-15` (FR-17)

| `granularity`     | One point is | Without dates                           | At most    |
| ----------------- | ------------ | --------------------------------------- | ---------- |
| `daily` (default) | a day        | last 30 days                            | 366 days   |
| `monthly`         | a month      | last 12 months                          | 120 months |
| `yearly`          | a year       | from the first year with data until now |            |

`from` and `to` are optional days, both included. For `monthly` and `yearly` they are widened to whole months or years, and the answer shows the dates that were used.

```json
{
  "granularity": "daily",
  "from": "2026-12-12",
  "to": "2026-12-15",
  "unit": "kWh",
  "points": [
    { "label": "2026-12-12", "periodStart": "2026-12-12", "kwh": 8.900, "costJd": null, "isPartial": false },
    { "label": "2026-12-13", "periodStart": "2026-12-13", "kwh": 9.400, "costJd": null, "isPartial": false },
    { "label": "2026-12-14", "periodStart": "2026-12-14", "kwh": 4.100, "costJd": null, "isPartial": true },
    { "label": "2026-12-15", "periodStart": "2026-12-15", "kwh": null,  "costJd": null, "isPartial": false }
  ],
  "totalKwh": 22.400,
  "averageKwh": 7.467
}
```

| Field        | Meaning                                                                                                                                                                        |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `points`     | One for **every** day, month or year of the period, in order, so the chart axis has no gaps                                                                                    |
| `label`      | `2026-12-15`, `2026-12` or `2026`                                                                                                                                              |
| `kwh`        | `null` = unknown (no readings). Leave a gap in the chart, **do not draw 0**                                                                                                    |
| `costJd`     | `monthly`: the bill of the month. `yearly`: the sum of its bills. Always `null` for `daily`, because the tiers apply to a whole month. Also `null` when no tariff was in force |
| `isPartial`  | `true` = the readings cover only a part of this period, e.g. today or the current month. Draw it lighter                                                                       |
| `averageKwh` | Average of the points that have a value; `null` without data                                                                                                                   |

Errors: **400** `INVALID_DATE_RANGE` (`from` after `to`, too long, or outside 2000–2100).

### 10.2 Compare periods: `GET /api/meters/{meterId}/analytics/compare` (FR-18)

Either a preset or the dates of both periods. Without parameters, the first preset is used.

```
?preset=THIS_MONTH_VS_LAST_MONTH
?preset=THIS_MONTH_VS_SAME_MONTH_LAST_YEAR
?aFrom=2026-12-01&aTo=2026-12-14&bFrom=2026-11-01&bTo=2026-11-14
```

**Presets are fair:** they compare only complete days, and the same number of days in both months. If the last reading was on 15 December, 1–14 December is compared with 1–14 November.

```json
{
  "periodA": { "label": "Dec 2026 (1–14)", "from": "2026-12-01", "to": "2026-12-14",
               "kwh": 131.300, "costJd": 4.065, "averageDailyKwh": 9.379, "isComplete": true },
  "periodB": { "label": "Nov 2026 (1–14)", "from": "2026-11-01", "to": "2026-11-14",
               "kwh": 118.900, "costJd": 3.445, "averageDailyKwh": 8.493, "isComplete": true },
  "differenceKwh": 12.400,
  "differencePercent": 10.43,
  "trend": "UP"
}
```

| Field               | Meaning                                                                                                                 |
| ------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| `label`             | English text. For Arabic, build your own from `from` and `to`                                                           |
| `costJd`            | The bill for these kWh alone. A period over several months is priced month by month. `null` when no tariff was in force |
| `averageDailyKwh`   | Average of the days with data. Use it when the periods have different lengths                                           |
| `isComplete`        | `false` = readings are missing for a part of the period. Show a note                                                    |
| `differenceKwh`     | A − B                                                                                                                   |
| `differencePercent` | Relative to B; `null` when B is 0 kWh                                                                                   |
| `trend`             | `UP`, `DOWN` or `SAME` (within ±2 %)                                                                                    |

Errors: **422** `NOT_ENOUGH_DATA` (no complete day this month yet, or a period without any data; `detail` names it) · **400** `INVALID_DATE_RANGE` · **400** with `errors` (unknown preset, not all four dates, or a preset together with dates).

---

## 11. Forecast: FR-19 🟢 LIVE

### `GET /api/meters/{meterId}/forecast` → 200

Month-end prediction with a low–high range (UC-05). Works on every day of the month.

```json
{
  "asOf": "2026-12-14",
  "periodStart": "2026-12-01",
  "periodEnd": "2026-12-31",
  "monthToDateKwh": 131.300,
  "predicted": { "kwh": 301.800, "jd": 13.180, "tierNo": 2 },
  "low":       { "kwh": 268.400, "jd": 11.420, "tierNo": 1 },
  "high":      { "kwh": 352.100, "jd": 18.210, "tierNo": 2 },
  "method": "MODEL",
  "model": { "modelId": 3, "name": "lightgbm_monthly_v1" },
  "confidenceNote": "In our tests, most months ended inside this range.",
  "billId": 58,
  "disclaimer": "Estimate – not an official bill"
}
```

| Field            | Meaning                                                                                                                                                                                |
| ---------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `asOf`           | The last **complete** day with readings. The forecast starts after it. Normally yesterday; if it is older, the simulator has stopped sending: show "The meter is not sending readings" |
| `monthToDateKwh` | Used this month until the last reading, the same as in the current bill. The forecast is never lower                                                                                   |
| `method`         | `MODEL` (machine-learning model) or `DAILY_AVERAGE` (UC-05 fallback)                                                                                                                   |
| `model`          | `null` when `method` is `DAILY_AVERAGE`                                                                                                                                                |
| `low` / `high`   | The range. It gets smaller towards the end of the month. With `DAILY_AVERAGE` it is ±40 % of the **remaining** days                                                                    |
| `jd`             | Bill for that kWh (with deduction and ceiling for the meter's category)                                                                                                                |
| `tierNo`         | Tier the month would end in: show a warning if it is higher than now                                                                                                                   |
| `confidenceNote` | English text to show under the range. For Arabic, use your own translation                                                                                                             |
| `billId`         | The saved forecast; `GET /api/bills/{billId}` shows its tiers (`isProjection: true`). There is one per month and it is updated with every call. It is **not** in the bill history      |

`DAILY_AVERAGE` is used when the 30 days before are not completely covered by readings (e.g. a new meter), or when no model is active. The app needs no special handling.

Errors: **422** `NOT_ENOUGH_DATA` when there are fewer than 3 complete days with readings this month (so always on the first days of a month). Show "The forecast appears after the first 3 days of the month." (if the meter is not `ONLINE`, show its device status instead, Section 7.8) · **409** `NO_ACTIVE_TARIFF`.

The forecast is calculated from the readings the simulator sends, so it changes during the day as new readings arrive.

---

## 12. Home dashboard 🟢 LIVE

### `GET /api/meters/{meterId}/dashboard` → 200

Everything the home screen needs in one call. Every number is the same as on the other screens (bill, forecast, consumption), because the server takes them from there.

```json
{
  "meter": { "meterId": 12, "nickname": "Home", "categoryCode": "SUBSIDIZED" },
  "today": { "day": "2026-12-14", "kwh": 4.100 },
  "monthToDate": { "kwh": 131.300, "jd": 4.065, "days": 14 },
  "nextTier": { "currentTierNo": 1, "nextTierNo": 2, "startsAfterKwh": 300, "remainingKwh": 168.700, "nextRateFils": 100 },
  "forecast": { "predictedKwh": 301.800, "predictedJd": 13.180, "lowJd": 11.420, "highJd": 18.210, "method": "MODEL" },
  "lastMonth": { "month": "2026-11", "kwh": 298.400, "jd": 12.920, "isComplete": true },
  "lastReadingAt": "2026-12-13T16:30:00+00:00",
  "unreadNotifications": 2,
  "deviceStatus": "ONLINE",
  "disclaimer": "Estimate – not an official bill"
}
```

| Field                 | Meaning                                                                                                                                       |
| --------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `today.kwh`           | Used today until the last reading (as in `consumption/daily`). `null` when there is no data for today yet                                     |
| `monthToDate`         | Like the current bill: `kwh` = `totalKwh`, `jd` = `totalJd`. `jd` is `null` when no tariff is in force. `days` = days of this month with data |
| `nextTier`            | As in the bill (FR-16). `null` in the last tier, or when no tariff is in force                                                                |
| `forecast`            | The forecast in short (Section 11). `null` when there is not enough data or no tariff: show the empty state, not an error                     |
| `lastMonth`           | `null` without data. `jd` is `null` when that month has no bill. `isComplete: false` = readings are missing for a part                        |
| `lastReadingAt`       | `null` before the first reading                                                                                                               |
| `unreadNotifications` | The number on the bell                                                                                                                        |
| `deviceStatus`        | The meter simulator's status (Section 7.8). Show "The meter is not sending readings" when it is `OFFLINE`                                     |

A new meter without readings gives **200** with `kwh: 0`, `days: 0` and the other parts `null`. Errors: **404** `METER_NOT_FOUND`.

There is no "Add reading" button on the home screen.

---

## 13. Alerts and notifications: FR-20 to FR-22 🟢 LIVE

The user adds **rules** to a meter. After every new reading the server checks them. A rule that is met creates an **alert** and a **notification**, and sends a push to the user's phones.

### 13.1 Rule types

| `ruleType`       | FR  | `thresholdValue` means              | Fires when                                                       |
| ---------------- | --- | ----------------------------------- | ---------------------------------------------------------------- |
| `KWH_LIMIT`      | 20  | Monthly kWh limit, e.g. `300`       | Use this month is above the limit                                |
| `BUDGET_JD`      | 20  | Monthly budget in JD, e.g. `20`     | The forecast bill, or later the bill itself, is above the budget |
| `TIER_WARNING`   | 20  | kWh before the next tier, e.g. `20` | That many kWh or fewer are left in the current tier              |
| `ABOVE_FORECAST` | 21  | Not used: leave it out              | Use is above the high value of the forecast (see below)          |

**No repeated alerts:** a rule gives the same alert once per month. It can fire again in the same month when its limit was changed, and `TIER_WARNING` warns once for each tier.

**Only the current month counts.** Readings of earlier months never cause alerts. A new or changed rule is checked when the next reading is saved, not immediately.

**`ABOVE_FORECAST`:** the server takes the first forecast of the month and calculates the most it expected until the last complete day. The comparison starts 7 days after that first forecast, because a few busy days are normal. So this alert comes on day 11 of a month at the earliest.

### 13.2 Rules of a meter: `GET /api/meters/{meterId}/alert-rules` → 200

Oldest first.

```json
[
  { "ruleId": 7, "meterId": 12, "ruleType": "BUDGET_JD", "thresholdValue": 20.000, "isActive": true },
  { "ruleId": 8, "meterId": 12, "ruleType": "TIER_WARNING", "thresholdValue": 20.000, "isActive": true }
]
```

### 13.3 Add a rule: `POST /api/meters/{meterId}/alert-rules`

```json
{ "ruleType": "BUDGET_JD", "thresholdValue": 20, "isActive": true }
```

| Field            | Rules                                                                                          |
| ---------------- | ---------------------------------------------------------------------------------------------- |
| `ruleType`       | required, one of the four types                                                                |
| `thresholdValue` | required except for `ABOVE_FORECAST`; more than 0, at most 99999999.999, saved with 3 decimals |
| `isActive`       | default `true`                                                                                 |

**201 → rule**. Errors: **409** `RULE_EXISTS` when the meter already has a rule of that type (edit it instead) · **400** `INVALID_THRESHOLD` when the limit is missing or 0.

### 13.4 Edit: `PUT /api/alert-rules/{ruleId}`

```json
{ "thresholdValue": 25, "isActive": true }
```

**200 → rule**. Send both fields. Use `isActive: false` to pause a rule. The type cannot change. Errors: **404** `RULE_NOT_FOUND` · **400** `INVALID_THRESHOLD`.

### 13.5 Delete: `DELETE /api/alert-rules/{ruleId}` → **204**

This also deletes the alerts and notifications of the rule. To keep them, pause the rule instead.

### 13.6 Alert history: `GET /api/alerts?meterId=12&page=1&pageSize=50` *(paged)*

Newest first. Without `meterId`: the alerts of all the user's meters.

```json
{
  "items": [
    { "alertId": 91, "ruleId": 8, "meterId": 12, "alertType": "TIER_WARNING",
      "observedValue": 280.600, "expectedValue": 300.000,
      "message": "Only 19.4 kWh left before the next tier",
      "triggeredAt": "2026-12-13T16:30:05+00:00" }
  ],
  "page": 1, "pageSize": 50, "totalCount": 1
}
```

| `alertType`       | `observedValue`                      | `expectedValue`                               |
| ----------------- | ------------------------------------ | --------------------------------------------- |
| `KWH_LIMIT`       | kWh used this month                  | the limit                                     |
| `BUDGET_FORECAST` | expected bill of the whole month, JD | the budget                                    |
| `BUDGET_JD`       | bill until now, JD                   | the budget                                    |
| `TIER_WARNING`    | kWh used this month                  | kWh where the next tier starts                |
| `ABOVE_FORECAST`  | kWh used until the last complete day | the most the forecast expected until that day |

A `BUDGET_JD` rule can give **two** alerts in a month: first `BUDGET_FORECAST` (you will probably pass the budget), later `BUDGET_JD` (you passed it).

Treat an unknown `alertType` as a normal alert and show its text: demo data in the database can have other types, with `expectedValue: null`.

### 13.7 Notifications (FR-22)

Every alert creates one notification. It is kept in the app list even if push is off.

`GET /api/notifications?unreadOnly=false&page=1&pageSize=50` *(paged)*, newest first

```json
{
  "items": [
    { "notificationId": 140, "alertId": 91, "meterId": 12, "meterNickname": "Home",
      "alertType": "TIER_WARNING",
      "title": "Only 19.4 kWh left before the next tier",
      "body": "Home (12/2026): 280.6 kWh used so far. After 300 kWh, each kWh costs more.",
      "sentAt": "2026-12-13T16:30:06+00:00", "isRead": false,
      "createdAt": "2026-12-13T16:30:05+00:00" }
  ],
  "page": 1, "pageSize": 50, "totalCount": 1
}
```

`sentAt` is `null` when no push was delivered (no device registered or push failed). `meterNickname` can be `null`.

| Endpoint                                        | Response                                  |
| ----------------------------------------------- | ----------------------------------------- |
| `GET /api/notifications/unread-count`           | `{ "count": 2 }`: for the bell badge      |
| `POST /api/notifications/{notificationId}/read` | **204**; **404** `NOTIFICATION_NOT_FOUND` |
| `POST /api/notifications/read-all`              | **204**                                   |

Titles, bodies and messages are in the user's `language` (`ar`/`en`). After the user changes the language, the old notifications change too.

A notification can disappear when its rule is deleted (or, in tests only, when the reading that caused it is deleted).

Since readings come from the simulator, alerts arrive **while the app is closed**: push and the notification list are now the only way the user learns about them.

### 13.8 Push devices (FR-22)

Push uses **Firebase Cloud Messaging (FCM)**. After login and whenever FCM gives a new token:

`PUT /api/devices` (creates or updates) → **204**

```json
{ "fcmToken": "dXk3...:APA91b...", "platform": "ANDROID" }
```

`platform`: `ANDROID` or `IOS`. A phone belongs to the user who registered it last. The server keeps the 10 newest phones of a user and removes tokens that no longer work.

On logout, before calling `/api/auth/logout`: `DELETE /api/devices/{fcmToken}` → **204** (also when the token is unknown). Otherwise the phone still gets the alerts of the old user.

**What the phone receives:** a normal notification with `title` and `body`, plus this FCM `data` (all values are strings):

```json
{ "type": "ALERT", "notificationId": "140", "alertId": "91", "meterId": "12", "alertType": "TIER_WARNING" }
```

On tap: open the meter's home screen, then call `/read`. While the app is open, FCM shows nothing by itself: handle `FirebaseMessaging.onMessage` and refresh the bell badge.

> Real pushes need the Firebase project's key file on the server. Until it is configured, the server only writes the push to its log and `sentAt` stays `null`; everything else works.

---

## 13A. Device API (for the meter simulator): FR-09, FR-10 🟢 LIVE

**For the meter simulator project, not for the Flutter app.** The simulator acts like a smart meter: for each connected meter it keeps a cumulative kWh number that grows with the household's use, and sends it to the server.

### 13A.1 Connecting

1. The user adds the meter in the app and taps "Connect the simulator" → the app calls `POST /api/meters/{meterId}/device/key` and shows the key (Section 7.8).
2. The user copies the key into the simulator, with the meter's starting number (the last reading, or any number for a new meter).
3. The simulator sends readings with this key. The key works for one meter only; a simulator that runs several meters keeps one key per meter.

### 13A.2 Send readings: `POST /api/device/readings`

Header `X-Device-Key: vsdk_12_9fK2mQ8sLw0aZt4nV1yR7Qx2`, no `Authorization` header.

```json
{
  "readings": [
    { "readingKwh": 18452.3, "readingAt": "2026-12-18T09:00:00Z", "isReplacement": false },
    { "readingKwh": 18453.1, "readingAt": "2026-12-18T10:00:00Z", "isReplacement": false }
  ]
}
```

| Field           | Rules                                                                                                                                                         |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `readings`      | required, 1 to 500 readings, oldest first, each with a later time than the one before                                                                         |
| `readingKwh`    | required, 0 to 99999999.999, saved with 3 decimals                                                                                                            |
| `readingAt`     | required, **with a time zone** (`Z` or `+03:00`; without one it is read as the server's local time), not in the future, at most 5 years old, unique per meter |
| `isReplacement` | default `false`. `true` only on the first reading of a new meter (the number starts again from a low value)                                                   |

**How often:** one reading **every hour** (allowed: every 15 to 60 minutes). The server needs at least one reading a day; more readings make the day and month boundaries exact. If the simulator was offline, it sends the missed readings in one request when it is back.

**Real time only:** a reading cannot be in the future, so the simulator runs on the real clock. Past days for a demo come from the demo history (Section 8.4).

**200 → `DeviceReadingsResult`**

```json
{
  "meterId": 12,
  "accepted": 2,
  "skipped": 0,
  "lastReading": { "readingKwh": 18453.100, "readingAt": "2026-12-18T10:00:00+00:00" },
  "alertsTriggered": 1
}
```

| Field             | Meaning                                                                                                  |
| ----------------- | -------------------------------------------------------------------------------------------------------- |
| `accepted`        | Readings saved                                                                                           |
| `skipped`         | Readings already saved with the same time **and** the same kWh: a repeated request is safe, not an error |
| `lastReading`     | The meter's newest reading after this request. A restarted simulator can continue from it                |
| `alertsTriggered` | Number of alerts these readings caused. The user gets them as push notifications (Section 13.7)          |

The saved readings have `source: "SIMULATED"`. After each request the server does what it did for a typed reading: consumption, bill, forecast and alert rules are updated, and pushes are sent.

**All or nothing:** if one reading of the request breaks a rule, nothing is saved. The error has `readingIndex`, the position (from 0) of the first bad reading:

```json
{ "status": 400, "title": "Business rule violated", "code": "READING_DECREASED", "readingIndex": 1,
  "detail": "The reading is lower than the previous reading (18452.300). Was the meter replaced?" }
```

| Status | `code`                   | When                                                                                 |
| ------ | ------------------------ | ------------------------------------------------------------------------------------ |
| 400    | (field errors)           | Missing field, more than 500 readings, or not oldest first                           |
| 400    | `READING_DECREASED`      | FR-10: lower than the reading before it, and `isReplacement` is not `true`           |
| 400    | `READING_ABOVE_NEXT`     | A late reading is higher than the saved reading after it                             |
| 400    | `READING_IN_FUTURE`      | `readingAt` is in the future (check the simulator's clock)                           |
| 400    | `READING_TOO_OLD`        | More than 5 years old                                                                |
| 401    | `INVALID_DEVICE_KEY`     | Key missing, wrong, replaced or disconnected, or the meter was deleted. Stop sending |
| 409    | `READING_DUPLICATE_TIME` | A reading with the same time but **another** kWh is already saved                    |
| 429    | —                        | More than 60 requests a minute with one key (no body). Wait a minute                 |

With `isReplacement: true`, what the old meter used after its last reading is unknown, so nothing is counted between the two readings.

The body is checked before the key: a wrong body gives **400** even with a wrong key. A reading may be older than saved readings (a missed one sent late), as long as it fits between them.

### 13A.3 Notes for the simulator project

The simulator is built: `backend/VoltsightReadingMeterSimulator` (how to run it: its `README.md`). It follows the notes below.

- Make the use realistic: more in the evening than at night, more in summer (air conditioning) and winter (heating), and a little random noise. The household profile (Section 7.7) can set the level.
- The number only grows (except after a replacement). Keep it with 3 decimals.
- Keep each meter's key secret: it is the only thing that allows sending readings for that meter.
- Send times in UTC (`Z`). The server converts to Jordan time itself.
- Base URL as in Section 1. Example:

```bash
curl -X POST http://localhost:5254/api/device/readings \
  -H "Content-Type: application/json" -H "X-Device-Key: vsdk_12_9fK2mQ8sLw0aZt4nV1yR7Qx2" \
  -d '{"readings":[{"readingKwh":18453.1,"readingAt":"2026-12-18T10:00:00Z"}]}'
```

---

## 14. Appliances: FR-23 🟢 LIVE (optional feature, priority C)

The user lists the main appliances of a home. The app shows what each one probably uses, and whether its power is normal compared with a typical model (a **reference**, Section 6.4).

### 14.1 `Appliance` object

```json
{
  "applianceId": 31,
  "meterId": 12,
  "applianceType": "AIR_CONDITIONER",
  "ratedPowerW": 2100,
  "hoursPerDay": 6,
  "reference": { "refId": 2, "brand": null, "model": "1.5 ton (18,000 BTU) inverter", "ratedPowerW": 1650 },
  "estimatedDailyKwh": 12.600,
  "estimatedMonthlyKwh": 378.000,
  "shareOfMonthPercent": 41.7,
  "comparison": { "differencePercent": 27.3, "status": "ABOVE_REFERENCE" }
}
```

| Field                 | Meaning                                                                                                                                                                                                                            |
| --------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `estimatedDailyKwh`   | `ratedPowerW × hoursPerDay / 1000`, 3 decimals                                                                                                                                                                                     |
| `estimatedMonthlyKwh` | daily × 30                                                                                                                                                                                                                         |
| `shareOfMonthPercent` | `estimatedMonthlyKwh` as a percent of what the meter really used **last month**, 1 decimal. `null` when last month is not complete. Can be above 100 when the hours are too high                                                   |
| `reference`           | The reference model, or `null` when none was chosen (or it was deleted by an administrator)                                                                                                                                        |
| `comparison`          | FR-23: `ratedPowerW` against the reference's power, in percent of the reference. `status`: `BELOW_REFERENCE` (more than 10 % below), `NEAR_REFERENCE` (within ±10 %, both included), `ABOVE_REFERENCE`. `null` without a reference |

### 14.2 Endpoints

| Method | Path                               | Body                        | Response                            |
| ------ | ---------------------------------- | --------------------------- | ----------------------------------- |
| GET    | `/api/meters/{meterId}/appliances` | —                           | **200** `Appliance[]`, oldest first |
| POST   | `/api/meters/{meterId}/appliances` | see below                   | **201** `Appliance`                 |
| PUT    | `/api/appliances/{applianceId}`    | see below (send all fields) | **200** `Appliance`                 |
| DELETE | `/api/appliances/{applianceId}`    | —                           | **204**                             |

```json
{ "applianceType": "AIR_CONDITIONER", "refId": 2, "ratedPowerW": 2100, "hoursPerDay": 6 }
```

| Field           | Rules                                                                                                          |
| --------------- | -------------------------------------------------------------------------------------------------------------- |
| `applianceType` | required, from the appliance types list (Section 6.4)                                                          |
| `refId`         | optional, from `/api/lookups/appliance-references`, of the **same type**                                       |
| `ratedPowerW`   | 0.001 to 100000, saved with 3 decimals. Required without `refId`; when left out, the reference's power is used |
| `hoursPerDay`   | required, 0 to 24, saved with 2 decimals                                                                       |

Errors: **400** fields (e.g. `RatedPowerW` when there is neither a power nor a reference) · **400** `INVALID_REFERENCE` (unknown reference, or one of another type) · **404** `METER_NOT_FOUND` · **404** `APPLIANCE_NOT_FOUND` (does not exist, or belongs to another user).

Deleting the meter deletes its appliances.

---

## 15. Administration: FR-24 🟢 LIVE, FR-25 🟢 LIVE, FR-26 🟢 LIVE

All endpoints need `role = "ADMIN"`; otherwise **403**.

### 15.1 Tariff versions: FR-24, UC-10 🟢 LIVE

**Lifecycle:** `DRAFT` → (test passes) → `ACTIVE` → `ARCHIVED`.
Only `DRAFT` versions can be edited or deleted. Bills of months from `effectiveFrom` on use the new version; **bills of earlier months keep the old one**.

`ARCHIVED` means "replaced by a newer version". It is still used for the months before its `effectiveTo`, so next month's tariff can be activated today.

**`TariffVersion` object**

```json
{
  "versionId": 2,
  "name": "EMRC residential tariff 2027",
  "decisionRef": "EMRC decision 2027/14",
  "effectiveFrom": "2027-01-01",
  "effectiveTo": null,
  "status": "DRAFT",
  "tiers": [
    { "categoryCode": "SUBSIDIZED", "tierNo": 1, "lowerKwh": 0,   "upperKwh": 300,  "rateFils": 50 },
    { "categoryCode": "SUBSIDIZED", "tierNo": 2, "lowerKwh": 300, "upperKwh": 600,  "rateFils": 100 },
    { "categoryCode": "SUBSIDIZED", "tierNo": 3, "lowerKwh": 600, "upperKwh": null, "rateFils": 200 }
  ],
  "deductions": [
    { "categoryCode": "SUBSIDIZED", "minKwh": 51,  "maxKwh": 200, "amountJd": 2.500 },
    { "categoryCode": "SUBSIDIZED", "minKwh": 201, "maxKwh": 600, "amountJd": 2.000 }
  ],
  "otherCharges": [
    { "name": "TV fee", "chargeType": "FIXED", "value": 0.000 }
  ]
}
```

| Field           | Rules                                                                                                                                             |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| `name`          | required, up to 150 characters                                                                                                                    |
| `decisionRef`   | optional, up to 500 characters                                                                                                                    |
| `effectiveFrom` | required, **the first day of a month**                                                                                                            |
| `effectiveTo`   | set by the server when the next version is activated; the day itself is not included                                                              |
| `tiers`         | required. `lowerKwh` exclusive, `upperKwh` inclusive, `null` = unlimited; the first tier starts at `0`. Send every field, also `"upperKwh": null` |
| `deductions`    | optional. Ranges in whole kWh, both ends included; only for categories with a fixed deduction                                                     |
| `otherCharges`  | optional. `chargeType`: `FIXED` (JD) or `PERCENT` (`5` = 5 %, at most 100)                                                                        |

| Method | Path                             | Body                                                         | Response                                                                            |
| ------ | -------------------------------- | ------------------------------------------------------------ | ----------------------------------------------------------------------------------- |
| GET    | `/api/admin/tariffs`             | —                                                            | **200** list (without tiers): `versionId, name, effectiveFrom, effectiveTo, status` |
| GET    | `/api/admin/tariffs/{versionId}` | —                                                            | **200** `TariffVersion`                                                             |
| POST   | `/api/admin/tariffs`             | `TariffVersion` without `versionId`, `status`, `effectiveTo` | **201** `TariffVersion` (status `DRAFT`)                                            |
| PUT    | `/api/admin/tariffs/{versionId}` | same as POST                                                 | **200**; **409** `TARIFF_NOT_DRAFT`                                                 |
| DELETE | `/api/admin/tariffs/{versionId}` | —                                                            | **204**; **409** `TARIFF_NOT_DRAFT`                                                 |

**Test (UC-10 step 3):** `POST /api/admin/tariffs/{versionId}/test`

Optional body with expected results; without a body, only the structure checks run. It changes nothing.

```json
{ "cases": [ { "categoryCode": "SUBSIDIZED", "kwh": 300, "expectedJd": 13.000 },
             { "categoryCode": "NON_SUBSIDIZED", "kwh": 1000, "expectedJd": 120.000 } ] }
```

**200**

```json
{
  "passed": false,
  "structureErrors": [],
  "cases": [
    { "categoryCode": "SUBSIDIZED", "kwh": 300, "expectedJd": 14.000, "actualJd": 13.000, "passed": false },
    { "categoryCode": "NON_SUBSIDIZED", "kwh": 1000, "expectedJd": 120.000, "actualJd": 120.000, "passed": true }
  ]
}
```

With structure errors the cases cannot be calculated, so `cases` is empty:

```json
{ "passed": false, "cases": [],
  "structureErrors": [ "SERVICE_METER: tiers have a gap between 300 and 350 kWh." ] }
```

Structure checks: every category has tiers numbered 1, 2, 3… that start at 0 without gaps or overlaps, and only the last one is unlimited. Deduction ranges are in whole kWh and do not overlap.

**Activate (UC-10 step 4):** `POST /api/admin/tariffs/{versionId}/activate` → **200** `TariffVersion` (status `ACTIVE`).

The body is the same as for the test, with **at least one case**. The server runs the test again and activates only if everything passes; otherwise the version stays a draft. The previous version gets `effectiveTo` = this version's `effectiveFrom` and status `ARCHIVED`, and the bills from that month on are recalculated.

Errors: **409** `TARIFF_NOT_TESTED` (no cases sent) · **409** `TARIFF_TEST_FAILED` (`detail` names the failed cases) · **409** `TARIFF_OVERLAP` (a published version starts on the same day or later) · **409** `TARIFF_NOT_DRAFT`.

All endpoints with `{versionId}`: **404** `TARIFF_NOT_FOUND`. An unknown category: **400** `INVALID_REFERENCE`.

**How to become an administrator:** there is no endpoint for it. Run this in the database, then log in again to get a new token:

```sql
UPDATE app_user SET role = 'ADMIN' WHERE email = 'you@example.com';
```

### 15.2 Reference appliances: FR-25 🟢 LIVE

| Method | Path                                      | Body             | Response                                                            |
| ------ | ----------------------------------------- | ---------------- | ------------------------------------------------------------------- |
| GET    | `/api/admin/appliance-references`         | —                | **200** list (same shape and order as Section 6.4)                  |
| POST   | `/api/admin/appliance-references`         | see below        | **201** reference                                                   |
| PUT    | `/api/admin/appliance-references/{refId}` | same, all fields | **200** reference                                                   |
| DELETE | `/api/admin/appliance-references/{refId}` | —                | **204** (user appliances keep their own power; the link is cleared) |

```json
{ "applianceType": "REFRIGERATOR", "brand": "LG", "model": "GN-B422", "ratedPowerW": 150 }
```

| Field           | Rules                                                           |
| --------------- | --------------------------------------------------------------- |
| `applianceType` | required, from the appliance types list (Section 6.4)           |
| `brand`         | optional, max 100. Spaces around it are removed; empty = `null` |
| `model`         | optional, max 100, the same                                     |
| `ratedPowerW`   | required, 0.001 to 100000, saved with 3 decimals                |

Errors: **400** fields · **404** `APPLIANCE_REFERENCE_NOT_FOUND` · **409** `APPLIANCE_REFERENCE_EXISTS` (the same type, brand and model already exist; upper or lower case does not matter).

Changing a reference's power changes the comparison of the user appliances that use it, not their own power.

**Other charges** (FR-25) are part of each tariff version: edit them in the tariff's `otherCharges` (Section 15.1).

### 15.3 Forecast model versions: FR-26 🟢 LIVE

**`ModelVersion` object**

```json
{
  "modelId": 3,
  "name": "lightgbm_monthly_v1",
  "algorithm": "LightGBM (point + low/high quantiles)",
  "trainingDataset": "ESHED-38 v2: 38 homes in Erbil, 2020-2023",
  "trainedAt": "2026-11-20T12:00:00+00:00",
  "maeJd": 5.961,
  "isActive": true
}
```

| Method | Path                                   | Body                                 | Response                                                                                                  |
| ------ | -------------------------------------- | ------------------------------------ | --------------------------------------------------------------------------------------------------------- |
| GET    | `/api/admin/models`                    | —                                    | **200** `ModelVersion[]`, newest first                                                                    |
| POST   | `/api/admin/models`                    | object without `modelId`, `isActive` | **201** (inactive); **409** `MODEL_NAME_TAKEN`                                                            |
| POST   | `/api/admin/models/{modelId}/activate` | —                                    | **200**: this model becomes the only active one; **404** `MODEL_NOT_FOUND`; **409** `MODEL_FILES_INVALID` |

| Field             | Rule                                                                                                                                                                      |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `name`            | Required, at most 150 characters: letters, digits, `.`, `_`, `-`. It is the name of the folder with the model files on the server. Upper and lower case count as the same |
| `algorithm`       | Required, at most 100 characters                                                                                                                                          |
| `trainingDataset` | Optional, at most 2000 characters                                                                                                                                         |
| `trainedAt`       | Optional                                                                                                                                                                  |
| `maeJd`           | Optional, 0 or more: the average error of the bill in the model's test                                                                                                    |

The model files are not uploaded here; they are installed with the API. Registering only saves the information.

---

## 16. Errors

### 16.1 Shapes

**A. Field validation (400):** `errors`, one message list per field (field names start with a capital letter):

```json
{
  "title": "One or more validation errors occurred.",
  "status": 400,
  "errors": { "Mobile": ["Mobile must be a Jordanian number, e.g. 0791234567 or +962791234567."] }
}
```

**B. Business / auth errors:** readable `detail`, and a stable `code` for the app to switch on:

```json
{
  "title": "Business rule violated",
  "status": 409,
  "code": "METER_NUMBER_TAKEN",
  "detail": "This meter number is already registered for this company.",
  "instance": "/api/meters"
}
```

> Switch on `code`, not on `detail`: the text of `detail` may be reworded. A few rare errors have no `code`, so always keep a fallback that shows `detail`.

### 16.2 Status codes

| Status | Meaning                                                       | App action                                                 |
| ------ | ------------------------------------------------------------- | ---------------------------------------------------------- |
| 400    | Invalid input / rule broken                                   | `errors` under fields, or `detail` in a snackbar           |
| 401    | Not logged in, token expired or logged out, wrong credentials | Login screen shows `detail`; elsewhere clear token → login |
| 403    | Admin-only endpoint                                           | Hide admin screens for non-admins                          |
| 404    | Not found (or not yours)                                      | Show `detail`, go back                                     |
| 409    | Conflict                                                      | Show `detail`                                              |
| 422    | Valid request but not enough data (comparison, forecast)      | Friendly message                                           |
| 429    | Too many attempts (auth)                                      | "Try again in a minute" (**no body**)                      |
| 500    | Server error                                                  | "Something went wrong"                                     |

> A **401 from a missing/expired token has no body**; only the login 401 has `detail`.

### 16.3 Error codes

All codes are 🟢 LIVE. Codes for "device readings" come from the simulator's endpoint (Section 13A) and the administrators' reading endpoints (8.1, 8.3); the app does not see them.

| `code`                          | Status    | Endpoint                                           | Meaning                                                       |
| ------------------------------- | --------- | -------------------------------------------------- | ------------------------------------------------------------- |
| `CONSENT_REQUIRED`              | 400       | register                                           | Privacy notice not accepted                                   |
| `EMAIL_TAKEN`                   | 409       | register                                           | Email already registered                                      |
| `INVALID_CREDENTIALS`           | 401       | login                                              | Wrong email or password                                       |
| `ACCOUNT_DISABLED`              | 401       | login                                              | Account disabled                                              |
| `INVALID_RESET_CODE`            | 400       | reset-password                                     | Code invalid, expired or used                                 |
| `WRONG_PASSWORD`                | 400       | change-password, delete account                    | Password incorrect                                            |
| `NOT_FOUND`                     | 404       | all                                                | The account or item no longer exists                          |
| `METER_NOT_FOUND`               | 404       | everything under `/api/meters/{meterId}`           | Meter does not exist or is someone else's                     |
| `HOUSEHOLD_PROFILE_NOT_FOUND`   | 404       | household profile                                  | Not filled in yet                                             |
| `INVALID_REFERENCE`             | 400 / 409 | meters, bill calculator, admin tariffs, appliances | Unknown company, governorate, category or reference appliance |
| `METER_NUMBER_TAKEN`            | 409       | meters                                             | Number already registered for that company                    |
| `SUBSIDIZED_METER_EXISTS`       | 409       | edit meter                                         | Second subsidized meter                                       |
| `READING_DECREASED`             | 400       | device readings                                    | Lower than previous, without `isReplacement`                  |
| `READING_IN_FUTURE`             | 400       | device readings                                    | Date/time in the future                                       |
| `READING_DUPLICATE_TIME`        | 409       | device readings                                    | Another kWh already saved at that time                        |
| `METER_NOT_SIMULATED`           | 400       | demo history                                       | Meter is not a demo meter                                     |
| `READING_NOT_FOUND`             | 404       | admin delete reading                               | No such reading on this meter                                 |
| `READING_ABOVE_NEXT`            | 400       | device readings                                    | An older reading is higher than the next one                  |
| `READING_TOO_OLD`               | 400       | device readings                                    | More than 5 years old                                         |
| `READING_MARKS_REPLACEMENT`     | 400       | admin delete reading                               | Delete the readings after it first                            |
| `READINGS_UP_TO_DATE`           | 409       | demo history                                       | Already a reading for today                                   |
| `INVALID_DEVICE_KEY`            | 401       | device readings                                    | Device key missing, wrong or replaced                         |
| `INVALID_DATE_RANGE`            | 400       | readings, consumption                              | `from` is after `to`, or outside 2000–2100                    |
| `NO_ACTIVE_TARIFF`              | 409       | bills                                              | No tariff in force for that month                             |
| `BILL_NOT_FOUND`                | 404       | one bill                                           | Bill does not exist or is someone else's                      |
| `TARIFF_NOT_FOUND`              | 404       | admin tariffs                                      | No such version                                               |
| `TARIFF_NOT_DRAFT`              | 409       | admin tariffs                                      | Only drafts can be changed                                    |
| `TARIFF_NOT_TESTED`             | 409       | activate                                           | No test cases sent                                            |
| `TARIFF_TEST_FAILED`            | 409       | activate                                           | A check failed; still a draft                                 |
| `TARIFF_OVERLAP`                | 409       | activate                                           | A published version starts on the same day or later           |
| `NOT_ENOUGH_DATA`               | 422       | comparison, forecast                               | Not enough readings for an answer                             |
| `MODEL_NOT_FOUND`               | 404       | admin models                                       | Unknown model version                                         |
| `MODEL_NAME_TAKEN`              | 409       | admin models                                       | A version with this name exists                               |
| `MODEL_FILES_INVALID`           | 409       | admin models, activate                             | The model files are missing on the server or damaged          |
| `RULE_NOT_FOUND`                | 404       | alert rules                                        | Rule does not exist or is someone else's                      |
| `RULE_EXISTS`                   | 409       | alert rules                                        | Meter already has a rule of that type                         |
| `INVALID_THRESHOLD`             | 400       | alert rules                                        | The limit is missing or 0                                     |
| `NOTIFICATION_NOT_FOUND`        | 404       | notifications                                      | Notification does not exist or is someone else's              |
| `APPLIANCE_NOT_FOUND`           | 404       | appliances                                         | Appliance does not exist or is someone else's                 |
| `APPLIANCE_REFERENCE_NOT_FOUND` | 404       | admin appliance references                         | No such reference                                             |
| `APPLIANCE_REFERENCE_EXISTS`    | 409       | admin appliance references                         | Same type, brand and model already exist                      |

---

## 17. Dart models

Plain Dart, no code generation. Helpers first:

```dart
double _d(dynamic v) => (v as num).toDouble();
double? _dn(dynamic v) => v == null ? null : (v as num).toDouble();
int _i(dynamic v) => (v as num).toInt();
DateTime _t(dynamic v) => DateTime.parse(v as String);
List<T> _list<T>(dynamic v, T Function(Map<String, dynamic>) f) =>
    (v as List).map((e) => f(e as Map<String, dynamic>)).toList();
```

### 17.1 Accounts 🟢

```dart
class UserProfile {
  final int userId;
  final String fullName, email, mobile, language, role;
  final DateTime consentAt;
  UserProfile({required this.userId, required this.fullName, required this.email,
      required this.mobile, required this.language, required this.role, required this.consentAt});
  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
      userId: _i(j['userId']), fullName: j['fullName'], email: j['email'], mobile: j['mobile'],
      language: j['language'], role: j['role'], consentAt: _t(j['consentAt']));
  bool get isAdmin => role == 'ADMIN';
}

class AuthResponse {
  final String accessToken;
  final DateTime expiresAt;
  final UserProfile user;
  AuthResponse(this.accessToken, this.expiresAt, this.user);
  factory AuthResponse.fromJson(Map<String, dynamic> j) =>
      AuthResponse(j['accessToken'], _t(j['expiresAt']), UserProfile.fromJson(j['user']));
}
```

### 17.2 Common

```dart
class Paged<T> {
  final List<T> items;
  final int page, pageSize, totalCount;
  Paged(this.items, this.page, this.pageSize, this.totalCount);
  factory Paged.fromJson(Map<String, dynamic> j, T Function(Map<String, dynamic>) f) =>
      Paged(_list(j['items'], f), _i(j['page']), _i(j['pageSize']), _i(j['totalCount']));
  bool get hasMore => page * pageSize < totalCount;
}

class Lookup {           // governorates, companies, categories
  final String code;     // govCode, company code, categoryCode
  final String nameEn, nameAr;
  final int? id;         // companyId only
  Lookup(this.code, this.nameEn, this.nameAr, [this.id]);
  String name(String lang) => lang == 'ar' ? nameAr : nameEn;
}
```

### 17.3 Meters 🟢

```dart
class Meter {
  final int meterId;
  final String meterNumber, categoryCode;
  final String? nickname;
  final int companyId; final String companyCode, companyName;
  final String govCode, govNameEn, govNameAr;
  final bool isSimulated, hasHouseholdProfile;
  final double? lastReadingKwh;
  final DateTime? lastReadingAt;
  final String deviceStatus;    // NOT_CONNECTED, WAITING, ONLINE, OFFLINE

  Meter({required this.meterId, required this.meterNumber, required this.categoryCode, this.nickname,
      required this.companyId, required this.companyCode, required this.companyName,
      required this.govCode, required this.govNameEn, required this.govNameAr,
      required this.isSimulated, required this.hasHouseholdProfile, this.lastReadingKwh, this.lastReadingAt,
      required this.deviceStatus});

  factory Meter.fromJson(Map<String, dynamic> j) {
    final c = j['company'], g = j['governorate'], r = j['lastReading'];
    return Meter(
      meterId: _i(j['meterId']), meterNumber: j['meterNumber'], categoryCode: j['categoryCode'],
      nickname: j['nickname'],
      companyId: _i(c['companyId']), companyCode: c['code'], companyName: c['name'],
      govCode: g['govCode'], govNameEn: g['nameEn'], govNameAr: g['nameAr'],
      isSimulated: j['isSimulated'], hasHouseholdProfile: j['hasHouseholdProfile'],
      lastReadingKwh: r == null ? null : _d(r['readingKwh']),
      lastReadingAt: r == null ? null : _t(r['readingAt']),
      deviceStatus: j['deviceStatus'],
    );
  }
}

class MeterCreated {           // response of POST /api/meters
  final Meter meter;
  final bool categoryAdjusted; // true → show the notice (FR-07)
  final String? notice;
  MeterCreated(this.meter, this.categoryAdjusted, this.notice);
  factory MeterCreated.fromJson(Map<String, dynamic> j) =>
      MeterCreated(Meter.fromJson(j['meter']), j['categoryAdjusted'], j['notice']);
}

class HouseholdProfile {       // same shape for GET and PUT
  final int? occupants;
  final double? areaM2;
  final bool? hasAc;
  final String? waterHeaterType, heatingType;
  HouseholdProfile({this.occupants, this.areaM2, this.hasAc, this.waterHeaterType, this.heatingType});
  factory HouseholdProfile.fromJson(Map<String, dynamic> j) => HouseholdProfile(
      occupants: j['occupants'] == null ? null : _i(j['occupants']), areaM2: _dn(j['areaM2']),
      hasAc: j['hasAc'], waterHeaterType: j['waterHeaterType'], heatingType: j['heatingType']);
  Map<String, dynamic> toJson() => {'occupants': occupants, 'areaM2': areaM2, 'hasAc': hasAc,
      'waterHeaterType': waterHeaterType, 'heatingType': heatingType};
}
```

### 17.4 Bills and forecast 🟢

```dart
class BillLine {
  final int tierNo; final double fromKwh; final double? toKwh;
  final double kwh, rateFils, amountJd;
  BillLine(this.tierNo, this.fromKwh, this.toKwh, this.kwh, this.rateFils, this.amountJd);
  factory BillLine.fromJson(Map<String, dynamic> j) => BillLine(_i(j['tierNo']), _d(j['fromKwh']),
      _dn(j['toKwh']), _d(j['kwh']), _d(j['rateFils']), _d(j['amountJd']));
}

class NextTier {
  final int currentTierNo, nextTierNo; final double startsAfterKwh, remainingKwh, nextRateFils;
  NextTier(this.currentTierNo, this.nextTierNo, this.startsAfterKwh, this.remainingKwh, this.nextRateFils);
  factory NextTier.fromJson(Map<String, dynamic> j) => NextTier(_i(j['currentTierNo']),
      _i(j['nextTierNo']), _d(j['startsAfterKwh']), _d(j['remainingKwh']), _d(j['nextRateFils']));
}

class BillEstimate {
  final int? billId, meterId;
  final DateTime periodStart, periodEnd;
  final String categoryCode, tariffName, disclaimer;
  final double totalKwh, energyJd, deductionJd, otherChargesJd, totalJd;
  final bool ceilingApplied, isProjection;
  final List<BillLine> lines;
  final NextTier? nextTier;

  BillEstimate({this.billId, this.meterId, required this.periodStart, required this.periodEnd,
      required this.categoryCode, required this.tariffName, required this.disclaimer,
      required this.totalKwh, required this.energyJd, required this.deductionJd,
      required this.otherChargesJd, required this.totalJd, required this.ceilingApplied,
      required this.isProjection, required this.lines, this.nextTier});

  factory BillEstimate.fromJson(Map<String, dynamic> j) => BillEstimate(
        billId: j['billId'] == null ? null : _i(j['billId']),
        meterId: j['meterId'] == null ? null : _i(j['meterId']),
        periodStart: _t(j['periodStart']), periodEnd: _t(j['periodEnd']),
        categoryCode: j['categoryCode'], tariffName: j['tariff']['name'], disclaimer: j['disclaimer'],
        totalKwh: _d(j['totalKwh']), energyJd: _d(j['energyJd']), deductionJd: _d(j['deductionJd']),
        otherChargesJd: _d(j['otherChargesJd']), totalJd: _d(j['totalJd']),
        ceilingApplied: j['ceiling']['applied'], isProjection: j['isProjection'],
        lines: _list(j['lines'], BillLine.fromJson),
        nextTier: j['nextTier'] == null ? null : NextTier.fromJson(j['nextTier']),
      );
}

class BillListItem {
  final int billId; final DateTime periodStart; final double totalKwh, totalJd; final bool isComplete;
  BillListItem(this.billId, this.periodStart, this.totalKwh, this.totalJd, this.isComplete);
  factory BillListItem.fromJson(Map<String, dynamic> j) => BillListItem(_i(j['billId']),
      _t(j['periodStart']), _d(j['totalKwh']), _d(j['totalJd']), j['isComplete']);
}

class ForecastPoint {
  final double kwh, jd; final int tierNo;
  ForecastPoint(this.kwh, this.jd, this.tierNo);
  factory ForecastPoint.fromJson(Map<String, dynamic> j) => ForecastPoint(_d(j['kwh']), _d(j['jd']), _i(j['tierNo']));
}

class Forecast {
  final DateTime asOf; final double monthToDateKwh;
  final ForecastPoint predicted, low, high;
  final String method, disclaimer; final String? modelName, confidenceNote;
  Forecast(this.asOf, this.monthToDateKwh, this.predicted, this.low, this.high, this.method,
      this.disclaimer, this.modelName, this.confidenceNote);
  factory Forecast.fromJson(Map<String, dynamic> j) => Forecast(_t(j['asOf']), _d(j['monthToDateKwh']),
      ForecastPoint.fromJson(j['predicted']), ForecastPoint.fromJson(j['low']), ForecastPoint.fromJson(j['high']),
      j['method'], j['disclaimer'], j['model']?['name'], j['confidenceNote']);
}
```

### 17.5 Readings and consumption 🟢

```dart
class DailyKwh {
  final DateTime day; final double kwh; final bool isInterpolated;
  DailyKwh(this.day, this.kwh, this.isInterpolated);
  factory DailyKwh.fromJson(Map<String, dynamic> j) => DailyKwh(_t(j['day']), _d(j['kwh']), j['isInterpolated']);
}

class MonthlyKwh {
  final String month; final double kwh; final int days; final bool isComplete;
  MonthlyKwh(this.month, this.kwh, this.days, this.isComplete);
  factory MonthlyKwh.fromJson(Map<String, dynamic> j) =>
      MonthlyKwh(j['month'], _d(j['kwh']), _i(j['days']), j['isComplete']);
}

class Reading {
  final int readingId; final double readingKwh; final DateTime readingAt;
  final String source; final bool isReplacement;
  Reading(this.readingId, this.readingKwh, this.readingAt, this.source, this.isReplacement);
  factory Reading.fromJson(Map<String, dynamic> j) => Reading(_i(j['readingId']), _d(j['readingKwh']),
      _t(j['readingAt']).toLocal(), j['source'], j['isReplacement']);
}

```

### 17.5A Meter simulator connection 🟢

```dart
class DeviceStatus {
  final String status;                  // NOT_CONNECTED, WAITING, ONLINE, OFFLINE
  final DateTime? keyCreatedAt, lastReadingAt; final String? keyHint;
  DeviceStatus(this.status, this.keyCreatedAt, this.keyHint, this.lastReadingAt);
  factory DeviceStatus.fromJson(Map<String, dynamic> j) => DeviceStatus(j['status'],
      j['keyCreatedAt'] == null ? null : _t(j['keyCreatedAt']).toLocal(), j['keyHint'],
      j['lastReadingAt'] == null ? null : _t(j['lastReadingAt']).toLocal());
}

class DeviceKey {                       // shown once, never stored by the app
  final int meterId; final String deviceKey; final DateTime keyCreatedAt;
  DeviceKey(this.meterId, this.deviceKey, this.keyCreatedAt);
  factory DeviceKey.fromJson(Map<String, dynamic> j) =>
      DeviceKey(_i(j['meterId']), j['deviceKey'], _t(j['keyCreatedAt']).toLocal());
}
```

### 17.6 Charts and comparison 🟢

```dart
class ChartPoint {
  final String label; final DateTime periodStart; final double? kwh, costJd; final bool isPartial;
  ChartPoint(this.label, this.periodStart, this.kwh, this.costJd, this.isPartial);
  factory ChartPoint.fromJson(Map<String, dynamic> j) => ChartPoint(j['label'], _t(j['periodStart']),
      _dn(j['kwh']), _dn(j['costJd']), j['isPartial']);
}

class Chart {
  final String granularity; final DateTime from, to; final List<ChartPoint> points;
  final double totalKwh; final double? averageKwh;
  Chart(this.granularity, this.from, this.to, this.points, this.totalKwh, this.averageKwh);
  factory Chart.fromJson(Map<String, dynamic> j) => Chart(j['granularity'], _t(j['from']), _t(j['to']),
      _list(j['points'], ChartPoint.fromJson), _d(j['totalKwh']), _dn(j['averageKwh']));
}

class ComparisonPeriod {
  final String label; final DateTime from, to; final double kwh, averageDailyKwh;
  final double? costJd; final bool isComplete;
  ComparisonPeriod(this.label, this.from, this.to, this.kwh, this.costJd, this.averageDailyKwh, this.isComplete);
  factory ComparisonPeriod.fromJson(Map<String, dynamic> j) => ComparisonPeriod(j['label'], _t(j['from']),
      _t(j['to']), _d(j['kwh']), _dn(j['costJd']), _d(j['averageDailyKwh']), j['isComplete']);
}

class Comparison {
  final ComparisonPeriod periodA, periodB; final double differenceKwh; final double? differencePercent;
  final String trend;
  Comparison(this.periodA, this.periodB, this.differenceKwh, this.differencePercent, this.trend);
  factory Comparison.fromJson(Map<String, dynamic> j) => Comparison(
      ComparisonPeriod.fromJson(j['periodA']), ComparisonPeriod.fromJson(j['periodB']),
      _d(j['differenceKwh']), _dn(j['differencePercent']), j['trend']);
}
```

### 17.7 Alerts and notifications 🟢

```dart
class AlertRule {
  final int ruleId, meterId; final String ruleType; final double thresholdValue; final bool isActive;
  AlertRule(this.ruleId, this.meterId, this.ruleType, this.thresholdValue, this.isActive);
  factory AlertRule.fromJson(Map<String, dynamic> j) =>
      AlertRule(_i(j['ruleId']), _i(j['meterId']), j['ruleType'], _d(j['thresholdValue']), j['isActive']);
  Map<String, dynamic> toJson() => {'ruleType': ruleType, 'thresholdValue': thresholdValue, 'isActive': isActive};
}

class AlertItem {
  final int alertId, ruleId, meterId; final String alertType, message;
  final double observedValue; final double? expectedValue; final DateTime triggeredAt;
  AlertItem(this.alertId, this.ruleId, this.meterId, this.alertType, this.message,
      this.observedValue, this.expectedValue, this.triggeredAt);
  factory AlertItem.fromJson(Map<String, dynamic> j) => AlertItem(_i(j['alertId']), _i(j['ruleId']),
      _i(j['meterId']), j['alertType'], j['message'], _d(j['observedValue']), _dn(j['expectedValue']),
      _t(j['triggeredAt']).toLocal());
}

class AppNotification {
  final int notificationId, alertId, meterId; final String alertType, title, body;
  final String? meterNickname; final bool isRead; final DateTime createdAt;
  AppNotification(this.notificationId, this.alertId, this.meterId, this.alertType, this.title,
      this.body, this.meterNickname, this.isRead, this.createdAt);
  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(_i(j['notificationId']),
      _i(j['alertId']), _i(j['meterId']), j['alertType'], j['title'], j['body'], j['meterNickname'], j['isRead'],
      _t(j['createdAt']).toLocal());
}
```

### 17.7A Appliances 🟢

```dart
class ApplianceReference {
  final int refId; final String applianceType; final String? brand, model; final double ratedPowerW;
  ApplianceReference(this.refId, this.applianceType, this.brand, this.model, this.ratedPowerW);
  factory ApplianceReference.fromJson(Map<String, dynamic> j) => ApplianceReference(_i(j['refId']),
      j['applianceType'] ?? '', j['brand'], j['model'], _d(j['ratedPowerW']));  // no type inside an Appliance
}

class Appliance {
  final int applianceId, meterId; final String applianceType; final double ratedPowerW, hoursPerDay;
  final ApplianceReference? reference; final double estimatedDailyKwh, estimatedMonthlyKwh;
  final double? shareOfMonthPercent, differencePercent; final String? comparisonStatus;
  Appliance(this.applianceId, this.meterId, this.applianceType, this.ratedPowerW, this.hoursPerDay, this.reference,
      this.estimatedDailyKwh, this.estimatedMonthlyKwh, this.shareOfMonthPercent, this.differencePercent, this.comparisonStatus);
  factory Appliance.fromJson(Map<String, dynamic> j) {
    final r = j['reference'], c = j['comparison'];
    return Appliance(_i(j['applianceId']), _i(j['meterId']), j['applianceType'], _d(j['ratedPowerW']), _d(j['hoursPerDay']),
        r == null ? null : ApplianceReference.fromJson(r), _d(j['estimatedDailyKwh']), _d(j['estimatedMonthlyKwh']),
        _dn(j['shareOfMonthPercent']), c == null ? null : _d(c['differencePercent']), c?['status']);
  }
}
```

### 17.7B Home dashboard 🟢

```dart
class Dashboard {
  final int meterId; final String? nickname; final String categoryCode;
  final double? todayKwh; final double monthKwh; final double? monthJd; final int monthDays;
  final NextTier? nextTier; final double? predictedKwh, predictedJd, lowJd, highJd; final String? method;
  final String? lastMonth; final double? lastMonthKwh, lastMonthJd; final bool lastMonthComplete;
  final DateTime? lastReadingAt; final int unreadNotifications; final String deviceStatus, disclaimer;
  Dashboard(this.meterId, this.nickname, this.categoryCode, this.todayKwh, this.monthKwh, this.monthJd, this.monthDays,
      this.nextTier, this.predictedKwh, this.predictedJd, this.lowJd, this.highJd, this.method, this.lastMonth,
      this.lastMonthKwh, this.lastMonthJd, this.lastMonthComplete, this.lastReadingAt, this.unreadNotifications, this.deviceStatus,
      this.disclaimer);
  factory Dashboard.fromJson(Map<String, dynamic> j) {
    final m = j['meter'], t = j['monthToDate'], f = j['forecast'], l = j['lastMonth'];
    return Dashboard(_i(m['meterId']), m['nickname'], m['categoryCode'], _dn(j['today']['kwh']), _d(t['kwh']), _dn(t['jd']),
        _i(t['days']), j['nextTier'] == null ? null : NextTier.fromJson(j['nextTier']),
        _dn(f?['predictedKwh']), _dn(f?['predictedJd']), _dn(f?['lowJd']), _dn(f?['highJd']), f?['method'],
        l?['month'], _dn(l?['kwh']), _dn(l?['jd']), l?['isComplete'] ?? false,
        j['lastReadingAt'] == null ? null : _t(j['lastReadingAt']).toLocal(), _i(j['unreadNotifications']), j['deviceStatus'],
        j['disclaimer']);
  }
}
```

### 17.8 Errors

```dart
class ApiError implements Exception {
  final int status;
  final String message;
  final String? code;                          // e.g. METER_NUMBER_TAKEN
  final Map<String, List<String>> fieldErrors; // keys like "Mobile"
  ApiError(this.status, this.message, {this.code, this.fieldErrors = const {}});

  factory ApiError.fromResponse(int status, dynamic body) {
    if (body is Map<String, dynamic>) {
      final errors = <String, List<String>>{};
      final raw = body['errors'];
      if (raw is Map<String, dynamic>) raw.forEach((k, v) => errors[k] = List<String>.from(v));
      return ApiError(status, (body['detail'] ?? body['title'] ?? 'Request failed') as String,
          code: body['code'] as String?, fieldErrors: errors);
    }
    return ApiError(status, switch (status) {
      401 => 'Please log in again.',
      429 => 'Too many attempts, try again in a minute.',
      _ => 'Something went wrong, try again.',
    });
  }
}
```

---

## 18. Example client (Dio)

```dart
import 'package:dio/dio.dart';

class VoltSightApi {
  VoltSightApi(String baseUrl, this._readToken, {this.onUnauthorized})
      : _dio = Dio(BaseOptions(baseUrl: baseUrl, contentType: 'application/json')) {
    _dio.interceptors.add(InterceptorsWrapper(onRequest: (o, h) async {
      final token = await _readToken();
      if (token != null) o.headers['Authorization'] = 'Bearer $token';
      h.next(o);
    }));
  }

  final Dio _dio;
  final Future<String?> Function() _readToken;
  final void Function()? onUnauthorized;

  Future<T> _call<T>(Future<Response> Function() send, [T Function(dynamic)? parse]) async {
    try {
      final r = await send();
      return parse == null ? null as T : parse(r.data);
    } on DioException catch (e) {
      final r = e.response;
      if (r == null) throw ApiError(0, 'Cannot reach the server.');
      final err = ApiError.fromResponse(r.statusCode ?? 0, r.data);
      if (err.status == 401 && !e.requestOptions.path.endsWith('/auth/login')) onUnauthorized?.call();
      throw err;
    }
  }

  // ── Accounts (LIVE) ──
  Future<AuthResponse> login(String email, String password) => _call(
      () => _dio.post('/api/auth/login', data: {'email': email, 'password': password}),
      (d) => AuthResponse.fromJson(d));
  Future<void> logout() => _call(() => _dio.post('/api/auth/logout'));
  Future<UserProfile> me() => _call(() => _dio.get('/api/users/me'), (d) => UserProfile.fromJson(d));
  Future<void> deleteAccount(String password) =>
      _call(() => _dio.delete('/api/users/me', data: {'password': password}));

  // ── Meters (LIVE) ──
  Future<List<Meter>> meters() => _call(() => _dio.get('/api/meters'), (d) => _list(d, Meter.fromJson));
  Future<MeterCreated> addMeter(Map<String, dynamic> body) =>
      _call(() => _dio.post('/api/meters', data: body), (d) => MeterCreated.fromJson(d));
  Future<Meter> editMeter(int meterId, Map<String, dynamic> body) =>
      _call(() => _dio.put('/api/meters/$meterId', data: body), (d) => Meter.fromJson(d));
  Future<void> deleteMeter(int meterId) => _call(() => _dio.delete('/api/meters/$meterId'));
  Future<HouseholdProfile> saveHouseholdProfile(int meterId, HouseholdProfile p) =>
      _call(() => _dio.put('/api/meters/$meterId/household-profile', data: p.toJson()),
          (d) => HouseholdProfile.fromJson(d));

  // ── Meter simulator connection (LIVE) ──
  Future<DeviceStatus> deviceStatus(int meterId) =>
      _call(() => _dio.get('/api/meters/$meterId/device'), (d) => DeviceStatus.fromJson(d));
  Future<DeviceKey> createDeviceKey(int meterId) =>
      _call(() => _dio.post('/api/meters/$meterId/device/key'), (d) => DeviceKey.fromJson(d));
  Future<void> disconnectDevice(int meterId) => _call(() => _dio.delete('/api/meters/$meterId/device'));

  // ── Readings (LIVE, read-only in the app) ──
  Future<Paged<Reading>> readings(int meterId, {int page = 1}) =>
      _call(() => _dio.get('/api/meters/$meterId/readings', queryParameters: {'page': page}),
          (d) => Paged.fromJson(d, Reading.fromJson));
  Future<void> simulate(int meterId, int days, String profile) => _call(() => _dio.post(
      '/api/meters/$meterId/readings/simulate', data: {'days': days, 'profile': profile}));
  Future<List<DailyKwh>> daily(int meterId) =>
      _call(() => _dio.get('/api/meters/$meterId/consumption/daily'), (d) => _list(d, DailyKwh.fromJson));
  Future<List<MonthlyKwh>> monthly(int meterId, int year) =>
      _call(() => _dio.get('/api/meters/$meterId/consumption/monthly', queryParameters: {'year': year}),
          (d) => _list(d, MonthlyKwh.fromJson));

  // ── Bills (LIVE) ──
  Future<BillEstimate> currentBill(int meterId) =>
      _call(() => _dio.get('/api/meters/$meterId/bill/current'), (d) => BillEstimate.fromJson(d));
  Future<BillEstimate> bill(int billId) =>
      _call(() => _dio.get('/api/bills/$billId'), (d) => BillEstimate.fromJson(d));
  Future<List<BillListItem>> bills(int meterId, int year) =>
      _call(() => _dio.get('/api/meters/$meterId/bills', queryParameters: {'year': year}),
          (d) => _list(d, BillListItem.fromJson));
  Future<BillEstimate> calculateBill(String categoryCode, double kwh) => _call(
      () => _dio.post('/api/bills/calculate', data: {'categoryCode': categoryCode, 'kwh': kwh}),
      (d) => BillEstimate.fromJson(d));

  // ── Charts and comparison (LIVE) ──
  Future<Chart> chart(int meterId, String granularity) =>
      _call(() => _dio.get('/api/meters/$meterId/analytics/chart', queryParameters: {'granularity': granularity}),
          (d) => Chart.fromJson(d));
  Future<Comparison> compare(int meterId, {String preset = 'THIS_MONTH_VS_LAST_MONTH'}) =>
      _call(() => _dio.get('/api/meters/$meterId/analytics/compare', queryParameters: {'preset': preset}),
          (d) => Comparison.fromJson(d));

  // ── Forecast (LIVE) ──
  Future<Forecast> forecast(int meterId) =>
      _call(() => _dio.get('/api/meters/$meterId/forecast'), (d) => Forecast.fromJson(d));

  // ── Alerts and notifications (LIVE) ──
  Future<List<AlertRule>> alertRules(int meterId) =>
      _call(() => _dio.get('/api/meters/$meterId/alert-rules'), (d) => _list(d, AlertRule.fromJson));
  Future<AlertRule> addAlertRule(int meterId, String ruleType, {double? limit}) => _call(
      () => _dio.post('/api/meters/$meterId/alert-rules', data: {'ruleType': ruleType, 'thresholdValue': limit}),
      (d) => AlertRule.fromJson(d));
  Future<AlertRule> editAlertRule(int ruleId, {double? limit, bool isActive = true}) => _call(
      () => _dio.put('/api/alert-rules/$ruleId', data: {'thresholdValue': limit, 'isActive': isActive}),
      (d) => AlertRule.fromJson(d));
  Future<void> deleteAlertRule(int ruleId) => _call(() => _dio.delete('/api/alert-rules/$ruleId'));
  Future<Paged<AlertItem>> alerts({int? meterId, int page = 1}) => _call(
      () => _dio.get('/api/alerts', queryParameters: {'page': page, if (meterId != null) 'meterId': meterId}),
      (d) => Paged.fromJson(d, AlertItem.fromJson));
  Future<Paged<AppNotification>> notifications({bool unreadOnly = false, int page = 1}) => _call(
      () => _dio.get('/api/notifications', queryParameters: {'unreadOnly': unreadOnly, 'page': page}),
      (d) => Paged.fromJson(d, AppNotification.fromJson));
  Future<int> unreadCount() =>
      _call(() => _dio.get('/api/notifications/unread-count'), (d) => _i(d['count']));
  Future<void> markRead(int notificationId) =>
      _call(() => _dio.post('/api/notifications/$notificationId/read'));
  Future<void> markAllRead() => _call(() => _dio.post('/api/notifications/read-all'));
  Future<void> registerDevice(String fcmToken, String platform) =>
      _call(() => _dio.put('/api/devices', data: {'fcmToken': fcmToken, 'platform': platform}));
  Future<void> unregisterDevice(String fcmToken) => _call(() => _dio.delete('/api/devices/$fcmToken'));

  // ── Home dashboard (LIVE) ──
  Future<Dashboard> dashboard(int meterId) =>
      _call(() => _dio.get('/api/meters/$meterId/dashboard'), (d) => Dashboard.fromJson(d));

  // ── Appliances (LIVE) ──
  Future<List<ApplianceReference>> applianceReferences({String? type}) => _call(
      () => _dio.get('/api/lookups/appliance-references', queryParameters: {if (type != null) 'type': type}),
      (d) => _list(d, ApplianceReference.fromJson));
  Future<List<Appliance>> appliances(int meterId) =>
      _call(() => _dio.get('/api/meters/$meterId/appliances'), (d) => _list(d, Appliance.fromJson));
  Future<Appliance> addAppliance(int meterId, String type, double hoursPerDay, {int? refId, double? ratedPowerW}) => _call(
      () => _dio.post('/api/meters/$meterId/appliances', data: {
            'applianceType': type, 'refId': refId, 'ratedPowerW': ratedPowerW, 'hoursPerDay': hoursPerDay}),
      (d) => Appliance.fromJson(d));
  Future<Appliance> editAppliance(int applianceId, String type, double hoursPerDay, {int? refId, double? ratedPowerW}) => _call(
      () => _dio.put('/api/appliances/$applianceId', data: {
            'applianceType': type, 'refId': refId, 'ratedPowerW': ratedPowerW, 'hoursPerDay': hoursPerDay}),
      (d) => Appliance.fromJson(d));
  Future<void> deleteAppliance(int applianceId) => _call(() => _dio.delete('/api/appliances/$applianceId'));
}
```

**Connect the meter simulator (Section 7.8):**

```dart
final key = await api.createDeviceKey(meterId);
await showDeviceKeyDialog(context, key.deviceKey);  // copy button + "shown only once"
// then refresh the status every few seconds until it is ONLINE
final status = await api.deviceStatus(meterId);
```

---

## 19. Client-side validation

```dart
final jordanMobile = RegExp(r'^(\+9627|07)[789]\d{7}$');
final strongPassword = RegExp(r'^(?=.*[A-Za-z])(?=.*\d).+$'); // + length 8–64

String? validateMobile(String v) =>
    jordanMobile.hasMatch(v.trim()) ? null : 'Enter a Jordanian mobile, e.g. 0791234567';
String? validatePassword(String v) =>
    v.length < 8 || v.length > 64 || !strongPassword.hasMatch(v) ? '8–64 characters, with a letter and a digit' : null;
String? validateHours(String v) {
  final x = double.tryParse(v);
  return x == null || x < 0 || x > 24 ? 'Between 0 and 24 hours' : null;
}
```

---

## 20. Changelog

| Version | Date       | Change                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| ------- | ---------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1.0.0   | 2026-12-14 | Accounts & authentication (10 endpoints, LIVE)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           |
| 2.0.0   | 2026-12-14 | Full project contract: 54 DRAFT endpoints for FR-06 to FR-26, error `code` values, dashboard, push devices, Dart models for all features                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| 2.1.0   | 2026-12-15 | FR-06 to FR-08 are LIVE: 3 lookups, 5 meter and 2 household profile endpoints (20 of 64 LIVE). All LIVE endpoints now send `code`. New codes: `NOT_FOUND`, `METER_NOT_FOUND`, `HOUSEHOLD_PROFILE_NOT_FOUND`, `INVALID_REFERENCE`. Removed `description` from categories (not in the database)                                                                                                                                                                                                                                                                                                                                                            |
| 2.2.0   | 2026-12-15 | FR-09 to FR-12 are LIVE: 4 reading and 2 consumption endpoints (26 of 64 LIVE). `billSummary` and `alertsTriggered` come later (Steps 4 and 7). **Send `readingAt` with a time zone**: the sample code now uses `toUtc()`. New codes: `READING_NOT_FOUND`, `READING_ABOVE_NEXT`, `READING_TOO_OLD`, `READING_MARKS_REPLACEMENT`, `READINGS_UP_TO_DATE`, `INVALID_DATE_RANGE`                                                                                                                                                                                                                                                                             |
| 2.3.0   | 2026-12-15 | FR-13 to FR-16 and FR-24 are LIVE: 4 bill and 7 tariff endpoints (37 of 64 LIVE). Adding a reading now returns `billSummary`. Changed from the draft: `calculatedAt` and `lastTest` were removed (not stored in the database), activating a tariff now needs the test cases in its body, and `effectiveFrom` must be the first day of a month. New codes: `BILL_NOT_FOUND`, `TARIFF_NOT_FOUND`, `TARIFF_TEST_FAILED`                                                                                                                                                                                                                                     |
| 2.4.0   | 2026-12-15 | FR-17 and FR-18 are LIVE: chart and comparison (39 of 64 LIVE). Changed from the draft: `points` now contains every period and `kwh` can be `null`; `averageKwh`, `differencePercent` and the cost of a comparison can be `null`; presets compare only complete days; comparison periods have `isComplete`; the comparison can answer **422** `NOT_ENOUGH_DATA`                                                                                                                                                                                                                                                                                          |
| 2.5.0   | 2026-12-15 | FR-19 and FR-26 are LIVE: forecast and model versions (43 of 64 LIVE). Changed from the draft: the range of `DAILY_AVERAGE` is ±40 % of the remaining days instead of ±15 % of the total, because ±15 % was too narrow in tests; `confidenceNote` has another text; the saved forecast is not in the bill history; new codes `MODEL_NOT_FOUND`, `MODEL_NAME_TAKEN`, `MODEL_FILES_INVALID`                                                                                                                                                                                                                                                                |
| 2.6.0   | 2026-12-15 | FR-20 to FR-22 are LIVE: alert rules, alerts, notifications and push devices (54 of 64 LIVE). Adding a reading now returns `alertsTriggered`. Changed from the draft: a budget rule can also give the alert type `BUDGET_FORECAST`; `ABOVE_FORECAST` is compared with the first forecast of the month, from 7 days after it; a changed limit or the next tier may give a new alert in the same month; messages no longer contain the tier number and rate; deleting a wrong reading removes its alerts. New codes: `RULE_NOT_FOUND`, `INVALID_THRESHOLD`, `NOTIFICATION_NOT_FOUND`                                                                       |
| 3.0.0   | 2026-12-18 | **Readings come from the meter simulator, not from the user.** Removed from the app: adding a reading, the "Was the meter replaced?" dialog and deleting a reading (both endpoints ⛔ NOT FOR THE APP, removed later). New DRAFT: device status, device key and disconnect for a meter (7.8, endpoints 65–67), `POST /api/device/readings` for the simulator (13A, endpoint 68), `deviceStatus` in `Meter` and the dashboard, code `INVALID_DEVICE_KEY`. Demo history (8.4) stays for past readings. Dart: removed `ReadingResult`, `BillSummary`, `TriggeredAlert`, `addReading`, `deleteReading`, `validateReading`; added `DeviceStatus`, `DeviceKey` |
| 3.1.0   | 2026-12-18 | Step 8: FR-23, FR-25 and the home dashboard are LIVE (64 of 68 endpoints LIVE; the 4 DRAFT ones are for the meter simulator). Changed from the draft: the dashboard's `lastMonth` has `isComplete`; `today.kwh`, `monthToDate.jd`, `nextTier` and `forecast` can be `null` instead of an error; `deviceStatus` comes with Step 9; `shareOfMonthPercent` is `null` when last month is not complete; a reference must be of the same type as the appliance. New codes: `APPLIANCE_NOT_FOUND`, `APPLIANCE_REFERENCE_NOT_FOUND`, `APPLIANCE_REFERENCE_EXISTS`. Dart: `ApplianceReference`, `Appliance`, `Dashboard`                                          |
| 3.2.0   | 2026-12-19 | Step 9: the meter simulator is LIVE: device status, key and disconnect (65–67), `POST /api/device/readings` (68), `deviceStatus` in the meter and the dashboard. All 68 endpoints LIVE. **Moved:** adding and deleting a reading (22, 24) are now only for administrators, at `/api/admin/meters/{meterId}/readings`; the old user addresses are gone. Changed from the draft: `keyHint` is only the 4 characters (no "…"); a new key starts again as `WAITING`; readings in one request must have increasing times. Dart: `deviceStatus` is no longer nullable and is added to `Dashboard`                                                              |
| 3.2.1   | 2026-12-19 | The meter simulator is built (`backend/VoltsightReadingMeterSimulator`); Section 13A.3 points to it. No change to the API                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
