# VoltSight Backend — Step 1: Accounts & Authentication

| | |
|---|---|
| **Step** | 1 of 8 |
| **Requirements** | FR-01, FR-02, FR-03, FR-04, FR-05, NFR-03, NFR-04, UC-01 |
| **Status** | Done. Builds with 0 warnings; 32/32 service checks and 11/11 live API checks pass. Tested against the real database on 15 December 2026: 23/23. |
| **Date** | 14 December 2026 |
| **Previous step** | [Step 0: Foundation](Step-00-Foundation.md) |

> **Changed since:** Step 2 added an error `code` to these endpoints, so `AuthService`, `UserService`, the exceptions and `ExceptionHandlingMiddleware` differ slightly from the listings below. See [Step 2](Step-02-Meters-Household.md), sections 6 and 12.

---

## Contents

1. What this step delivers
2. Requirements coverage
3. How it fits the architecture
4. Files added and changed
5. Endpoints
6. How each flow works
7. Security design
8. Configuration and secrets
9. Packages
10. Verification
11. How to test it yourself
12. Known limitations
13. **Line-by-line explanation of every file**
14. Next step

---

## 1. What this step delivers

Users can now **register** (with privacy consent), **log in** and receive a token, **log out**, **reset a forgotten password** by email code, **view and edit** their profile and language, **change their password**, and **delete their account and all its data**.

Every endpoint except register, login, forgot-password, reset-password and the health check now **requires a valid login token**.

---

## 2. Requirements coverage

| Req. | Text (from the report) | How it is met | Where |
|---|---|---|---|
| FR-01 | Register with name, email, mobile and password | `POST /api/auth/register`; validated input; email normalized; duplicate → 409 | `RegisterRequest`, `AuthService.RegisterAsync` |
| FR-02 | Accept the privacy notice before the account is created | `acceptPrivacyNotice` must be `true` or 400 and no account; `consent_at` saved | `AuthService.RegisterAsync` |
| FR-03 | Log in, log out and reset password | `login` → JWT; `logout` → token revoked; `forgot-password` + `reset-password` with a single-use 30-min code | `AuthService`, `JwtTokenService`, `InMemoryRevokedTokenStore` |
| FR-04 | Edit profile and language (Arabic / English) | `GET`/`PUT /api/users/me`; language `ar`/`en` | `UserService.UpdateProfileAsync` |
| FR-05 | Delete the account and all its data | `DELETE /api/users/me` with password; database `ON DELETE CASCADE` removes all user data | `UserService.DeleteAccountAsync` |
| NFR-03 | Passwords are hashed; all traffic uses HTTPS | BCrypt (cost 12); HTTPS redirect; HSTS in production | `BcryptPasswordHasher`, `Program.cs` |
| NFR-04 | Follows the Personal Data Protection Law (consent, deletion) | Consent required and time-stamped; full deletion; profile never exposes the hash | FR-02 + FR-05 |
| UC-01 | Register Account (main + alternative flows) | Email used → 409; consent refused → no account | `AuthService.RegisterAsync` |

---

## 3. How it fits the architecture

Same rule as Step 0: **Core defines the interfaces, Infra implements them, the API only talks to interfaces.**

| Core interface (`VoltsightCore/Services/`) | Infra implementation (`voltsigtInfra/Services/`) | Lifetime | Why that lifetime |
|---|---|---|---|
| `IPasswordHasher` | `BcryptPasswordHasher` | Singleton | No state |
| `ITokenService` | `JwtTokenService` | Singleton | Settings never change at runtime |
| `IRevokedTokenStore` | `InMemoryRevokedTokenStore` | Singleton | The list must be shared by all requests |
| `IEmailSender` | `LogEmailSender` | Singleton | No state |
| `ICurrentUserService` | `CurrentUserService` | Scoped | Each request has its own user |
| `IAuthService` | `AuthService` | Scoped | Uses scoped repository + unit of work |
| `IUserService` (extended) | `UserService` (extended) | Scoped | Same |

```
POST /api/auth/login
  → AuthController                      (API)       depends on IAuthService
  → IAuthService ⇢ AuthService          (Core ⇢ Infra)
      → IUserRepository ⇢ UserRepository → EF Core → PostgreSQL (app_user)
      → IPasswordHasher ⇢ BcryptPasswordHasher
      → ITokenService   ⇢ JwtTokenService
  ← 200 { accessToken, expiresAt, user }

GET /api/users/me   (Authorization: Bearer <token>)
  → JwtBearer middleware: signature, issuer, audience, expiry, not revoked
  → UsersController → ICurrentUserService.UserId (from the token)
  → IUserService ⇢ UserService → IUserRepository → PostgreSQL
  ← 200 profile
```

---

## 4. Files added and changed

### Added (30 files)

| Layer | Folder | Files |
|---|---|---|
| Core | `Exceptions/` | `UnauthorizedException.cs` |
| Core | `Validation/` *(new folder)* | `ValidationPatterns.cs` |
| Core | `DTOs/Auth/` *(new folder)* | `RegisterRequest.cs`, `LoginRequest.cs`, `AuthResponse.cs`, `AccessToken.cs`, `PasswordResetTokenData.cs`, `ForgotPasswordRequest.cs`, `ResetPasswordRequest.cs` |
| Core | `DTOs/Users/` *(new folder)* | `UserProfileResponse.cs`, `UpdateProfileRequest.cs`, `ChangePasswordRequest.cs`, `DeleteAccountRequest.cs` |
| Core | `Services/` | `IPasswordHasher.cs`, `ITokenService.cs`, `IRevokedTokenStore.cs`, `ICurrentUserService.cs`, `IEmailSender.cs`, `IAuthService.cs` |
| Infra | `Settings/` *(new folder)* | `JwtSettings.cs` |
| Infra | `Mappings/` *(new folder)* | `UserMappings.cs` |
| Infra | `Services/` | `BcryptPasswordHasher.cs`, `JwtTokenService.cs`, `InMemoryRevokedTokenStore.cs`, `CurrentUserService.cs`, `LogEmailSender.cs`, `AuthService.cs` |
| API | `Extensions/` *(new folder)* | `AuthenticationExtensions.cs`, `RateLimitingExtensions.cs`, `OpenApiExtensions.cs` |
| API | `Controllers/` | `AuthController.cs`, `UsersController.cs` |

### Changed (9 files)

| File | Change |
|---|---|
| `VoltsightCore/Services/IUserService.cs` | +4 methods (profile, update, change password, delete) |
| `voltsigtInfra/Services/UserService.cs` | Implements the 4 methods |
| `voltsigtInfra/DependencyInjection.cs` | + `AddAuthServices()` |
| `voltsigtInfra/voltsightInfra.csproj` | + ASP.NET framework reference, BCrypt, JWT, patched cryptography package |
| `voltsight/voltsight.csproj` | + JwtBearer package |
| `voltsight/Program.cs` | Authentication, authorization, rate limiting, HSTS, Bearer in OpenAPI |
| `voltsight/appsettings.json` | + `Jwt` section |
| `voltsight/Controllers/HealthController.cs` | + `[AllowAnonymous]` |
| `voltsight/Middleware/ExceptionHandlingMiddleware.cs` | + `UnauthorizedException` → 401 |

### Updated folder tree (Step 1 parts)

```
VoltsightCore/
├── DTOs/
│   ├── Auth/      RegisterRequest, LoginRequest, AuthResponse, AccessToken,
│   │              PasswordResetTokenData, ForgotPasswordRequest, ResetPasswordRequest
│   └── Users/     UserProfileResponse, UpdateProfileRequest, ChangePasswordRequest, DeleteAccountRequest
├── Exceptions/    + UnauthorizedException
├── Services/      + IPasswordHasher, ITokenService, IRevokedTokenStore,
│                    ICurrentUserService, IEmailSender, IAuthService, IUserService (extended)
└── Validation/    ValidationPatterns

voltsigtInfra/
├── Mappings/      UserMappings
├── Services/      + BcryptPasswordHasher, JwtTokenService, InMemoryRevokedTokenStore,
│                    CurrentUserService, LogEmailSender, AuthService, UserService (extended)
├── Settings/      JwtSettings
└── DependencyInjection.cs  (+ AddAuthServices)

voltsight/
├── Controllers/   + AuthController, UsersController
└── Extensions/    AuthenticationExtensions, RateLimitingExtensions, OpenApiExtensions
```

---

## 5. Endpoints

| Method | URL | Login? | Body | Success | Errors |
|---|---|---|---|---|---|
| POST | `/api/auth/register` | No | `RegisterRequest` | **201** `AuthResponse` | 400 invalid / no consent, 409 email used, 429 |
| POST | `/api/auth/login` | No | `LoginRequest` | **200** `AuthResponse` | 400 invalid, 401 wrong credentials / disabled, 429 |
| POST | `/api/auth/logout` | **Yes** | — | **204** | 401 |
| POST | `/api/auth/forgot-password` | No | `ForgotPasswordRequest` | **202** (always) | 400 invalid, 429 |
| POST | `/api/auth/reset-password` | No | `ResetPasswordRequest` | **204** | 400 invalid / expired / used code, 429 |
| GET | `/api/users/me` | **Yes** | — | **200** `UserProfileResponse` | 401, 404 |
| PUT | `/api/users/me` | **Yes** | `UpdateProfileRequest` | **200** `UserProfileResponse` | 400, 401 |
| POST | `/api/users/me/change-password` | **Yes** | `ChangePasswordRequest` | **204** | 400 wrong current password, 401 |
| DELETE | `/api/users/me` | **Yes** | `DeleteAccountRequest` | **204** | 400 wrong password, 401 |
| GET | `/api/health/db` | No | — | 200 | 500 |

### Example: register

```http
POST /api/auth/register
Content-Type: application/json

{
  "fullName": "Yamen Albashaireh",
  "email": "yamen@example.com",
  "mobile": "0791234567",
  "password": "secret123",
  "language": "ar",
  "acceptPrivacyNotice": true
}
```

```json
201 Created
Location: /api/users/me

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

### Example: validation error (automatic)

```json
400 Bad Request
{
  "title": "One or more validation errors occurred.",
  "status": 400,
  "errors": {
    "Mobile": ["Mobile must be a Jordanian number, e.g. 0791234567 or +962791234567."],
    "Password": ["Password must contain at least one letter and one digit."]
  }
}
```

### Example: business rule error

```json
400 Bad Request
{ "title": "Business rule violated", "status": 400,
  "detail": "You must accept the privacy notice to create an account.",
  "instance": "/api/auth/register" }
```

### Input rules

| Field | Rule |
|---|---|
| `fullName` | Required, 2–150 characters |
| `email` | Required, valid email, ≤ 255; stored trimmed and lower-case |
| `mobile` | Jordanian: `07[789]XXXXXXX` or `+9627[789]XXXXXXX` |
| `password` | 8–64 characters, at least one letter and one digit |
| `language` | `ar` or `en` (default `ar`) |
| `acceptPrivacyNotice` | Must be `true` |

---

## 6. How each flow works

### 6.1 Register (FR-01, FR-02, UC-01)

```
Client ──POST register──▶ [ApiController] validation ──fail──▶ 400 (errors per field)
                               │ ok
                               ▼
                  AuthService.RegisterAsync
                  1. acceptPrivacyNotice? ─no─▶ BusinessRuleException ─▶ 400, nothing saved
                  2. email = trim + lower-case
                  3. email exists? ─yes─▶ ConflictException ─▶ 409
                  4. hash = BCrypt(password, cost 12)
                  5. new AppUser { role = USER, consent_at = now }
                  6. INSERT app_user ; COMMIT
                  7. token = JWT(sub, email, name, role, jti; 60 min)
                               ▼
                         201 { token, expiresAt, profile }
```

### 6.2 Login (FR-03)

```
1. user = SELECT … WHERE email = lower(trim(input))
2. ok = BCrypt.Verify(password, user?.hash ?? DummyHash)     ← same time either way
3. user missing OR !ok  → 401 "Invalid email or password."   ← same message either way
4. !user.is_active      → 401 "This account is disabled."
5. 200 { new token, expiresAt, profile }
```

### 6.3 Every authenticated request

```
Authorization: Bearer eyJ...
  1. signature valid with our key?           no → 401
  2. issuer = voltsight-api?                 no → 401
  3. audience = voltsight-app?               no → 401   (blocks reset codes)
  4. not expired (±30 s)?                    no → 401
  5. algorithm = HS256?                      no → 401
  6. jti not on the revoked list?            no → 401   (logged out)
  → HttpContext.User = claims → ICurrentUserService.UserId
```

### 6.4 Logout (FR-03)

```
POST /api/auth/logout with token T
  → revoked[T.jti] = T.exp
  → 204
Any later request with T → step 6 above fails → 401
```

### 6.5 Forgot / reset password (FR-03)

```
forgot-password(email)
  user active? ── no ──▶ do nothing
     │ yes
  code = JWT(sub = user id, purpose = password_reset,
             pws = SHA256(current hash)[0..16],
             aud = voltsight-app-password-reset, 30 min)
  email the code (development: printed in the API console)
  ──▶ 202 in every case

reset-password(code, newPassword)
  1. signature, issuer, reset-audience, expiry, purpose OK?   no → 400
  2. user exists and active?                                   no → 400
  3. SHA256(user's CURRENT hash)[0..16] == pws in code?        no → 400   (already used)
  4. hash = BCrypt(newPassword); UPDATE app_user
  ──▶ 204   (the code is now dead, because the hash changed)
```

### 6.6 Delete account (FR-05, NFR-04)

```
DELETE /api/users/me { password }
  1. load user (id from token)            missing → 404
  2. BCrypt.Verify(password)              wrong   → 400
  3. DELETE FROM app_user WHERE user_id = …
       └─ PostgreSQL ON DELETE CASCADE removes, in the same statement:
          meter → household_profile, reading, daily_consumption,
                  bill_estimate → bill_line, alert_rule → alert → notification,
                  appliance
          notification (by user_id)
  4. revoke the current token
  ──▶ 204
```

---

## 7. Security design

| Threat | Protection |
|---|---|
| Database leak exposes passwords | Only BCrypt hashes stored (random salt, cost 12); hash never returned by the API |
| Password guessing | 10 auth requests / minute / IP (429 after that); BCrypt is slow by design |
| Finding out which emails are registered | Same 401 message and same timing (dummy hash) for unknown email and wrong password; forgot-password always 202 |
| Forged or modified tokens | HMAC-SHA256 signature with a 64-character secret key; only HS256 accepted |
| Using a reset code to log in | Different audience (`…-password-reset`) + `purpose` claim |
| Reusing a reset code | Password stamp in the code no longer matches after the password changes |
| Stolen token after logout | `jti` on the revoked list until it expires |
| Forgetting to protect a new endpoint | Fallback policy: every endpoint requires login unless marked `[AllowAnonymous]` |
| Accessing another user's account | No user id in `/api/users/me` routes; id always comes from the token |
| Self-promotion to admin | Register always sets role `USER`; role is not an input field |
| Stolen token deletes the account | Delete requires the password again |
| Secrets in source control | JWT key and DB password only in user secrets |
| Sniffing traffic | HTTPS redirection; HSTS in production |
| Known-vulnerable dependency | `Microsoft.Bcl.Cryptography` pinned to patched 10.0.16 |
| Wrong configuration discovered late | `JwtSettings` validated at startup (`ValidateOnStart`) |

---

## 8. Configuration and secrets

**`appsettings.json`** (in the project, safe to commit):

```json
"Jwt": {
  "Issuer": "voltsight-api",
  "Audience": "voltsight-app",
  "AccessTokenMinutes": 60,
  "PasswordResetMinutes": 30
}
```

**User secrets** (in your Windows profile, never in the project):

| Key | Status |
|---|---|
| `Jwt:SigningKey` | **Set.** A random 64-character key was generated and stored during this step. |
| `ConnectionStrings:VoltSight` | **Not set yet.** Needed to reach the database (Section 11). |

To see the keys: `dotnet user-secrets list --project voltsight`
To replace the JWT key (all existing tokens stop working): `dotnet user-secrets set "Jwt:SigningKey" "<at least 32 random characters>" --project voltsight`

For production, set the same keys as environment variables: `Jwt__SigningKey`, `ConnectionStrings__VoltSight`.

---

## 9. Packages

| Project | Package | Version | Purpose |
|---|---|---|---|
| Infra | `BCrypt.Net-Next` | 4.2.0 | Password hashing |
| Infra | `Microsoft.IdentityModel.JsonWebTokens` | 8.25.0 | Create and validate JWTs |
| Infra | `Microsoft.Bcl.Cryptography` | 10.0.16 | Security fix for a vulnerable indirect dependency (10.0.2, GHSA-jhxf-6qff-p2jg) |
| Infra | *(framework)* `Microsoft.AspNetCore.App` | .NET 10 | `IHttpContextAccessor`, options |
| API | `Microsoft.AspNetCore.Authentication.JwtBearer` | 10.x | Token validation middleware |

Core still has **no packages**.

---

## 10. Verification

### 10.1 Build

`dotnet build voltsight.slnx` → **succeeded, 0 warnings, 0 errors** (after pinning the patched cryptography package).

### 10.2 Service checks (32/32 passed)

A temporary test program (outside your solution) ran the **real** `AuthService`, `UserService`, `BcryptPasswordHasher`, `JwtTokenService`, `InMemoryRevokedTokenStore` and `CurrentUserService`, with an in-memory fake `IUserRepository`. This is only possible because every dependency is an interface.

| # | Check | Result |
|---|---|---|
| 1 | FR-02 register without consent → BusinessRuleException | PASS |
| 2 | FR-02 no user saved after refused consent | PASS |
| 3 | FR-01 register returns a token | PASS |
| 4 | FR-01 email normalized to lower case | PASS |
| 5 | FR-01 name trimmed | PASS |
| 6 | NFR-03 password stored as BCrypt hash, not plain | PASS |
| 7 | FR-02 consent time recorded | PASS |
| 8 | Role defaults to USER | PASS |
| 9 | UC-01 duplicate email (different case) → ConflictException | PASS |
| 10 | FR-03 wrong password → Unauthorized | PASS |
| 11 | FR-03 unknown email → Unauthorized | PASS |
| 12 | FR-03 correct login (any email case) → token valid 60 min | PASS |
| 13 | CurrentUser reads the user id from the token | PASS |
| 14 | CurrentUser reads role, jti, exp | PASS |
| 15 | FR-03 logout revokes the token id | PASS |
| 16 | FR-04 get profile | PASS |
| 17 | FR-04 update name, mobile, language | PASS |
| 18 | FR-04 unknown user → NotFound | PASS |
| 19 | Change password with wrong current → BusinessRule | PASS |
| 20 | Change password: new one works | PASS |
| 21 | Forgot-password, unknown email: sends nothing | PASS |
| 22 | Forgot-password sends one email | PASS |
| 23 | Reset code has the reset audience (cannot log in) | PASS |
| 24 | Garbage reset code → BusinessRule | PASS |
| 25 | Access token rejected as a reset code | PASS |
| 26 | Reset works: new password logs in | PASS |
| 27 | Reset code is single-use | PASS |
| 28 | Reset code signed with another key → rejected | PASS |
| 29 | Disabled account cannot log in | PASS |
| 30 | FR-05 delete with wrong password → BusinessRule | PASS |
| 31 | FR-05 user removed | PASS |
| 32 | FR-05 token revoked after delete | PASS |

### 10.3 Live API checks (11/11 as expected)

The API was started and called over HTTP. A token signed with your real key was used.

| Request | Expected | Got |
|---|---|---|
| `GET /scalar` without token | public | 302 → Scalar page |
| `GET /api/users/me` without token | 401 | **401** |
| `GET /api/users/me` with a fake token | 401 | **401** |
| `POST register` with bad email, mobile, password | 400 with field errors | **400** |
| `POST register` with `acceptPrivacyNotice: false` | 400 consent message | **400** "You must accept the privacy notice…" |
| `POST logout` with a valid token | 204 | **204** |
| `POST logout` again with the same token | 401 (revoked) | **401** |
| `POST reset-password` with a garbage code | 400 | **400** "The reset code is invalid or has expired." |
| OpenAPI document | Bearer scheme, 8 paths | **Bearer**, 8 paths |
| 10 auth requests within a minute | allowed | allowed |
| 11th–15th auth request within the minute | 429 | **429** |

### 10.4 Real database check (15 December 2026)

All FR-01 to FR-05 flows were run through the API against PostgreSQL: **23 of 23 checks passed**. The first run showed that 19 of the 21 entities used wrong (plural) table names. Accounts were not affected, but the health check was. Every entity now sets its table name explicitly.

---

## 11. How to test it yourself

1. Set the database password once:
   ```
   dotnet user-secrets set "ConnectionStrings:VoltSight" "Host=localhost;Port=5432;Database=voltsight;Username=postgres;Password=YOUR_PASSWORD" --project voltsight
   ```
2. Run the `voltsight` project. The browser opens `http://localhost:5254/scalar`.
3. **Register:** `POST /api/auth/register` with the example body from Section 5. Copy `accessToken`.
4. In Scalar, click **Authentication → Bearer** and paste the token.
5. **Profile:** `GET /api/users/me` → 200. `PUT /api/users/me` with `"language": "en"` → updated.
6. **Logout:** `POST /api/auth/logout` → 204. `GET /api/users/me` again → 401.
7. **Login:** `POST /api/auth/login` → new token; paste it into Scalar.
8. **Reset:** `POST /api/auth/forgot-password` → 202. Copy the code from the API **console window** (line starting `EMAIL to`). `POST /api/auth/reset-password` with the code → 204. Same code again → 400.
9. **Delete:** `DELETE /api/users/me` with `{ "password": "..." }` → 204. In pgAdmin, the user and all their rows are gone.

Useful SQL in pgAdmin:

```sql
SELECT user_id, email, role, language, consent_at, left(password_hash, 7) AS hash_prefix
FROM public.app_user ORDER BY user_id;
```

`hash_prefix` should be `$2a$12$` (BCrypt, cost 12).

---

## 12. Known limitations

| Limitation | Impact | Possible fix later |
|---|---|---|
| Revoked tokens are kept in memory | After an API restart, logged-out tokens work again until they expire (max 60 min) | Store revoked ids in a table or Redis |
| Emails are only written to the console | Real users would not receive reset codes | Add an `SmtpEmailSender : IEmailSender`, change one DI line |
| Reset code is a long token, not a 6-digit code | Must be copied, not typed | Store short codes in a table |
| Email cannot be changed | Users must contact the admin | Add change-email with verification |
| No refresh tokens | Users log in again every 60 minutes | Add refresh tokens with a table |
| Rate limit is per API instance | Several servers would each allow 10/min | Use a shared store if scaled out |

None of these block the graduation prototype. Each fix only touches Infra, thanks to the interfaces.

---

## 13. Line-by-line explanation of every file

Each listing below is the **actual file content**, with line numbers. The table under each listing explains every line or small group of lines. Blank lines and closing braces `}` are not repeated in the tables.

**C# features used throughout**

| Feature | Example | Meaning |
|---|---|---|
| File-scoped namespace | `namespace VoltSight.Core.Services;` | The whole file is in this namespace; saves one indentation level |
| Primary constructor | `class AuthService(IUserRepository users, …)` | Constructor parameters declared on the class; usable in all members |
| Positional record | `record AccessToken(string Token, DateTimeOffset ExpiresAt);` | Immutable class with properties, constructor and value equality |
| `= null!` | `public string Email { get; set; } = null!;` | “Will be set before use”; silences the nullable warning |
| Collection expression | `[userId]`, `[]` | Creates an array or list |
| Null-coalescing throw | `x ?? throw new …` | Use `x`, or throw if it is null |
| Property pattern | `is { } tokenId` | “Is not null, and call it `tokenId`” |
| Expression-bodied member | `=> …;` | One-expression method or property |
| `CancellationToken ct` | `SaveChangesAsync(ct)` | Stops database work if the client disconnects |

### `VoltsightCore/Exceptions/UnauthorizedException.cs`

**UnauthorizedException.** A new exception type for wrong credentials or a missing/invalid login. The middleware turns it into HTTP 401.

```csharp
1  namespace VoltSight.Core.Exceptions;
2  
3  /// <summary>Wrong credentials or an invalid token. Maps to HTTP 401.</summary>
4  public class UnauthorizedException(string message) : Exception(message);
```

| Line(s) | Explanation |
|---|---|
| 1 | File-scoped namespace: everything in this file belongs to `VoltSight.Core.Exceptions`, the same folder as the other 4 exceptions. |
| 3 | XML doc comment. Visual Studio shows it on hover, and it documents the HTTP status this maps to. |
| 4 | A **primary constructor** `(string message)` passes the message straight to the base `Exception`. One line replaces a class body with a constructor. Used by `AuthService.LoginAsync` and `CurrentUserService.UserId`. |

### `VoltsightCore/Validation/ValidationPatterns.cs`

**ValidationPatterns.** Shared input rules (regular expressions and their error messages) used by several request DTOs, so each rule is written once.

```csharp
 1  namespace VoltSight.Core.Validation;
 2  
 3  /// <summary>Shared input rules used by the request DTOs.</summary>
 4  public static class ValidationPatterns
 5  {
 6      /// <summary>Jordanian mobile: 07X XXXXXXX or +9627X XXXXXXX, where X after 7 is 7, 8 or 9.</summary>
 7      public const string JordanMobile = @"^(\+9627|07)[789]\d{7}$";
 8      public const string JordanMobileMessage = "Mobile must be a Jordanian number, e.g. 0791234567 or +962791234567.";
 9  
10      /// <summary>At least one letter and one digit (length is checked separately).</summary>
11      public const string Password = @"^(?=.*[A-Za-z])(?=.*\d).+$";
12      public const string PasswordMessage = "Password must contain at least one letter and one digit.";
13  
14      public const string Language = "^(ar|en)$";
15      public const string LanguageMessage = "Language must be 'ar' or 'en'.";
16  }
```

| Line(s) | Explanation |
|---|---|
| 1 | New folder `Validation/` in Core: input rules are part of the domain, not of the API. |
| 3 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 4 | `static`: only holds constants, never instantiated. |
| 6 | Explains the mobile format in words. |
| 7 | `^(\+9627&#124;07)` = starts with `+9627` or `07`. `[789]` = Zain/Orange/Umniah prefixes 077/078/079. `\d{7}` = exactly 7 more digits. `$` = nothing after. Accepts `0791234567` and `+962791234567`. |
| 8 | The message returned in the 400 response when the mobile does not match. `const` so it can be used inside an attribute. |
| 10 | Comment for the password rule. |
| 11 | `(?=.*[A-Za-z])` = look-ahead: somewhere there is a letter. `(?=.*\d)` = somewhere there is a digit. `.+` = at least one character. Length (8–64) is checked separately by `[StringLength]`. |
| 12 | Message for a weak password. |
| 14 | Only `ar` or `en`, matching the `language` CHECK constraint in `app_user`. |
| 15 | Message for an invalid language. |

### `VoltsightCore/DTOs/Auth/RegisterRequest.cs`

**RegisterRequest.** The JSON body of `POST /api/auth/register` (FR-01, FR-02, UC-01). Validation attributes are checked automatically by `[ApiController]` before the controller runs: a failure returns 400 and the service is never called.

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  using VoltSight.Core.Validation;
 3  
 4  namespace VoltSight.Core.DTOs.Auth;
 5  
 6  /// <summary>FR-01 / FR-02 / UC-01: data needed to create an account.</summary>
 7  public class RegisterRequest
 8  {
 9      [Required, StringLength(150, MinimumLength = 2)]
10      public string FullName { get; set; } = null!;
11  
12      [Required, EmailAddress, StringLength(255)]
13      public string Email { get; set; } = null!;
14  
15      [Required, RegularExpression(ValidationPatterns.JordanMobile, ErrorMessage = ValidationPatterns.JordanMobileMessage)]
16      public string Mobile { get; set; } = null!;
17  
18      [Required, StringLength(64, MinimumLength = 8),
19       RegularExpression(ValidationPatterns.Password, ErrorMessage = ValidationPatterns.PasswordMessage)]
20      public string Password { get; set; } = null!;
21  
22      [RegularExpression(ValidationPatterns.Language, ErrorMessage = ValidationPatterns.LanguageMessage)]
23      public string Language { get; set; } = Constants.Languages.Arabic;
24  
25      /// <summary>FR-02: must be true, otherwise no account is created.</summary>
26      public bool AcceptPrivacyNotice { get; set; }
27  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Brings in `[Required]`, `[StringLength]`, `[EmailAddress]`, `[RegularExpression]`. Part of .NET itself, so Core still needs no NuGet package. |
| 2 | For the shared `ValidationPatterns` constants. |
| 4 | DTOs live in `Core/DTOs/Auth` because the service interfaces in Core use them as parameters. |
| 6 | Links the class to the requirements it serves. |
| 7 | A plain class (not a record) so model binding can set its properties from JSON. |
| 9 | Name is mandatory, 2–150 characters. 150 = `VARCHAR(150)` of `app_user.full_name`, so the database never rejects a valid request. |
| 10 | `= null!` tells the compiler “this will be set by model binding”; it avoids a nullable warning. |
| 12 | Must be present, look like an email, and fit `VARCHAR(255)`. |
| 13 | The login name. Normalized (trimmed + lower case) later by the service. |
| 15 | Mobile must match the Jordanian pattern; on failure the custom message is returned. |
| 16 | Stored in `app_user.mobile` (`VARCHAR(20)`). |
| 18 | Password 8–64 characters. The upper limit 64 keeps it under BCrypt's 72-byte input limit. |
| 19 | …and it must contain a letter and a digit. |
| 20 | Plain password, used only to compute the hash. It is never stored or logged. |
| 22 | Optional; if sent, must be `ar` or `en`. |
| 23 | Defaults to Arabic (`ar`), the main audience. |
| 25 | Documents the consent rule. |
| 26 | FR-02: the checkbox in the app. Defaults to `false`; the service refuses to create an account unless it is `true`. |

### `VoltsightCore/DTOs/Auth/LoginRequest.cs`

**LoginRequest.** The JSON body of `POST /api/auth/login` (FR-03).

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  
 3  namespace VoltSight.Core.DTOs.Auth;
 4  
 5  /// <summary>FR-03: login credentials.</summary>
 6  public class LoginRequest
 7  {
 8      [Required, EmailAddress]
 9      public string Email { get; set; } = null!;
10  
11      [Required]
12      public string Password { get; set; } = null!;
13  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Validation attributes. |
| 3 | Auth DTO folder. |
| 5 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 6 | Two fields only. |
| 8 | Email must be present and well-formed. |
| 9 | Matched case-insensitively by the service. |
| 11 | Password must be present. No strength rule here: old passwords must still be able to log in even if rules change. |
| 12 | Checked against the stored BCrypt hash. |

### `VoltsightCore/DTOs/Auth/AuthResponse.cs`

**AuthResponse.** What register and login return.

```csharp
1  using VoltSight.Core.DTOs.Users;
2  
3  namespace VoltSight.Core.DTOs.Auth;
4  
5  /// <summary>Returned after register or login: the access token and the user's profile.</summary>
6  public record AuthResponse(string AccessToken, DateTimeOffset ExpiresAt, UserProfileResponse User);
```

| Line(s) | Explanation |
|---|---|
| 1 | Reuses `UserProfileResponse`. |
| 3 | File-scoped namespace `VoltSight.Core.DTOs.Auth`; it matches the folder the file is in. |
| 5 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 6 | A **positional record**: one line declares an immutable class with 3 properties, a constructor and equality. Serialized to JSON as `{ accessToken, expiresAt, user }`. The app stores `accessToken` and sends it as `Authorization: Bearer …`. |

### `VoltsightCore/DTOs/Auth/AccessToken.cs`

**AccessToken.** Returned by `ITokenService.CreateAccessToken`: the JWT string and its expiry, kept together.

```csharp
1  namespace VoltSight.Core.DTOs.Auth;
2  
3  /// <summary>A signed JWT and the moment it expires.</summary>
4  public record AccessToken(string Token, DateTimeOffset ExpiresAt);
```

| Line(s) | Explanation |
|---|---|
| 1 | File-scoped namespace `VoltSight.Core.DTOs.Auth`; it matches the folder the file is in. |
| 3 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 4 | Immutable pair. `ExpiresAt` lets the app know when to ask the user to log in again. |

### `VoltsightCore/DTOs/Auth/PasswordResetTokenData.cs`

**PasswordResetTokenData.** What `ITokenService.ReadPasswordResetTokenAsync` extracts from a valid reset code.

```csharp
1  namespace VoltSight.Core.DTOs.Auth;
2  
3  /// <summary>What a valid password-reset token proves: which user, and which password it was issued for.</summary>
4  public record PasswordResetTokenData(long UserId, string PasswordStamp);
```

| Line(s) | Explanation |
|---|---|
| 1 | File-scoped namespace `VoltSight.Core.DTOs.Auth`; it matches the folder the file is in. |
| 3 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 4 | `UserId`: whose password to reset. `PasswordStamp`: a fingerprint of the password hash at the time the code was issued. The service compares it with the current hash, which makes each code single-use. |

### `VoltsightCore/DTOs/Auth/ForgotPasswordRequest.cs`

**ForgotPasswordRequest.** Body of `POST /api/auth/forgot-password` (FR-03).

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  
 3  namespace VoltSight.Core.DTOs.Auth;
 4  
 5  /// <summary>FR-03: ask for a password-reset email.</summary>
 6  public class ForgotPasswordRequest
 7  {
 8      [Required, EmailAddress]
 9      public string Email { get; set; } = null!;
10  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Imports `System.ComponentModel.DataAnnotations` so its types can be used without the full name. |
| 3 | File-scoped namespace `VoltSight.Core.DTOs.Auth`; it matches the folder the file is in. |
| 5 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 6 | Declares the class `ForgotPasswordRequest`. |
| 8 | Only the email is needed. |
| 9 | If it belongs to an active account, a reset code is emailed. |

### `VoltsightCore/DTOs/Auth/ResetPasswordRequest.cs`

**ResetPasswordRequest.** Body of `POST /api/auth/reset-password` (FR-03).

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  using VoltSight.Core.Validation;
 3  
 4  namespace VoltSight.Core.DTOs.Auth;
 5  
 6  /// <summary>FR-03: set a new password using the token from the reset email.</summary>
 7  public class ResetPasswordRequest
 8  {
 9      [Required]
10      public string Token { get; set; } = null!;
11  
12      [Required, StringLength(64, MinimumLength = 8),
13       RegularExpression(ValidationPatterns.Password, ErrorMessage = ValidationPatterns.PasswordMessage)]
14      public string NewPassword { get; set; } = null!;
15  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Imports `System.ComponentModel.DataAnnotations` so its types can be used without the full name. |
| 2 | Imports `VoltSight.Core.Validation` so its types can be used without the full name. |
| 4 | File-scoped namespace `VoltSight.Core.DTOs.Auth`; it matches the folder the file is in. |
| 6 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 7 | Declares the class `ResetPasswordRequest`. |
| 9 | The reset code from the email. |
| 10 | A signed JWT with its own audience (see `JwtTokenService`). |
| 12 | The new password follows the same rules as registration… |
| 13 | …letter + digit. |
| 14 | The `NewPassword` property, bound from the JSON body. |

### `VoltsightCore/DTOs/Users/UserProfileResponse.cs`

**UserProfileResponse.** The profile returned by register, login and `/api/users/me` (FR-04).

```csharp
 1  namespace VoltSight.Core.DTOs.Users;
 2  
 3  /// <summary>FR-04: the profile shown to the user. Never includes the password hash.</summary>
 4  public record UserProfileResponse(
 5      long UserId,
 6      string FullName,
 7      string Email,
 8      string Mobile,
 9      string Language,
10      string Role,
11      DateTimeOffset ConsentAt);
```

| Line(s) | Explanation |
|---|---|
| 1 | New folder `DTOs/Users`. |
| 3 | States the security rule: the hash is never part of a response. |
| 4–11 | Seven read-only fields copied from `AppUser`. `PasswordHash` and `IsActive` are deliberately left out. `ConsentAt` shows the user when they accepted the privacy notice (NFR-04 transparency). |

### `VoltsightCore/DTOs/Users/UpdateProfileRequest.cs`

**UpdateProfileRequest.** Body of `PUT /api/users/me` (FR-04).

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  using VoltSight.Core.Validation;
 3  
 4  namespace VoltSight.Core.DTOs.Users;
 5  
 6  /// <summary>FR-04: editable profile fields. Email is the login name and is not changed here.</summary>
 7  public class UpdateProfileRequest
 8  {
 9      [Required, StringLength(150, MinimumLength = 2)]
10      public string FullName { get; set; } = null!;
11  
12      [Required, RegularExpression(ValidationPatterns.JordanMobile, ErrorMessage = ValidationPatterns.JordanMobileMessage)]
13      public string Mobile { get; set; } = null!;
14  
15      [Required, RegularExpression(ValidationPatterns.Language, ErrorMessage = ValidationPatterns.LanguageMessage)]
16      public string Language { get; set; } = null!;
17  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Imports `System.ComponentModel.DataAnnotations` so its types can be used without the full name. |
| 2 | Imports `VoltSight.Core.Validation` so its types can be used without the full name. |
| 4 | File-scoped namespace `VoltSight.Core.DTOs.Users`; it matches the folder the file is in. |
| 6 | Email is the login identity; changing it safely needs re-verification, so it is out of scope for now. |
| 7 | Declares the class `UpdateProfileRequest`. |
| 9 | Same name rule as registration. |
| 10 | The `FullName` property, bound from the JSON body. |
| 12 | Same mobile rule. |
| 13 | The `Mobile` property, bound from the JSON body. |
| 15 | FR-04: switch between Arabic and English. |
| 16 | The `Language` property, bound from the JSON body. |

### `VoltsightCore/DTOs/Users/ChangePasswordRequest.cs`

**ChangePasswordRequest.** Body of `POST /api/users/me/change-password`.

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  using VoltSight.Core.Validation;
 3  
 4  namespace VoltSight.Core.DTOs.Users;
 5  
 6  /// <summary>Change the password while logged in.</summary>
 7  public class ChangePasswordRequest
 8  {
 9      [Required]
10      public string CurrentPassword { get; set; } = null!;
11  
12      [Required, StringLength(64, MinimumLength = 8),
13       RegularExpression(ValidationPatterns.Password, ErrorMessage = ValidationPatterns.PasswordMessage)]
14      public string NewPassword { get; set; } = null!;
15  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Imports `System.ComponentModel.DataAnnotations` so its types can be used without the full name. |
| 2 | Imports `VoltSight.Core.Validation` so its types can be used without the full name. |
| 4 | File-scoped namespace `VoltSight.Core.DTOs.Users`; it matches the folder the file is in. |
| 6 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 7 | Declares the class `ChangePasswordRequest`. |
| 9 | The current password proves it is really the owner, not someone with a stolen phone. |
| 10 | The `CurrentPassword` property, bound from the JSON body. |
| 12 | New password rules, same as registration. |
| 13 | …and must contain at least one letter and one digit. |
| 14 | The `NewPassword` property, bound from the JSON body. |

### `VoltsightCore/DTOs/Users/DeleteAccountRequest.cs`

**DeleteAccountRequest.** Body of `DELETE /api/users/me` (FR-05).

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  
 3  namespace VoltSight.Core.DTOs.Users;
 4  
 5  /// <summary>FR-05: the password is asked again so a stolen token cannot delete the account.</summary>
 6  public class DeleteAccountRequest
 7  {
 8      [Required]
 9      public string Password { get; set; } = null!;
10  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Imports `System.ComponentModel.DataAnnotations` so its types can be used without the full name. |
| 3 | File-scoped namespace `VoltSight.Core.DTOs.Users`; it matches the folder the file is in. |
| 5 | Why the password is asked again: deletion cannot be undone. |
| 6 | Declares the class `DeleteAccountRequest`. |
| 8 | Must be present. |
| 9 | Verified against the hash before anything is deleted. |

### `VoltsightCore/Services/IPasswordHasher.cs`

**IPasswordHasher.** Contract for password hashing (NFR-03). Core says *what*; Infra decides *how* (BCrypt).

```csharp
1  namespace VoltSight.Core.Services;
2  
3  /// <summary>NFR-03: one-way password hashing. Plain passwords are never stored.</summary>
4  public interface IPasswordHasher
5  {
6      string Hash(string password);
7      bool Verify(string password, string passwordHash);
8  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Service interfaces live in `Core/Services`, as agreed. |
| 3 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 4 | Declares the interface `IPasswordHasher`. |
| 6 | Turns a plain password into a one-way hash (with a random salt inside). |
| 7 | Checks a plain password against a stored hash. There is no “decrypt”: hashes cannot be reversed. |

### `VoltsightCore/Services/ITokenService.cs`

**ITokenService.** Contract for creating and reading signed tokens.

```csharp
 1  using VoltSight.Core.DTOs.Auth;
 2  using VoltSight.Core.Entities;
 3  
 4  namespace VoltSight.Core.Services;
 5  
 6  /// <summary>Creates and reads signed tokens.</summary>
 7  public interface ITokenService
 8  {
 9      /// <summary>A login token (JWT) carrying the user's id, email and role.</summary>
10      AccessToken CreateAccessToken(AppUser user);
11  
12      /// <summary>A short-lived token for the reset email. It stops working once the password changes.</summary>
13      string CreatePasswordResetToken(AppUser user);
14  
15      /// <summary>Returns the token's data, or null if it is invalid, expired or not a reset token.</summary>
16      Task<PasswordResetTokenData?> ReadPasswordResetTokenAsync(string token);
17  
18      /// <summary>A short fingerprint of a password hash, embedded in reset tokens.</summary>
19      string GetPasswordStamp(string passwordHash);
20  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Imports `VoltSight.Core.DTOs.Auth` so its types can be used without the full name. |
| 2 | Imports `VoltSight.Core.Entities` so its types can be used without the full name. |
| 4 | File-scoped namespace `VoltSight.Core.Services`; it matches the folder the file is in. |
| 6 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 7 | Declares the interface `ITokenService`. |
| 9 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 10 | Called after successful register/login. |
| 12 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 13 | Called by forgot-password. |
| 15 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 16 | `?` = may return null. Async because signature validation in the library is async. |
| 18 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 19 | Exposed so `AuthService` can compare the stamp in the code with the current password. |

### `VoltsightCore/Services/IRevokedTokenStore.cs`

**IRevokedTokenStore.** Contract for the logout list. JWTs are self-contained and stay valid until they expire, so logout needs a list of cancelled token ids.

```csharp
1  namespace VoltSight.Core.Services;
2  
3  /// <summary>Remembers logged-out tokens (by their id) until they would have expired anyway.</summary>
4  public interface IRevokedTokenStore
5  {
6      void Revoke(string tokenId, DateTimeOffset expiresAt);
7      bool IsRevoked(string tokenId);
8  }
```

| Line(s) | Explanation |
|---|---|
| 1 | File-scoped namespace `VoltSight.Core.Services`; it matches the folder the file is in. |
| 3 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 4 | Declares the interface `IRevokedTokenStore`. |
| 6 | Adds a token id; `expiresAt` tells the store when it can forget it. |
| 7 | Checked on every authenticated request. |

### `VoltsightCore/Services/ICurrentUserService.cs`

**ICurrentUserService.** Contract for “who is calling?”. Services and controllers use it instead of touching `HttpContext`, which keeps them testable.

```csharp
 1  namespace VoltSight.Core.Services;
 2  
 3  /// <summary>The logged-in user of the current request, read from the JWT.</summary>
 4  public interface ICurrentUserService
 5  {
 6      /// <summary>The user id. Throws UnauthorizedException if nobody is logged in.</summary>
 7      long UserId { get; }
 8      bool IsAuthenticated { get; }
 9      string? Role { get; }
10      /// <summary>The token's unique id (jti), used for logout.</summary>
11      string? TokenId { get; }
12      DateTimeOffset? TokenExpiresAt { get; }
13  }
```

| Line(s) | Explanation |
|---|---|
| 1 | File-scoped namespace `VoltSight.Core.Services`; it matches the folder the file is in. |
| 3 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 4 | Declares the interface `ICurrentUserService`. |
| 6 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 7 | Read from the token's `sub` claim. |
| 8 | True when the request carried a valid token. |
| 9 | `USER` or `ADMIN`; used for admin endpoints in later steps. |
| 10 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 11 | The `jti` claim, used to revoke this exact token. |
| 12 | The `exp` claim, so the revoked-list entry can expire too. |

### `VoltsightCore/Services/IEmailSender.cs`

**IEmailSender.** Contract for sending email. Today it only logs; a real SMTP sender can replace it without changing any other file.

```csharp
1  namespace VoltSight.Core.Services;
2  
3  /// <summary>Sends emails (password reset). The development version only writes to the log.</summary>
4  public interface IEmailSender
5  {
6      Task SendAsync(string toEmail, string subject, string body, CancellationToken ct = default);
7  }
```

| Line(s) | Explanation |
|---|---|
| 1 | File-scoped namespace `VoltSight.Core.Services`; it matches the folder the file is in. |
| 3 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 4 | Declares the interface `IEmailSender`. |
| 6 | Recipient, subject, body. `CancellationToken` lets a cancelled request stop the send. |

### `VoltsightCore/Services/IAuthService.cs`

**IAuthService.** Contract for the authentication use cases.

```csharp
 1  using VoltSight.Core.DTOs.Auth;
 2  
 3  namespace VoltSight.Core.Services;
 4  
 5  /// <summary>FR-01, FR-02, FR-03: registration, login, logout and password reset.</summary>
 6  public interface IAuthService
 7  {
 8      Task<AuthResponse> RegisterAsync(RegisterRequest request, CancellationToken ct = default);
 9      Task<AuthResponse> LoginAsync(LoginRequest request, CancellationToken ct = default);
10      void Logout();
11      Task ForgotPasswordAsync(ForgotPasswordRequest request, CancellationToken ct = default);
12      Task ResetPasswordAsync(ResetPasswordRequest request, CancellationToken ct = default);
13  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Imports `VoltSight.Core.DTOs.Auth` so its types can be used without the full name. |
| 3 | File-scoped namespace `VoltSight.Core.Services`; it matches the folder the file is in. |
| 5 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 6 | Not derived from `IBaseService<T>`: these are use cases, not CRUD on one entity. |
| 8 | FR-01, FR-02, UC-01. |
| 9 | FR-03. |
| 10 | FR-03. Synchronous: it only updates the in-memory list. |
| 11 | FR-03. |
| 12 | FR-03. |

### `VoltsightCore/Services/IUserService.cs`

**IUserService (extended).** Existed since Step 0 as an empty interface; Step 1 adds the account operations.

```csharp
 1  using VoltSight.Core.DTOs.Users;
 2  using VoltSight.Core.Entities;
 3  using VoltSight.Core.Services.Base;
 4  
 5  namespace VoltSight.Core.Services;
 6  
 7  /// <summary>Business operations for <see cref="AppUser"/>: FR-04 profile and FR-05 account deletion.</summary>
 8  public interface IUserService : IBaseService<AppUser>
 9  {
10      Task<UserProfileResponse> GetProfileAsync(long userId, CancellationToken ct = default);
11      Task<UserProfileResponse> UpdateProfileAsync(long userId, UpdateProfileRequest request, CancellationToken ct = default);
12      Task ChangePasswordAsync(long userId, ChangePasswordRequest request, CancellationToken ct = default);
13      Task DeleteAccountAsync(long userId, DeleteAccountRequest request, CancellationToken ct = default);
14  }
```

| Line(s) | Explanation |
|---|---|
| 1 | New: the user DTOs. |
| 2 | Imports `VoltSight.Core.Entities` so its types can be used without the full name. |
| 3 | Imports `VoltSight.Core.Services.Base` so its types can be used without the full name. |
| 5 | File-scoped namespace `VoltSight.Core.Services`; it matches the folder the file is in. |
| 7 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 8 | Still extends `IBaseService<AppUser>`, so the generic get/create/update/delete remain available. |
| 10 | FR-04. |
| 11 | FR-04, including language. |
| 12 | Logged-in password change. |
| 13 | FR-05. |

### `voltsigtInfra/voltsightInfra.csproj`

**voltsightInfra.csproj (changed).** Project file. Step 1 added one framework reference and three packages.

```xml
 1  <Project Sdk="Microsoft.NET.Sdk">
 2  
 3    <ItemGroup>
 4      <ProjectReference Include="..\VoltsightCore\VoltsightCore.csproj" />
 5    </ItemGroup>
 6  
 7    <ItemGroup>
 8      <!-- ASP.NET Core types (IHttpContextAccessor, IOptions) for CurrentUserService and settings -->
 9      <FrameworkReference Include="Microsoft.AspNetCore.App" />
10    </ItemGroup>
11  
12    <ItemGroup>
13      <PackageReference Include="BCrypt.Net-Next" Version="4.2.0" />
14      <PackageReference Include="EFCore.NamingConventions" Version="10.*" />
15      <PackageReference Include="Microsoft.Bcl.Cryptography" Version="10.*" />
16      <PackageReference Include="Microsoft.IdentityModel.JsonWebTokens" Version="8.25.0" />
17      <PackageReference Include="Npgsql.EntityFrameworkCore.PostgreSQL" Version="10.*" />
18    </ItemGroup>
19  
20    <PropertyGroup>
21      <TargetFramework>net10.0</TargetFramework>
22      <ImplicitUsings>enable</ImplicitUsings>
23      <Nullable>enable</Nullable>
24      <RootNamespace>VoltSight.Infrastructure</RootNamespace>
25    </PropertyGroup>
26  
27  </Project>
```

| Line(s) | Explanation |
|---|---|
| 1 | Class-library SDK. |
| 3 | Groups references (opening/closing tag). |
| 4 | Infra → Core (unchanged). |
| 5 | Groups references (opening/closing tag). |
| 7 | Groups references (opening/closing tag). |
| 8 | Comment explaining the next line. |
| 9 | Gives Infra access to ASP.NET Core types (`IHttpContextAccessor`, `IOptions`) without a NuGet package. Needed by `CurrentUserService` and `JwtSettings`. |
| 10 | Groups references (opening/closing tag). |
| 12 | Groups references (opening/closing tag). |
| 13 | **New.** The BCrypt hashing library used by `BcryptPasswordHasher`. |
| 14 | Unchanged (Step 0). |
| 15 | **New, security fix.** Version 10.0.2 came in indirectly with the JWT library and has a known high-severity vulnerability (GHSA-jhxf-6qff-p2jg). Referencing it directly forces the patched 10.0.16. |
| 16 | **New.** Microsoft's library to create and validate JWTs. |
| 17 | Unchanged (Step 0). |
| 18 | Groups references (opening/closing tag). |
| 20 | Groups build properties (opening/closing tag). |
| 21 | .NET 10 (LTS). |
| 22 | Common `using` lines (System, System.Linq, …) are added automatically. |
| 23 | Nullable reference types on: the compiler warns about possible nulls. |
| 24 | Default namespace for new files. |
| 25 | Groups build properties (opening/closing tag). |
| 27 | End of the project file. |

### `voltsigtInfra/Settings/JwtSettings.cs`

**JwtSettings.** Strongly typed settings, filled from the `Jwt` section of `appsettings.json` plus user secrets. Validated at startup.

```csharp
 1  using System.ComponentModel.DataAnnotations;
 2  
 3  namespace VoltSight.Infrastructure.Settings;
 4  
 5  /// <summary>Bound from the "Jwt" configuration section. The signing key lives in user secrets.</summary>
 6  public class JwtSettings
 7  {
 8      public const string SectionName = "Jwt";
 9  
10      [Required]
11      public string Issuer { get; set; } = null!;
12  
13      [Required]
14      public string Audience { get; set; } = null!;
15  
16      /// <summary>HMAC-SHA256 secret; at least 32 characters (256 bits).</summary>
17      [Required, MinLength(32)]
18      public string SigningKey { get; set; } = null!;
19  
20      [Range(5, 1440)]
21      public int AccessTokenMinutes { get; set; } = 60;
22  
23      [Range(5, 1440)]
24      public int PasswordResetMinutes { get; set; } = 30;
25  
26      /// <summary>Reset tokens use their own audience so they can never be used to log in.</summary>
27      public string PasswordResetAudience => Audience + "-password-reset";
28  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Same attributes as the DTOs, used here to validate configuration. |
| 3 | New folder `Infra/Settings`: settings belong to the implementations that use them. |
| 5 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 6 | Declares the class `JwtSettings`. |
| 8 | The config section name in one place, so it is never mistyped. |
| 10 | Who issued the token (`voltsight-api`). Checked when a token comes back. |
| 11 | The issuer value (`voltsight-api`). |
| 13 | Must be present. |
| 14 | Who the token is for (`voltsight-app`). |
| 16 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 17 | The secret must exist and be at least 32 characters (256 bits), the minimum safe size for HMAC-SHA256. If not, the app **refuses to start**. |
| 18 | Never in `appsettings.json`; stored in user secrets. |
| 20 | Login lifetime, default 60 minutes; must be 5 minutes to 1 day. |
| 21 | Login token lifetime, default 60 minutes. |
| 23 | Allowed range: 5 minutes to 1 day. |
| 24 | Reset code lifetime, default 30 minutes. |
| 26 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 27 | Computed: `voltsight-app-password-reset`. Because the login check requires audience `voltsight-app`, a reset code can never be used as a login token, and vice versa. |

### `voltsigtInfra/Mappings/UserMappings.cs`

**UserMappings.** Converts an `AppUser` entity into the `UserProfileResponse` DTO.

```csharp
 1  using VoltSight.Core.DTOs.Users;
 2  using VoltSight.Core.Entities;
 3  
 4  namespace VoltSight.Infrastructure.Mappings;
 5  
 6  /// <summary>Converts AppUser entities to response DTOs (keeps the password hash out of responses).</summary>
 7  public static class UserMappings
 8  {
 9      public static UserProfileResponse ToProfileResponse(this AppUser user) => new(
10          user.UserId,
11          user.FullName,
12          user.Email,
13          user.Mobile,
14          user.Language,
15          user.Role,
16          user.ConsentAt);
17  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Imports `VoltSight.Core.DTOs.Users` so its types can be used without the full name. |
| 2 | Imports `VoltSight.Core.Entities` so its types can be used without the full name. |
| 4 | New folder `Infra/Mappings`. |
| 6 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 7 | Extension-method container. |
| 9 | `this AppUser` makes it callable as `user.ToProfileResponse()`. One place to change if the profile shape changes. |
| 10–16 | Copies the 7 safe fields in constructor order. The hash is not copied. |

### `voltsigtInfra/Services/BcryptPasswordHasher.cs`

**BcryptPasswordHasher.** Implements `IPasswordHasher` with BCrypt (NFR-03).

```csharp
 1  using VoltSight.Core.Services;
 2  
 3  namespace VoltSight.Infrastructure.Services;
 4  
 5  /// <summary>NFR-03: BCrypt hashing with a random salt per password.</summary>
 6  public class BcryptPasswordHasher : IPasswordHasher
 7  {
 8      /// <summary>2^12 rounds: about 0.25 s per hash, slow enough to resist guessing.</summary>
 9      private const int WorkFactor = 12;
10  
11      public string Hash(string password) => BCrypt.Net.BCrypt.HashPassword(password, WorkFactor);
12  
13      public bool Verify(string password, string passwordHash)
14      {
15          try
16          {
17              return BCrypt.Net.BCrypt.Verify(password, passwordHash);
18          }
19          catch (BCrypt.Net.SaltParseException)
20          {
21              // A stored value that is not a BCrypt hash can never match.
22              return false;
23          }
24      }
25  }
```

| Line(s) | Explanation |
|---|---|
| 1 | The interface it implements. |
| 3 | File-scoped namespace `VoltSight.Infrastructure.Services`; it matches the folder the file is in. |
| 5 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 6 | No state, so it is registered as a **singleton** (one shared instance). |
| 8 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 9 | BCrypt repeats its work 2¹² = 4096 times. Slow for an attacker trying millions of guesses, still fast enough for one login. |
| 11 | `HashPassword` creates a random salt and returns a 60-character string like `$2a$12$…` that contains the algorithm, cost, salt and hash together. This is what goes in `app_user.password_hash`. |
| 13 | Method `Verify`. |
| 15 | Start of the protected block. |
| 17 | Re-hashes the given password with the salt stored inside the hash and compares the results in constant time. |
| 19 | If the stored value is not a valid BCrypt hash (for example, old demo data)… |
| 21 | Comment explaining the catch block. |
| 22 | …treat it as “wrong password” instead of crashing with a 500. |

### `voltsigtInfra/Services/JwtTokenService.cs`

**JwtTokenService.** Implements `ITokenService`: creates login tokens and password-reset codes, and validates reset codes.

```csharp
 1  using System.Security.Claims;
 2  using System.Security.Cryptography;
 3  using System.Text;
 4  using Microsoft.Extensions.Options;
 5  using Microsoft.IdentityModel.JsonWebTokens;
 6  using Microsoft.IdentityModel.Tokens;
 7  using VoltSight.Core.DTOs.Auth;
 8  using VoltSight.Core.Entities;
 9  using VoltSight.Core.Services;
10  using VoltSight.Infrastructure.Settings;
11  
12  namespace VoltSight.Infrastructure.Services;
13  
14  /// <summary>Creates and validates HMAC-SHA256 signed JWTs.</summary>
15  public class JwtTokenService(IOptions<JwtSettings> options, TimeProvider clock) : ITokenService
16  {
17      private const string PurposeClaim = "purpose";
18      private const string PasswordResetPurpose = "password_reset";
19      private const string PasswordStampClaim = "pws";
20  
21      private readonly JwtSettings _settings = options.Value;
22      private readonly JsonWebTokenHandler _handler = new();
23  
24      private SymmetricSecurityKey SigningKey => new(Encoding.UTF8.GetBytes(_settings.SigningKey));
25  
26      public AccessToken CreateAccessToken(AppUser user)
27      {
28          var now = clock.GetUtcNow();
29          var expires = now.AddMinutes(_settings.AccessTokenMinutes);
30  
31          var token = _handler.CreateToken(new SecurityTokenDescriptor
32          {
33              Issuer = _settings.Issuer,
34              Audience = _settings.Audience,
35              IssuedAt = now.UtcDateTime,
36              NotBefore = now.UtcDateTime,
37              Expires = expires.UtcDateTime,
38              SigningCredentials = new SigningCredentials(SigningKey, SecurityAlgorithms.HmacSha256),
39              Subject = new ClaimsIdentity(
40              [
41                  new Claim(JwtRegisteredClaimNames.Sub, user.UserId.ToString()),
42                  new Claim(JwtRegisteredClaimNames.Email, user.Email),
43                  new Claim(JwtRegisteredClaimNames.Name, user.FullName),
44                  new Claim("role", user.Role),
45                  new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString("N")),
46              ]),
47          });
48  
49          return new AccessToken(token, expires);
50      }
51  
52      public string CreatePasswordResetToken(AppUser user)
53      {
54          var now = clock.GetUtcNow();
55          return _handler.CreateToken(new SecurityTokenDescriptor
56          {
57              Issuer = _settings.Issuer,
58              Audience = _settings.PasswordResetAudience,
59              IssuedAt = now.UtcDateTime,
60              NotBefore = now.UtcDateTime,
61              Expires = now.AddMinutes(_settings.PasswordResetMinutes).UtcDateTime,
62              SigningCredentials = new SigningCredentials(SigningKey, SecurityAlgorithms.HmacSha256),
63              Subject = new ClaimsIdentity(
64              [
65                  new Claim(JwtRegisteredClaimNames.Sub, user.UserId.ToString()),
66                  new Claim(PurposeClaim, PasswordResetPurpose),
67                  new Claim(PasswordStampClaim, GetPasswordStamp(user.PasswordHash)),
68              ]),
69          });
70      }
71  
72      public async Task<PasswordResetTokenData?> ReadPasswordResetTokenAsync(string token)
73      {
74          var result = await _handler.ValidateTokenAsync(token, new TokenValidationParameters
75          {
76              ValidIssuer = _settings.Issuer,
77              ValidAudience = _settings.PasswordResetAudience,
78              IssuerSigningKey = SigningKey,
79              ValidAlgorithms = [SecurityAlgorithms.HmacSha256],
80              ClockSkew = TimeSpan.FromSeconds(30),
81              LifetimeValidator = (notBefore, expires, _, _) =>
82                  expires is not null && clock.GetUtcNow().UtcDateTime < expires.Value.AddSeconds(30),
83          });
84  
85          if (!result.IsValid
86              || !result.Claims.TryGetValue(PurposeClaim, out var purpose) || purpose as string != PasswordResetPurpose
87              || !result.Claims.TryGetValue(JwtRegisteredClaimNames.Sub, out var sub) || !long.TryParse(sub as string, out var userId)
88              || !result.Claims.TryGetValue(PasswordStampClaim, out var stamp) || stamp is not string passwordStamp)
89          {
90              return null;
91          }
92  
93          return new PasswordResetTokenData(userId, passwordStamp);
94      }
95  
96      public string GetPasswordStamp(string passwordHash) =>
97          Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(passwordHash)))[..16];
98  }
```

| Line(s) | Explanation |
|---|---|
| 1 | `Claim` and `ClaimsIdentity`: the data inside a token. |
| 2 | `SHA256` for the password stamp. |
| 3 | `Encoding.UTF8` to turn the key and hash into bytes. |
| 4 | `IOptions<JwtSettings>`. |
| 5 | `JsonWebTokenHandler`, `JwtRegisteredClaimNames`. |
| 6 | `SecurityTokenDescriptor`, `SigningCredentials`, `TokenValidationParameters`. |
| 7–10 | Core contracts and the settings class. |
| 12 | File-scoped namespace `VoltSight.Infrastructure.Services`; it matches the folder the file is in. |
| 14 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 15 | Primary constructor: DI provides the settings and a `TimeProvider`. Using `TimeProvider` instead of `DateTime.Now` lets tests control the time. |
| 17 | Claim name that marks what a token is for. |
| 18 | The value used for reset codes. |
| 19 | Claim name for the password fingerprint (`pws`). |
| 21 | Reads the settings once. |
| 22 | The library object that writes and validates tokens. Thread-safe, so one per service. |
| 24 | The secret as a key object. The same key signs and verifies (symmetric, HMAC). |
| 26 | Builds a 60-minute login token for this user. |
| 28 | Current UTC time. |
| 29 | Expiry = now + 60 min (default). |
| 31 | Describes the token to build: |
| 33 | `iss` claim. |
| 34 | `aud` claim = `voltsight-app`. |
| 35–37 | `iat`, `nbf` (not valid before), `exp` (expiry). |
| 38 | Signs with HMAC-SHA256. Anyone changing a single character of the token breaks the signature. |
| 39 | The data carried in the token: |
| 41 | `sub` = user id. This is how the API knows who is calling, without a database lookup. |
| 42 | `email`. |
| 43 | `name`, handy for the app header. |
| 44 | `role` = `USER`/`ADMIN`, used by `[Authorize(Roles = …)]` later. |
| 45 | `jti` = a random unique id for this token, needed to log out this exact token. |
| 49 | The signed string and its expiry. |
| 52 | Method `CreatePasswordResetToken`. |
| 54 | Current UTC time from the injected clock. |
| 55 | Build and sign the reset code: |
| 57 | `iss` = `voltsight-api`. |
| 58 | **Different audience**, so it cannot log anyone in. |
| 59 | `iat`: when the code was issued. |
| 60 | `nbf`: not valid before now. |
| 61 | Valid for 30 minutes. |
| 62 | Signed with HMAC-SHA256 and the same secret key. |
| 63 | Claims carried by the code: |
| 65 | `sub` = user id. |
| 66 | `purpose = password_reset`: a second guard on top of the audience. |
| 67 | Fingerprint of the current password. After a reset the hash changes, the fingerprint no longer matches, and the code is dead: **single use**, with no database table needed. |
| 72 | Method `ReadPasswordResetTokenAsync`. |
| 74 | Validates the signature and claims in one call: |
| 76 | Must be issued by us. |
| 77 | Must be a reset code (a login token fails here). |
| 78 | Must be signed with our key. |
| 79 | Only HMAC-SHA256 is accepted. Blocks the known “alg: none” attack. |
| 80 | Allows 30 s of clock difference. |
| 81 | Custom expiry check that uses the injected `TimeProvider`, so tests can move time forward… |
| 82 | …valid only if it has an expiry and it has not passed (+30 s skew). |
| 85 | Rejected if the signature/issuer/audience/expiry check failed, |
| 86 | or the purpose is not `password_reset`, |
| 87 | or there is no numeric user id, |
| 88 | or there is no password stamp. |
| 90 | Any failure → `null`; the service turns that into one generic message, so attackers learn nothing about why. |
| 93 | Valid: return who and which password. |
| 96 | Method `GetPasswordStamp`. |
| 97 | SHA-256 of the BCrypt hash, as hex, first 16 characters (64 bits). The token never contains the hash itself. |

### `voltsigtInfra/Services/InMemoryRevokedTokenStore.cs`

**InMemoryRevokedTokenStore.** Implements `IRevokedTokenStore` with an in-memory dictionary. Singleton: one list shared by all requests.

```csharp
 1  using System.Collections.Concurrent;
 2  using VoltSight.Core.Services;
 3  
 4  namespace VoltSight.Infrastructure.Services;
 5  
 6  /// <summary>
 7  /// Logged-out token ids, kept in memory until their expiry. Registered as a singleton.
 8  /// Limitation: the list is lost when the API restarts (tokens then stay valid until they expire).
 9  /// </summary>
10  public class InMemoryRevokedTokenStore(TimeProvider clock) : IRevokedTokenStore
11  {
12      private readonly ConcurrentDictionary<string, DateTimeOffset> _revoked = new();
13  
14      public void Revoke(string tokenId, DateTimeOffset expiresAt)
15      {
16          _revoked[tokenId] = expiresAt;
17          RemoveExpired();
18      }
19  
20      public bool IsRevoked(string tokenId) =>
21          _revoked.TryGetValue(tokenId, out var expiresAt) && expiresAt > clock.GetUtcNow();
22  
23      private void RemoveExpired()
24      {
25          var now = clock.GetUtcNow();
26          foreach (var (id, expiresAt) in _revoked)
27          {
28              if (expiresAt <= now)
29                  _revoked.TryRemove(id, out _);
30          }
31      }
32  }
```

| Line(s) | Explanation |
|---|---|
| 1 | `ConcurrentDictionary` is safe when many requests run at once. |
| 2 | Imports `VoltSight.Core.Services` so its types can be used without the full name. |
| 4 | File-scoped namespace `VoltSight.Infrastructure.Services`; it matches the folder the file is in. |
| 6–9 | Documents the limitation: a restart clears the list. |
| 10 | Declares the class `InMemoryRevokedTokenStore`. |
| 12 | Key = token id (`jti`), value = when that token expires. |
| 14 | Method `Revoke`. |
| 16 | Add (or overwrite) the entry. |
| 17 | Clean up on each logout so the list never grows forever. |
| 20 | Method `IsRevoked`. |
| 21 | Revoked only if listed **and** not yet expired (an expired token is rejected anyway). |
| 23 | Housekeeping: deletes entries whose tokens have expired. |
| 25 | Current UTC time from the injected clock. |
| 26 | Safe to loop while removing: `ConcurrentDictionary` allows it. |
| 28 | This token has expired anyway… |
| 29 | Forget tokens that have expired. |

### `voltsigtInfra/Services/CurrentUserService.cs`

**CurrentUserService.** Implements `ICurrentUserService` by reading the claims that the JWT middleware put on `HttpContext.User`.

```csharp
 1  using System.Security.Claims;
 2  using Microsoft.AspNetCore.Http;
 3  using Microsoft.IdentityModel.JsonWebTokens;
 4  using VoltSight.Core.Exceptions;
 5  using VoltSight.Core.Services;
 6  
 7  namespace VoltSight.Infrastructure.Services;
 8  
 9  /// <summary>Reads the logged-in user's claims from the current HTTP request.</summary>
10  public class CurrentUserService(IHttpContextAccessor httpContextAccessor) : ICurrentUserService
11  {
12      private ClaimsPrincipal? Principal => httpContextAccessor.HttpContext?.User;
13  
14      public bool IsAuthenticated => Principal?.Identity?.IsAuthenticated == true;
15  
16      public long UserId =>
17          long.TryParse(Principal?.FindFirstValue(JwtRegisteredClaimNames.Sub), out var id)
18              ? id
19              : throw new UnauthorizedException("You must be logged in.");
20  
21      public string? Role => Principal?.FindFirstValue("role");
22  
23      public string? TokenId => Principal?.FindFirstValue(JwtRegisteredClaimNames.Jti);
24  
25      public DateTimeOffset? TokenExpiresAt =>
26          long.TryParse(Principal?.FindFirstValue(JwtRegisteredClaimNames.Exp), out var seconds)
27              ? DateTimeOffset.FromUnixTimeSeconds(seconds)
28              : null;
29  }
```

| Line(s) | Explanation |
|---|---|
| 1 | `ClaimsPrincipal`, `FindFirstValue`. |
| 2 | `IHttpContextAccessor` (available through the FrameworkReference). |
| 3 | Standard claim names (`sub`, `jti`, `exp`). |
| 4 | Imports `VoltSight.Core.Exceptions` so its types can be used without the full name. |
| 5 | Imports `VoltSight.Core.Services` so its types can be used without the full name. |
| 7 | File-scoped namespace `VoltSight.Infrastructure.Services`; it matches the folder the file is in. |
| 9 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 10 | Scoped: one per request. |
| 12 | The logged-in user of this request, or null outside a request. |
| 14 | True when a valid token was sent. |
| 16 | The caller's user id: |
| 17 | Reads `sub` and parses it to a number… |
| 18 | …return it if it is a valid number… |
| 19 | …or throws → 401 if there is no valid user. A controller can never act for “user 0” by mistake. |
| 21 | Reads the `role` claim. |
| 23 | Reads `jti`. |
| 25 | When the caller's token expires: |
| 26 | `exp` is stored as seconds since 1970… |
| 27 | …converted to a date. |
| 28 | …or null if the claim is missing. |

### `voltsigtInfra/Services/LogEmailSender.cs`

**LogEmailSender.** Development implementation of `IEmailSender`: prints the email in the API console.

```csharp
 1  using Microsoft.Extensions.Logging;
 2  using VoltSight.Core.Services;
 3  
 4  namespace VoltSight.Infrastructure.Services;
 5  
 6  /// <summary>
 7  /// Development email sender: writes the email to the console log instead of sending it.
 8  /// Replace with an SMTP implementation of IEmailSender for production; nothing else changes.
 9  /// </summary>
10  public class LogEmailSender(ILogger<LogEmailSender> logger) : IEmailSender
11  {
12      public Task SendAsync(string toEmail, string subject, string body, CancellationToken ct = default)
13      {
14          logger.LogInformation("EMAIL to {To} | {Subject}\n{Body}", toEmail, subject, body);
15          return Task.CompletedTask;
16      }
17  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Imports `Microsoft.Extensions.Logging` so its types can be used without the full name. |
| 2 | Imports `VoltSight.Core.Services` so its types can be used without the full name. |
| 4 | File-scoped namespace `VoltSight.Infrastructure.Services`; it matches the folder the file is in. |
| 6–9 | How to go to production: write an `SmtpEmailSender : IEmailSender` and change one DI line. |
| 10 | Declares the class `LogEmailSender`. |
| 12 | Method `SendAsync`. |
| 14 | Writes recipient, subject and body to the log. During testing you copy the reset code from the console. |
| 15 | Nothing to await. |

### `voltsigtInfra/Services/AuthService.cs`

**AuthService.** Implements `IAuthService`: the business logic of registration, login, logout and password reset.

```csharp
  1  using VoltSight.Core.Constants;
  2  using VoltSight.Core.DTOs.Auth;
  3  using VoltSight.Core.Entities;
  4  using VoltSight.Core.Exceptions;
  5  using VoltSight.Core.Repositories;
  6  using VoltSight.Core.Repositories.Base;
  7  using VoltSight.Core.Services;
  8  using VoltSight.Infrastructure.Mappings;
  9  
 10  namespace VoltSight.Infrastructure.Services;
 11  
 12  /// <summary>FR-01, FR-02, FR-03 and UC-01: registration, login, logout and password reset.</summary>
 13  public class AuthService(
 14      IUserRepository users,
 15      IUnitOfWork unitOfWork,
 16      IPasswordHasher passwordHasher,
 17      ITokenService tokenService,
 18      IRevokedTokenStore revokedTokens,
 19      ICurrentUserService currentUser,
 20      IEmailSender emailSender,
 21      TimeProvider clock) : IAuthService
 22  {
 23      /// <summary>A valid BCrypt hash of a random value, used to keep login timing equal for unknown emails.</summary>
 24      private static readonly string DummyHash = BCrypt.Net.BCrypt.HashPassword(Guid.NewGuid().ToString(), 12);
 25  
 26      public async Task<AuthResponse> RegisterAsync(RegisterRequest request, CancellationToken ct = default)
 27      {
 28          // FR-02 / UC-01 alternative flow: consent refused → no account.
 29          if (!request.AcceptPrivacyNotice)
 30              throw new BusinessRuleException("You must accept the privacy notice to create an account.");
 31  
 32          var email = NormalizeEmail(request.Email);
 33  
 34          // UC-01 alternative flow: email already used.
 35          if (await users.EmailExistsAsync(email, ct))
 36              throw new ConflictException("An account with this email already exists.");
 37  
 38          var user = new AppUser
 39          {
 40              FullName = request.FullName.Trim(),
 41              Email = email,
 42              Mobile = request.Mobile.Trim(),
 43              PasswordHash = passwordHasher.Hash(request.Password),
 44              Role = UserRoles.User,
 45              Language = request.Language,
 46              ConsentAt = clock.GetUtcNow(),   // FR-02: when consent was given
 47              IsActive = true,
 48          };
 49  
 50          await users.AddAsync(user, ct);
 51          await unitOfWork.SaveChangesAsync(ct);
 52  
 53          var token = tokenService.CreateAccessToken(user);
 54          return new AuthResponse(token.Token, token.ExpiresAt, user.ToProfileResponse());
 55      }
 56  
 57      public async Task<AuthResponse> LoginAsync(LoginRequest request, CancellationToken ct = default)
 58      {
 59          var user = await users.GetByEmailAsync(NormalizeEmail(request.Email), ct);
 60  
 61          // Always run one BCrypt check so unknown emails take as long as wrong passwords.
 62          var passwordOk = passwordHasher.Verify(request.Password, user?.PasswordHash ?? DummyHash);
 63  
 64          if (user is null || !passwordOk)
 65              throw new UnauthorizedException("Invalid email or password.");
 66  
 67          if (!user.IsActive)
 68              throw new UnauthorizedException("This account is disabled.");
 69  
 70          var token = tokenService.CreateAccessToken(user);
 71          return new AuthResponse(token.Token, token.ExpiresAt, user.ToProfileResponse());
 72      }
 73  
 74      public void Logout()
 75      {
 76          if (currentUser.TokenId is { } tokenId && currentUser.TokenExpiresAt is { } expiresAt)
 77              revokedTokens.Revoke(tokenId, expiresAt);
 78      }
 79  
 80      public async Task ForgotPasswordAsync(ForgotPasswordRequest request, CancellationToken ct = default)
 81      {
 82          var user = await users.GetByEmailAsync(NormalizeEmail(request.Email), ct);
 83  
 84          // Same response whether or not the email exists, so accounts cannot be discovered.
 85          if (user is null || !user.IsActive)
 86              return;
 87  
 88          var resetToken = tokenService.CreatePasswordResetToken(user);
 89          await emailSender.SendAsync(
 90              user.Email,
 91              "VoltSight password reset",
 92              $"Use this code in the VoltSight app to set a new password:\n\n{resetToken}\n\n" +
 93              "If you did not ask for this, ignore this email.",
 94              ct);
 95      }
 96  
 97      public async Task ResetPasswordAsync(ResetPasswordRequest request, CancellationToken ct = default)
 98      {
 99          const string invalid = "The reset code is invalid or has expired.";
100  
101          var data = await tokenService.ReadPasswordResetTokenAsync(request.Token)
102              ?? throw new BusinessRuleException(invalid);
103  
104          var user = await users.GetByIdAsync([data.UserId], ct);
105  
106          // The stamp no longer matches once the password has changed, so each code works only once.
107          if (user is null || !user.IsActive || tokenService.GetPasswordStamp(user.PasswordHash) != data.PasswordStamp)
108              throw new BusinessRuleException(invalid);
109  
110          user.PasswordHash = passwordHasher.Hash(request.NewPassword);
111          await unitOfWork.SaveChangesAsync(ct);
112      }
113  
114      private static string NormalizeEmail(string email) => email.Trim().ToLowerInvariant();
115  }
```

| Line(s) | Explanation |
|---|---|
| 1–8 | Constants, DTOs, entities, exceptions, repository and service interfaces, and the mapping extension. |
| 10 | File-scoped namespace `VoltSight.Infrastructure.Services`; it matches the folder the file is in. |
| 12 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 13–21 | **Constructor injection of 8 interfaces.** Every dependency is an interface (except `TimeProvider`, an abstract .NET class), so each can be replaced by a fake in tests, which is exactly how the 32 harness checks ran without a database. |
| 23 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 24 | A throw-away hash created once. Used when the email does not exist, so login still spends the same ~0.25 s on BCrypt. Otherwise an attacker could time responses to find which emails are registered. |
| 26 | Method `RegisterAsync`. |
| 28 | Comment linking the check below to the report. |
| 29 | Consent is checked **first**, before any database access. |
| 30 | → 400. No account is created (UC-01 alternative flow). |
| 32 | `" Ali@X.com "` → `"ali@x.com"`, so one person cannot register twice with different capitals. |
| 34 | Comment linking the check below to UC-01. |
| 35 | Friendly duplicate check… |
| 36 | …→ 409. (If two requests race, the database's UNIQUE index still blocks the second one, and the middleware also returns 409.) |
| 38 | Build the new entity: |
| 40 | Remove stray spaces. |
| 41 | Normalized email. |
| 42 | Mobile number without stray spaces. |
| 43 | **Only the hash is stored** (NFR-03). |
| 44 | Self-registered users are always `USER`; nobody can register as `ADMIN`. |
| 45 | `ar` or `en` (FR-04). |
| 46 | FR-02/NFR-04: stores when consent was given (the column is NOT NULL). |
| 47 | New accounts are active. |
| 50 | Stage the insert… |
| 51 | …and commit. PostgreSQL generates `user_id`, and EF writes it back into `user.UserId`. |
| 53 | The user is logged in straight after registering. |
| 54 | Token + profile. |
| 57 | Method `LoginAsync`. |
| 59 | Look up by normalized email; `null` if not found. |
| 61 | Comment explaining the timing protection. |
| 62 | Verify against the real hash, or the dummy one if there is no user (same timing either way). |
| 64 | Unknown email **or** wrong password… |
| 65 | → 401. **The same message** for unknown email and wrong password, so attackers cannot tell which one was wrong. |
| 67 | Checked only after the password is correct, so this message does not leak whether an email exists. |
| 68 | → 401 for a disabled account. |
| 70 | Issue a fresh 60-minute token. |
| 71 | Token + profile. |
| 74 | Method `Logout`. |
| 76 | Pattern matching: only if the current token has both a `jti` and an `exp`… |
| 77 | …put it on the revoked list. The next request with it gets 401. |
| 80 | Method `ForgotPasswordAsync`. |
| 82 | Find the account by normalized email (null if none). |
| 84 | Comment explaining the silent return. |
| 85 | Unknown or disabled email… |
| 86 | …silently do nothing. The controller returns 202 in every case, so nobody can use this endpoint to check whether an email is registered. |
| 88 | A 30-minute, single-use code. |
| 89 | Send it (today: written to the log). |
| 90 | Argument 1: recipient. |
| 91 | Argument 2: subject. |
| 92 | Argument 3: body containing the reset code… |
| 93 | …and a safety note. |
| 94 | Argument 4: cancellation token. |
| 97 | Method `ResetPasswordAsync`. |
| 99 | One message for every failure reason. |
| 101 | Validate the code… |
| 102 | …`??` throws if it returned null → 400. |
| 104 | Load the user (tracked, so changes are saved). `[data.UserId]` is a C# 12 collection expression for `new object[] { … }`. |
| 106 | Comment explaining single use. |
| 107 | User deleted, disabled, or password already changed since the code was issued… |
| 108 | → 400 with the generic message. |
| 110 | Set the new hash. This also invalidates the code just used. |
| 111 | EF sees the changed property and runs an `UPDATE`. |
| 114 | One normalization rule used everywhere. `ToLowerInvariant` avoids culture surprises (e.g. Turkish “I”). |

### `voltsigtInfra/Services/UserService.cs`

**UserService (extended).** Implements the new `IUserService` operations. Still inherits the generic operations from `BaseService<AppUser>`.

```csharp
 1  using VoltSight.Core.DTOs.Users;
 2  using VoltSight.Core.Entities;
 3  using VoltSight.Core.Exceptions;
 4  using VoltSight.Core.Repositories;
 5  using VoltSight.Core.Repositories.Base;
 6  using VoltSight.Core.Services;
 7  using VoltSight.Infrastructure.Mappings;
 8  using VoltSight.Infrastructure.Services.Base;
 9  
10  namespace VoltSight.Infrastructure.Services;
11  
12  /// <summary>FR-04 profile and language, password change, FR-05 account deletion.</summary>
13  public class UserService(
14      IUserRepository repository,
15      IUnitOfWork unitOfWork,
16      IPasswordHasher passwordHasher,
17      IRevokedTokenStore revokedTokens,
18      ICurrentUserService currentUser)
19      : BaseService<AppUser>(repository, unitOfWork), IUserService
20  {
21      protected new IUserRepository Repository { get; } = repository;
22  
23      public async Task<UserProfileResponse> GetProfileAsync(long userId, CancellationToken ct = default) =>
24          (await GetByIdAsync([userId], ct)).ToProfileResponse();
25  
26      public async Task<UserProfileResponse> UpdateProfileAsync(long userId, UpdateProfileRequest request, CancellationToken ct = default)
27      {
28          var user = await GetByIdAsync([userId], ct);
29  
30          user.FullName = request.FullName.Trim();
31          user.Mobile = request.Mobile.Trim();
32          user.Language = request.Language;   // FR-04: Arabic / English
33  
34          await UnitOfWork.SaveChangesAsync(ct);
35          return user.ToProfileResponse();
36      }
37  
38      public async Task ChangePasswordAsync(long userId, ChangePasswordRequest request, CancellationToken ct = default)
39      {
40          var user = await GetByIdAsync([userId], ct);
41  
42          if (!passwordHasher.Verify(request.CurrentPassword, user.PasswordHash))
43              throw new BusinessRuleException("The current password is incorrect.");
44  
45          user.PasswordHash = passwordHasher.Hash(request.NewPassword);
46          await UnitOfWork.SaveChangesAsync(ct);
47      }
48  
49      public async Task DeleteAccountAsync(long userId, DeleteAccountRequest request, CancellationToken ct = default)
50      {
51          var user = await GetByIdAsync([userId], ct);
52  
53          if (!passwordHasher.Verify(request.Password, user.PasswordHash))
54              throw new BusinessRuleException("The password is incorrect.");
55  
56          // FR-05 / NFR-04: ON DELETE CASCADE in the database removes the user's meters,
57          // readings, bills, alerts, notifications and appliances in the same statement.
58          Repository.Remove(user);
59          await UnitOfWork.SaveChangesAsync(ct);
60  
61          // The token used for this request must stop working immediately.
62          if (currentUser.TokenId is { } tokenId && currentUser.TokenExpiresAt is { } expiresAt)
63              revokedTokens.Revoke(tokenId, expiresAt);
64      }
65  }
```

| Line(s) | Explanation |
|---|---|
| 1–8 | Imports `VoltSight.Core.DTOs.Users` so its types can be used without the full name. |
| 10 | File-scoped namespace `VoltSight.Infrastructure.Services`; it matches the folder the file is in. |
| 12 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 13–18 | Five injected interfaces: its own repository, unit of work, hasher, revoked-token store and current user. |
| 19 | Passes the repository and unit of work to the base class, which provides `GetByIdAsync` (with 404), `UnitOfWork`, etc. |
| 21 | Re-exposes the repository with its specific type (`IUserRepository`), so user-only queries are available here. |
| 23 | Method `GetProfileAsync`. |
| 24 | Base `GetByIdAsync` throws `NotFoundException` (404) if the user was deleted; otherwise map to the DTO. |
| 26 | Method `UpdateProfileAsync`. |
| 28 | Load (tracked). |
| 30 | Change the properties… |
| 31 | New mobile number. |
| 32 | FR-04: language preference. |
| 34 | …EF detects the changes and updates only those columns. Returns the new profile. |
| 35 | Return the updated profile. |
| 38 | Method `ChangePasswordAsync`. |
| 40 | Load the user (tracked), or 404 via the base class. |
| 42 | Current password must be right… |
| 43 | …otherwise 400 (not 401: the user *is* logged in; only the input is wrong). |
| 45 | Store the new hash. Side effect: any outstanding reset code stops working. |
| 46 | Commit: EF runs an `UPDATE` for the changed columns. |
| 49 | Method `DeleteAccountAsync`. |
| 51 | Load the user (tracked), or 404 via the base class. |
| 53 | Re-confirm the password before an action that cannot be undone. |
| 54 | → 400; nothing is deleted. |
| 56–57 | Explains why one delete is enough. |
| 58 | Stage the delete of the `app_user` row. |
| 59 | Runs `DELETE FROM app_user …`. PostgreSQL's `ON DELETE CASCADE` foreign keys remove all meters, profiles, readings, daily consumption, bills, bill lines, alert rules, alerts, notifications and appliances of this user **in the same statement**: the privacy law's right to deletion. |
| 61 | Comment explaining the revoke below. |
| 62 | Revoke the token that made the request, so it cannot be used again. |
| 63 | Add the token to the revoked list. |

### `voltsigtInfra/DependencyInjection.cs`

**DependencyInjection (whole file; Step 1 adds AddAuthServices).** The single place where every Core interface is connected to its Infra implementation. Lines marked **New** were added in Step 1; the rest is from Step 0.

```csharp
  1  using Microsoft.EntityFrameworkCore;
  2  using Microsoft.Extensions.Configuration;
  3  using Microsoft.Extensions.DependencyInjection;
  4  using VoltSight.Core.Repositories;
  5  using VoltSight.Core.Repositories.Base;
  6  using VoltSight.Core.Services;
  7  using VoltSight.Infrastructure.Data;
  8  using VoltSight.Infrastructure.Persistence;
  9  using VoltSight.Infrastructure.Repositories;
 10  using VoltSight.Infrastructure.Services;
 11  using VoltSight.Infrastructure.Settings;
 12  
 13  namespace VoltSight.Infrastructure;
 14  
 15  public static class DependencyInjection
 16  {
 17      /// <summary>Registers the database and every implementation of a Core interface (repositories and services).</summary>
 18      public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration)
 19      {
 20          var connectionString = configuration.GetConnectionString("VoltSight")
 21              ?? throw new InvalidOperationException("Connection string 'VoltSight' is not configured.");
 22  
 23          services.AddDbContext<VoltSightDbContext>(options => options
 24              .UseNpgsql(connectionString)
 25              .UseSnakeCaseNamingConvention());
 26  
 27          services.AddScoped<IUnitOfWork, UnitOfWork>();
 28          services.AddRepositories();
 29          services.AddServices();
 30          services.AddAuthServices();
 31  
 32          return services;
 33      }
 34  
 35      /// <summary>One line per entity: Core/Repositories interface → Infrastructure/Repositories implementation.</summary>
 36      private static void AddRepositories(this IServiceCollection services)
 37      {
 38          services.AddScoped<IUserRepository, UserRepository>();
 39          services.AddScoped<IGovernorateRepository, GovernorateRepository>();
 40          services.AddScoped<IDistributionCompanyRepository, DistributionCompanyRepository>();
 41          services.AddScoped<ISubscriberCategoryRepository, SubscriberCategoryRepository>();
 42          services.AddScoped<IMeterRepository, MeterRepository>();
 43          services.AddScoped<IHouseholdProfileRepository, HouseholdProfileRepository>();
 44          services.AddScoped<IReadingRepository, ReadingRepository>();
 45          services.AddScoped<IDailyConsumptionRepository, DailyConsumptionRepository>();
 46          services.AddScoped<IWeatherDailyRepository, WeatherDailyRepository>();
 47          services.AddScoped<ITariffVersionRepository, TariffVersionRepository>();
 48          services.AddScoped<ITariffTierRepository, TariffTierRepository>();
 49          services.AddScoped<ISubsidyDeductionRepository, SubsidyDeductionRepository>();
 50          services.AddScoped<IOtherChargeRepository, OtherChargeRepository>();
 51          services.AddScoped<IModelVersionRepository, ModelVersionRepository>();
 52          services.AddScoped<IBillEstimateRepository, BillEstimateRepository>();
 53          services.AddScoped<IBillLineRepository, BillLineRepository>();
 54          services.AddScoped<IAlertRuleRepository, AlertRuleRepository>();
 55          services.AddScoped<IAlertRepository, AlertRepository>();
 56          services.AddScoped<INotificationRepository, NotificationRepository>();
 57          services.AddScoped<IApplianceReferenceRepository, ApplianceReferenceRepository>();
 58          services.AddScoped<IApplianceRepository, ApplianceRepository>();
 59      }
 60  
 61      /// <summary>One line per entity: Core/Services interface → Infrastructure/Services implementation.</summary>
 62      private static void AddServices(this IServiceCollection services)
 63      {
 64          services.AddScoped<IUserService, UserService>();
 65          services.AddScoped<IGovernorateService, GovernorateService>();
 66          services.AddScoped<IDistributionCompanyService, DistributionCompanyService>();
 67          services.AddScoped<ISubscriberCategoryService, SubscriberCategoryService>();
 68          services.AddScoped<IMeterService, MeterService>();
 69          services.AddScoped<IHouseholdProfileService, HouseholdProfileService>();
 70          services.AddScoped<IReadingService, ReadingService>();
 71          services.AddScoped<IDailyConsumptionService, DailyConsumptionService>();
 72          services.AddScoped<IWeatherDailyService, WeatherDailyService>();
 73          services.AddScoped<ITariffVersionService, TariffVersionService>();
 74          services.AddScoped<ITariffTierService, TariffTierService>();
 75          services.AddScoped<ISubsidyDeductionService, SubsidyDeductionService>();
 76          services.AddScoped<IOtherChargeService, OtherChargeService>();
 77          services.AddScoped<IModelVersionService, ModelVersionService>();
 78          services.AddScoped<IBillEstimateService, BillEstimateService>();
 79          services.AddScoped<IBillLineService, BillLineService>();
 80          services.AddScoped<IAlertRuleService, AlertRuleService>();
 81          services.AddScoped<IAlertService, AlertService>();
 82          services.AddScoped<INotificationService, NotificationService>();
 83          services.AddScoped<IApplianceReferenceService, ApplianceReferenceService>();
 84          services.AddScoped<IApplianceService, ApplianceService>();
 85      }
 86  
 87      /// <summary>Step 1: authentication support services.</summary>
 88      private static void AddAuthServices(this IServiceCollection services)
 89      {
 90          // Settings from the "Jwt" section; the app refuses to start if they are missing or invalid.
 91          services.AddOptions<JwtSettings>()
 92              .BindConfiguration(JwtSettings.SectionName)
 93              .ValidateDataAnnotations()
 94              .ValidateOnStart();
 95  
 96          services.AddSingleton(TimeProvider.System);
 97          services.AddHttpContextAccessor();
 98  
 99          services.AddSingleton<IPasswordHasher, BcryptPasswordHasher>();
100          services.AddSingleton<ITokenService, JwtTokenService>();
101          services.AddSingleton<IRevokedTokenStore, InMemoryRevokedTokenStore>();
102          services.AddSingleton<IEmailSender, LogEmailSender>();
103          services.AddScoped<ICurrentUserService, CurrentUserService>();
104          services.AddScoped<IAuthService, AuthService>();
105      }
106  }
```

| Line(s) | Explanation |
|---|---|
| 1 | `UseNpgsql` and `AddDbContext`. |
| 2 | `IConfiguration`: reads appsettings + user secrets. |
| 3 | `IServiceCollection`, `AddScoped`, `AddSingleton`. |
| 4–11 | Core interfaces (repositories, services) and Infra implementations (data, persistence, repositories, services, settings). `Settings` is **new**. |
| 13 | File-scoped namespace `VoltSight.Infrastructure`; it matches the folder the file is in. |
| 15 | Static class holding extension methods. |
| 17 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 18 | Called once from `Program.cs`. |
| 20 | Reads `ConnectionStrings:VoltSight` (password from user secrets)… |
| 21 | …or stops the app with a clear message if it is missing. |
| 23 | Registers the EF Core DbContext (scoped: one per request)… |
| 24 | …using PostgreSQL… |
| 25 | …and `PascalCase` → `snake_case` column names. |
| 27 | Unit of work, shares the request's DbContext. |
| 28 | 21 repositories (method below). |
| 29 | 21 entity services (method below). |
| 30 | **New in Step 1:** the authentication services (method at the bottom). |
| 32 | Returns the collection so calls can be chained. |
| 35 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 36 | Private helper, only called above. |
| 38 | Registers the User repository: `IUserRepository` (Core) → `UserRepository` (Infra), one instance per request. |
| 39 | Registers the Governorate repository: `IGovernorateRepository` (Core) → `GovernorateRepository` (Infra), one instance per request. |
| 40 | Registers the DistributionCompany repository: `IDistributionCompanyRepository` (Core) → `DistributionCompanyRepository` (Infra), one instance per request. |
| 41 | Registers the SubscriberCategory repository: `ISubscriberCategoryRepository` (Core) → `SubscriberCategoryRepository` (Infra), one instance per request. |
| 42 | Registers the Meter repository: `IMeterRepository` (Core) → `MeterRepository` (Infra), one instance per request. |
| 43 | Registers the HouseholdProfile repository: `IHouseholdProfileRepository` (Core) → `HouseholdProfileRepository` (Infra), one instance per request. |
| 44 | Registers the Reading repository: `IReadingRepository` (Core) → `ReadingRepository` (Infra), one instance per request. |
| 45 | Registers the DailyConsumption repository: `IDailyConsumptionRepository` (Core) → `DailyConsumptionRepository` (Infra), one instance per request. |
| 46 | Registers the WeatherDaily repository: `IWeatherDailyRepository` (Core) → `WeatherDailyRepository` (Infra), one instance per request. |
| 47 | Registers the TariffVersion repository: `ITariffVersionRepository` (Core) → `TariffVersionRepository` (Infra), one instance per request. |
| 48 | Registers the TariffTier repository: `ITariffTierRepository` (Core) → `TariffTierRepository` (Infra), one instance per request. |
| 49 | Registers the SubsidyDeduction repository: `ISubsidyDeductionRepository` (Core) → `SubsidyDeductionRepository` (Infra), one instance per request. |
| 50 | Registers the OtherCharge repository: `IOtherChargeRepository` (Core) → `OtherChargeRepository` (Infra), one instance per request. |
| 51 | Registers the ModelVersion repository: `IModelVersionRepository` (Core) → `ModelVersionRepository` (Infra), one instance per request. |
| 52 | Registers the BillEstimate repository: `IBillEstimateRepository` (Core) → `BillEstimateRepository` (Infra), one instance per request. |
| 53 | Registers the BillLine repository: `IBillLineRepository` (Core) → `BillLineRepository` (Infra), one instance per request. |
| 54 | Registers the AlertRule repository: `IAlertRuleRepository` (Core) → `AlertRuleRepository` (Infra), one instance per request. |
| 55 | Registers the Alert repository: `IAlertRepository` (Core) → `AlertRepository` (Infra), one instance per request. |
| 56 | Registers the Notification repository: `INotificationRepository` (Core) → `NotificationRepository` (Infra), one instance per request. |
| 57 | Registers the ApplianceReference repository: `IApplianceReferenceRepository` (Core) → `ApplianceReferenceRepository` (Infra), one instance per request. |
| 58 | Registers the Appliance repository: `IApplianceRepository` (Core) → `ApplianceRepository` (Infra), one instance per request. |
| 61 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 62 | Private helper, only called above. |
| 64 | Registers the User service: `IUserService` (Core) → `UserService` (Infra), one instance per request. |
| 65 | Registers the Governorate service: `IGovernorateService` (Core) → `GovernorateService` (Infra), one instance per request. |
| 66 | Registers the DistributionCompany service: `IDistributionCompanyService` (Core) → `DistributionCompanyService` (Infra), one instance per request. |
| 67 | Registers the SubscriberCategory service: `ISubscriberCategoryService` (Core) → `SubscriberCategoryService` (Infra), one instance per request. |
| 68 | Registers the Meter service: `IMeterService` (Core) → `MeterService` (Infra), one instance per request. |
| 69 | Registers the HouseholdProfile service: `IHouseholdProfileService` (Core) → `HouseholdProfileService` (Infra), one instance per request. |
| 70 | Registers the Reading service: `IReadingService` (Core) → `ReadingService` (Infra), one instance per request. |
| 71 | Registers the DailyConsumption service: `IDailyConsumptionService` (Core) → `DailyConsumptionService` (Infra), one instance per request. |
| 72 | Registers the WeatherDaily service: `IWeatherDailyService` (Core) → `WeatherDailyService` (Infra), one instance per request. |
| 73 | Registers the TariffVersion service: `ITariffVersionService` (Core) → `TariffVersionService` (Infra), one instance per request. |
| 74 | Registers the TariffTier service: `ITariffTierService` (Core) → `TariffTierService` (Infra), one instance per request. |
| 75 | Registers the SubsidyDeduction service: `ISubsidyDeductionService` (Core) → `SubsidyDeductionService` (Infra), one instance per request. |
| 76 | Registers the OtherCharge service: `IOtherChargeService` (Core) → `OtherChargeService` (Infra), one instance per request. |
| 77 | Registers the ModelVersion service: `IModelVersionService` (Core) → `ModelVersionService` (Infra), one instance per request. |
| 78 | Registers the BillEstimate service: `IBillEstimateService` (Core) → `BillEstimateService` (Infra), one instance per request. |
| 79 | Registers the BillLine service: `IBillLineService` (Core) → `BillLineService` (Infra), one instance per request. |
| 80 | Registers the AlertRule service: `IAlertRuleService` (Core) → `AlertRuleService` (Infra), one instance per request. |
| 81 | Registers the Alert service: `IAlertService` (Core) → `AlertService` (Infra), one instance per request. |
| 82 | Registers the Notification service: `INotificationService` (Core) → `NotificationService` (Infra), one instance per request. |
| 83 | Registers the ApplianceReference service: `IApplianceReferenceService` (Core) → `ApplianceReferenceService` (Infra), one instance per request. |
| 84 | Registers the Appliance service: `IApplianceService` (Core) → `ApplianceService` (Infra), one instance per request. |
| 87 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 88 | **New.** Private: only called from `AddInfrastructure()`. |
| 90 | Comment describing the options block. |
| 91 | Registers `IOptions<JwtSettings>`… |
| 92 | …filled from the `Jwt` section (appsettings + user secrets merged)… |
| 93 | …checked against `[Required]`, `[MinLength(32)]`, `[Range]`… |
| 94 | …**at startup**. A missing or short signing key stops the app with a clear message, instead of failing on the first login. |
| 96 | The real clock. Tests can register a fake one instead. |
| 97 | Needed by `CurrentUserService`. |
| 99 | **Singleton**: no state, safe to share. |
| 100 | Singleton: settings never change at runtime. |
| 101 | **Must** be singleton: the revoked list has to be shared across all requests. |
| 102 | Swap to an SMTP sender here for production. |
| 103 | **Scoped**: one per request, because each request has its own user. |
| 104 | Scoped: it uses the scoped repository and unit of work. |

### `voltsight/voltsight.csproj`

**voltsight.csproj (changed).** API project file. Step 1 added the JWT bearer package.

```xml
 1  <Project Sdk="Microsoft.NET.Sdk.Web">
 2  
 3    <ItemGroup>
 4      <ProjectReference Include="..\VoltsightCore\VoltsightCore.csproj" />
 5      <ProjectReference Include="..\voltsigtInfra\voltsightInfra.csproj" />
 6    </ItemGroup>
 7  
 8    <ItemGroup>
 9      <PackageReference Include="Microsoft.AspNetCore.Authentication.JwtBearer" Version="10.*" />
10      <PackageReference Include="Microsoft.AspNetCore.OpenApi" Version="10.*" />
11      <PackageReference Include="Scalar.AspNetCore" Version="3.5.0" />
12    </ItemGroup>
13  
14    <PropertyGroup>
15      <TargetFramework>net10.0</TargetFramework>
16      <Nullable>enable</Nullable>
17      <ImplicitUsings>enable</ImplicitUsings>
18      <RootNamespace>VoltSight.Api</RootNamespace>
19      <UserSecretsId>voltsight-api-dev</UserSecretsId>
20    </PropertyGroup>
21  
22  </Project>
```

| Line(s) | Explanation |
|---|---|
| 1 | Web SDK: builds an ASP.NET Core application. |
| 3 | Groups references (opening/closing tag). |
| 4 | API → Core. |
| 5 | API → Infra. |
| 6 | Groups references (opening/closing tag). |
| 8 | Groups references (opening/closing tag). |
| 9 | **New.** ASP.NET Core middleware that reads `Authorization: Bearer <token>` and validates it on every request. |
| 10 | Unchanged. |
| 11 | Unchanged. |
| 12 | Groups references (opening/closing tag). |
| 14 | Groups build properties (opening/closing tag). |
| 15 | .NET 10 (LTS). |
| 16 | Nullable reference types on: the compiler warns about possible nulls. |
| 17 | Common `using` lines (System, System.Linq, …) are added automatically. |
| 18 | Default namespace for new files. |
| 19 | Links the project to your user-secrets file (connection string password and JWT key). |
| 20 | Groups build properties (opening/closing tag). |
| 22 | End of the project file. |

### `voltsight/appsettings.json`

**appsettings.json (changed).** Step 1 added the `Jwt` section. The signing key is **not** here.

```json
 1  {
 2    "ConnectionStrings": {
 3      "VoltSight": "Host=localhost;Port=5432;Database=voltsight;Username=postgres"
 4    },
 5    "Jwt": {
 6      "Issuer": "voltsight-api",
 7      "Audience": "voltsight-app",
 8      "AccessTokenMinutes": 60,
 9      "PasswordResetMinutes": 30
10    },
11    "Logging": {
12      "LogLevel": {
13        "Default": "Information",
14        "Microsoft.AspNetCore": "Warning"
15      }
16    },
17    "AllowedHosts": "*"
18  }
```

| Line(s) | Explanation |
|---|---|
| 2–4 | Unchanged; the password comes from user secrets. |
| 5 | **New section**, bound to `JwtSettings`. |
| 6 | Who issues tokens. |
| 7 | Who tokens are for. Reset codes get `voltsight-app-password-reset`. |
| 8 | Login lifetime. |
| 9 | Reset code lifetime. |
| 11 | Unchanged. |
| 12 | Log levels per category: |
| 13 | Normal app messages, including the development reset-code emails. |
| 14 | Framework internals: warnings only. |
| 17 | Accepts any host name (fine for development). |

### `voltsight/Extensions/AuthenticationExtensions.cs`

**AuthenticationExtensions.** Configures how the API checks tokens, and makes **every endpoint require login by default**.

```csharp
 1  using System.Text;
 2  using Microsoft.AspNetCore.Authentication.JwtBearer;
 3  using Microsoft.AspNetCore.Authorization;
 4  using Microsoft.IdentityModel.JsonWebTokens;
 5  using Microsoft.IdentityModel.Tokens;
 6  using VoltSight.Core.Services;
 7  using VoltSight.Infrastructure.Settings;
 8  
 9  namespace VoltSight.Api.Extensions;
10  
11  public static class AuthenticationExtensions
12  {
13      /// <summary>
14      /// JWT bearer authentication. Every endpoint requires a logged-in user
15      /// unless it is marked [AllowAnonymous].
16      /// </summary>
17      public static IServiceCollection AddJwtAuthentication(this IServiceCollection services, IConfiguration configuration)
18      {
19          var jwt = configuration.GetSection(JwtSettings.SectionName).Get<JwtSettings>()
20              ?? throw new InvalidOperationException("The 'Jwt' configuration section is missing.");
21  
22          services
23              .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
24              .AddJwtBearer(options =>
25              {
26                  // Keep claim names exactly as written in the token ("sub", "role", "jti").
27                  options.MapInboundClaims = false;
28                  options.TokenValidationParameters = new TokenValidationParameters
29                  {
30                      ValidIssuer = jwt.Issuer,
31                      ValidAudience = jwt.Audience,
32                      IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwt.SigningKey ?? "")),
33                      ValidAlgorithms = [SecurityAlgorithms.HmacSha256],
34                      NameClaimType = JwtRegisteredClaimNames.Sub,
35                      RoleClaimType = "role",
36                      ClockSkew = TimeSpan.FromSeconds(30),
37                  };
38                  options.Events = new JwtBearerEvents
39                  {
40                      // Reject tokens that were logged out.
41                      OnTokenValidated = context =>
42                      {
43                          var tokenId = context.Principal?.FindFirst(JwtRegisteredClaimNames.Jti)?.Value;
44                          var store = context.HttpContext.RequestServices.GetRequiredService<IRevokedTokenStore>();
45                          if (tokenId is null || store.IsRevoked(tokenId))
46                              context.Fail("This token has been logged out.");
47                          return Task.CompletedTask;
48                      },
49                  };
50              });
51  
52          services.AddAuthorization(options =>
53          {
54              options.FallbackPolicy = new AuthorizationPolicyBuilder()
55                  .RequireAuthenticatedUser()
56                  .Build();
57          });
58  
59          return services;
60      }
61  }
```

| Line(s) | Explanation |
|---|---|
| 1–7 | Framework types plus `IRevokedTokenStore` (Core) and `JwtSettings` (Infra). |
| 9 | New folder `voltsight/Extensions`: keeps `Program.cs` short. |
| 11 | Declares the class `AuthenticationExtensions`. |
| 13–16 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 17 | Extension method, called as `builder.Services.AddJwtAuthentication(...)`. |
| 19 | Read the same settings the token service uses, so creation and validation always agree. |
| 20 | Fail fast if the section is missing. |
| 22 | Start of the registration chain. |
| 23 | Bearer tokens are the default way of identifying callers. |
| 24 | Configure the JWT bearer handler: |
| 26 | Comment for the next line. |
| 27 | Without this, .NET renames `sub` to a long Microsoft URL. Off = the claims keep the names we wrote, and `CurrentUserService` can find them. |
| 28 | Rules every incoming token must pass: |
| 30 | Issued by us. |
| 31 | Audience `voltsight-app`. **This is what rejects reset codes used as login tokens.** |
| 32 | Signed with our key. `?? ""` only avoids a null crash here; the startup validation already guarantees a key exists. |
| 33 | Only HMAC-SHA256. |
| 34 | `User.Identity.Name` = the user id. |
| 35 | `[Authorize(Roles = "ADMIN")]` reads the `role` claim. |
| 36 | The default is 5 minutes; 30 s makes expiry precise. |
| 38 | Hook into the validation pipeline: |
| 40 | Comment for the event below. |
| 41 | Runs after the signature and expiry checks pass… |
| 43 | …read the token's `jti`… |
| 44 | …get the revoked list from DI… |
| 45 | …if the token has no id, or it was logged out… |
| 46 | …reject it → 401. |
| 47 | Return. |
| 52 | Configure authorization rules: |
| 54 | **Secure by default**: the fallback policy applies to every endpoint that has no explicit rule… |
| 55 | …and requires a logged-in user. Public endpoints must opt out with `[AllowAnonymous]`, so forgetting an attribute can never accidentally expose data. |
| 56 | Create the policy object. |
| 59 | Returns the collection so registration calls can be chained. |

### `voltsight/Extensions/RateLimitingExtensions.cs`

**RateLimitingExtensions.** Limits how often one IP address can call the auth endpoints, to slow down password guessing.

```csharp
 1  using System.Threading.RateLimiting;
 2  
 3  namespace VoltSight.Api.Extensions;
 4  
 5  public static class RateLimitingExtensions
 6  {
 7      /// <summary>Name of the policy applied to login, register and password-reset endpoints.</summary>
 8      public const string AuthPolicy = "auth";
 9  
10      /// <summary>Limits each IP address to 10 auth requests per minute to slow down password guessing.</summary>
11      public static IServiceCollection AddAuthRateLimiting(this IServiceCollection services)
12      {
13          services.AddRateLimiter(options =>
14          {
15              options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
16              options.AddPolicy(AuthPolicy, httpContext =>
17                  RateLimitPartition.GetFixedWindowLimiter(
18                      partitionKey: httpContext.Connection.RemoteIpAddress?.ToString() ?? "unknown",
19                      factory: _ => new FixedWindowRateLimiterOptions
20                      {
21                          PermitLimit = 10,
22                          Window = TimeSpan.FromMinutes(1),
23                          QueueLimit = 0,
24                      }));
25          });
26          return services;
27      }
28  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Built into .NET; no package. |
| 3 | File-scoped namespace `VoltSight.Api.Extensions`; it matches the folder the file is in. |
| 5 | Declares the class `RateLimitingExtensions`. |
| 7 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 8 | Policy name, used by `[EnableRateLimiting(...)]` in `AuthController`. |
| 10 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 11 | Extension method called from `Program.cs`. |
| 13 | Register .NET's built-in rate limiter: |
| 15 | Over the limit → **429 Too Many Requests** (default would be 503). |
| 16 | The `auth` policy, evaluated per request: |
| 17 | A separate counter per… |
| 18 | …client IP address. |
| 19 | A fixed window: the counter resets every minute. |
| 21 | 10 requests… |
| 22 | …per minute. |
| 23 | Extra requests are rejected immediately, not queued. |
| 26 | Returns the collection so registration calls can be chained. |

### `voltsight/Extensions/OpenApiExtensions.cs`

**OpenApiExtensions.** Adds a “Bearer” login option to the OpenAPI document, so the Scalar test page can send your token.

```csharp
 1  using Microsoft.AspNetCore.OpenApi;
 2  using Microsoft.OpenApi;
 3  
 4  namespace VoltSight.Api.Extensions;
 5  
 6  public static class OpenApiExtensions
 7  {
 8      /// <summary>OpenAPI document with a "Bearer" scheme, so Scalar can send the JWT.</summary>
 9      public static IServiceCollection AddOpenApiWithBearer(this IServiceCollection services)
10      {
11          services.AddOpenApi(options => options.AddDocumentTransformer<BearerSecuritySchemeTransformer>());
12          return services;
13      }
14  
15      private sealed class BearerSecuritySchemeTransformer : IOpenApiDocumentTransformer
16      {
17          public Task TransformAsync(OpenApiDocument document, OpenApiDocumentTransformerContext context, CancellationToken ct)
18          {
19              document.Components ??= new OpenApiComponents();
20              document.Components.SecuritySchemes ??= new Dictionary<string, IOpenApiSecurityScheme>();
21              document.Components.SecuritySchemes["Bearer"] = new OpenApiSecurityScheme
22              {
23                  Type = SecuritySchemeType.Http,
24                  Scheme = "bearer",
25                  BearerFormat = "JWT",
26                  Description = "Paste the accessToken from /api/auth/login.",
27              };
28              document.Security ??= [];
29              document.Security.Add(new OpenApiSecurityRequirement
30              {
31                  [new OpenApiSecuritySchemeReference("Bearer", document)] = [],
32              });
33              return Task.CompletedTask;
34          }
35      }
36  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Imports `Microsoft.AspNetCore.OpenApi` so its types can be used without the full name. |
| 2 | OpenAPI model types (version 2 of the library, used by .NET 10). |
| 4 | File-scoped namespace `VoltSight.Api.Extensions`; it matches the folder the file is in. |
| 6 | Declares the class `OpenApiExtensions`. |
| 8 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 9 | Replaces the plain `AddOpenApi()` from Step 0. |
| 11 | Runs the transformer below each time the document is generated. |
| 12 | Returns the collection so registration calls can be chained. |
| 15 | Private helper, only used here. |
| 17 | Method `TransformAsync`. |
| 19 | Create the components section if missing. |
| 20 | …and its security-schemes dictionary. |
| 21 | Declare a scheme named `Bearer`: |
| 23 | HTTP authentication… |
| 24 | …of type bearer… |
| 25 | …carrying a JWT. |
| 26 | Hint shown in Scalar. |
| 28 | Create the global security list if missing. |
| 29 | Apply it to all operations, so Scalar sends the token on every call once you enter it. |
| 31 | Reference to the scheme above; `[]` = no scopes. |
| 33 | Return. |

### `voltsight/Controllers/AuthController.cs`

**AuthController.** HTTP endpoints for FR-01 to FR-03. Controllers stay thin: they receive the request, call the service interface, and choose the status code.

```csharp
 1  using Microsoft.AspNetCore.Authorization;
 2  using Microsoft.AspNetCore.Mvc;
 3  using Microsoft.AspNetCore.RateLimiting;
 4  using VoltSight.Api.Extensions;
 5  using VoltSight.Core.DTOs.Auth;
 6  using VoltSight.Core.Services;
 7  
 8  namespace VoltSight.Api.Controllers;
 9  
10  /// <summary>FR-01, FR-02, FR-03: register, login, logout and password reset.</summary>
11  [ApiController]
12  [Route("api/auth")]
13  public class AuthController(IAuthService authService) : ControllerBase
14  {
15      /// <summary>FR-01 / FR-02: create an account. acceptPrivacyNotice must be true.</summary>
16      [HttpPost("register")]
17      [AllowAnonymous]
18      [EnableRateLimiting(RateLimitingExtensions.AuthPolicy)]
19      [ProducesResponseType<AuthResponse>(StatusCodes.Status201Created)]
20      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
21      [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
22      public async Task<ActionResult<AuthResponse>> Register(RegisterRequest request, CancellationToken ct)
23      {
24          var response = await authService.RegisterAsync(request, ct);
25          return Created("/api/users/me", response);
26      }
27  
28      /// <summary>FR-03: log in and receive an access token.</summary>
29      [HttpPost("login")]
30      [AllowAnonymous]
31      [EnableRateLimiting(RateLimitingExtensions.AuthPolicy)]
32      [ProducesResponseType<AuthResponse>(StatusCodes.Status200OK)]
33      [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
34      public async Task<ActionResult<AuthResponse>> Login(LoginRequest request, CancellationToken ct) =>
35          Ok(await authService.LoginAsync(request, ct));
36  
37      /// <summary>FR-03: log out; the current token stops working.</summary>
38      [HttpPost("logout")]
39      [ProducesResponseType(StatusCodes.Status204NoContent)]
40      public IActionResult Logout()
41      {
42          authService.Logout();
43          return NoContent();
44      }
45  
46      /// <summary>FR-03: send a reset code by email. Always returns 202, even for unknown emails.</summary>
47      [HttpPost("forgot-password")]
48      [AllowAnonymous]
49      [EnableRateLimiting(RateLimitingExtensions.AuthPolicy)]
50      [ProducesResponseType(StatusCodes.Status202Accepted)]
51      public async Task<IActionResult> ForgotPassword(ForgotPasswordRequest request, CancellationToken ct)
52      {
53          await authService.ForgotPasswordAsync(request, ct);
54          return Accepted();
55      }
56  
57      /// <summary>FR-03: set a new password with the code from the email.</summary>
58      [HttpPost("reset-password")]
59      [AllowAnonymous]
60      [EnableRateLimiting(RateLimitingExtensions.AuthPolicy)]
61      [ProducesResponseType(StatusCodes.Status204NoContent)]
62      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
63      public async Task<IActionResult> ResetPassword(ResetPasswordRequest request, CancellationToken ct)
64      {
65          await authService.ResetPasswordAsync(request, ct);
66          return NoContent();
67      }
68  }
```

| Line(s) | Explanation |
|---|---|
| 1–6 | Imports `Microsoft.AspNetCore.Authorization` so its types can be used without the full name. |
| 8 | File-scoped namespace `VoltSight.Api.Controllers`; it matches the folder the file is in. |
| 10 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 11 | Enables automatic 400 responses for invalid DTOs and binds the JSON body automatically. |
| 12 | All endpoints start with `/api/auth`. |
| 13 | Depends **only on the interface** `IAuthService`. |
| 15 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 16 | `POST /api/auth/register`. |
| 17 | Public (you cannot be logged in before you have an account). |
| 18 | 10 per minute per IP. |
| 19 | Documents the possible responses for OpenAPI/Scalar: 201 success… |
| 20 | …400 invalid input or no consent… |
| 21 | …409 email already used. |
| 22 | `RegisterRequest` comes from the JSON body; `ct` is cancelled if the client disconnects. |
| 24 | All logic is in the service. |
| 25 | **201 Created** with a `Location` header pointing to the new profile. |
| 28 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 29 | `POST /api/auth/login`, public, rate-limited. |
| 30 | Public endpoint: no token needed (opts out of the login-required fallback policy). |
| 31 | Rate-limited: at most 10 requests per minute per IP, then 429. |
| 32 | 200 or 401. |
| 33 | Documents a possible **401 Unauthorized** response with a `ProblemDetails` body, for OpenAPI/Scalar. |
| 34 | Method `Login`. |
| 35 | 200 with the token. |
| 37 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 38 | `POST /api/auth/logout`. **No `[AllowAnonymous]`**: you must send the token you want to log out. |
| 39 | Documents a possible **204 NoContent** response (no body). |
| 40 | Method `Logout`. |
| 42 | Revokes the current token. |
| 43 | **204 No Content**: success, nothing to return. |
| 46 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 47 | `POST /api/auth/forgot-password`, public, rate-limited. |
| 48 | Public endpoint: no token needed (opts out of the login-required fallback policy). |
| 49 | Rate-limited: at most 10 requests per minute per IP, then 429. |
| 50 | Documents a possible **202 Accepted** response (no body). |
| 51 | Method `ForgotPassword`. |
| 53 | Emails a reset code if the account exists. |
| 54 | **202 Accepted** always, so the response never reveals whether the email exists. |
| 57 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 58 | `POST /api/auth/reset-password`, public, rate-limited. |
| 59 | Public endpoint: no token needed (opts out of the login-required fallback policy). |
| 60 | Rate-limited: at most 10 requests per minute per IP, then 429. |
| 61 | Documents a possible **204 NoContent** response (no body). |
| 62 | Documents a possible **400 BadRequest** response with a `ProblemDetails` body, for OpenAPI/Scalar. |
| 63 | Method `ResetPassword`. |
| 65 | 400 if the code is invalid/expired/used (thrown by the service). |
| 66 | **204 No Content**: success, nothing to return. |

### `voltsight/Controllers/UsersController.cs`

**UsersController.** HTTP endpoints for FR-04 and FR-05. Everything is under `/api/users/me`: a user can only ever reach **their own** account, because the id comes from the token, never from the URL.

```csharp
 1  using Microsoft.AspNetCore.Mvc;
 2  using VoltSight.Core.DTOs.Users;
 3  using VoltSight.Core.Services;
 4  
 5  namespace VoltSight.Api.Controllers;
 6  
 7  /// <summary>FR-04 and FR-05: the logged-in user's own account.</summary>
 8  [ApiController]
 9  [Route("api/users/me")]
10  public class UsersController(IUserService userService, ICurrentUserService currentUser) : ControllerBase
11  {
12      /// <summary>FR-04: view my profile.</summary>
13      [HttpGet]
14      [ProducesResponseType<UserProfileResponse>(StatusCodes.Status200OK)]
15      public async Task<ActionResult<UserProfileResponse>> Get(CancellationToken ct) =>
16          Ok(await userService.GetProfileAsync(currentUser.UserId, ct));
17  
18      /// <summary>FR-04: edit my name, mobile and language.</summary>
19      [HttpPut]
20      [ProducesResponseType<UserProfileResponse>(StatusCodes.Status200OK)]
21      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
22      public async Task<ActionResult<UserProfileResponse>> Update(UpdateProfileRequest request, CancellationToken ct) =>
23          Ok(await userService.UpdateProfileAsync(currentUser.UserId, request, ct));
24  
25      /// <summary>Change my password (current password required).</summary>
26      [HttpPost("change-password")]
27      [ProducesResponseType(StatusCodes.Status204NoContent)]
28      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
29      public async Task<IActionResult> ChangePassword(ChangePasswordRequest request, CancellationToken ct)
30      {
31          await userService.ChangePasswordAsync(currentUser.UserId, request, ct);
32          return NoContent();
33      }
34  
35      /// <summary>FR-05: delete my account and all its data (password required).</summary>
36      [HttpDelete]
37      [ProducesResponseType(StatusCodes.Status204NoContent)]
38      [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
39      public async Task<IActionResult> Delete(DeleteAccountRequest request, CancellationToken ct)
40      {
41          await userService.DeleteAccountAsync(currentUser.UserId, request, ct);
42          return NoContent();
43      }
44  }
```

| Line(s) | Explanation |
|---|---|
| 1–3 | Imports `Microsoft.AspNetCore.Mvc` so its types can be used without the full name. |
| 5 | File-scoped namespace `VoltSight.Api.Controllers`; it matches the folder the file is in. |
| 7 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 8 | Automatic 400 for invalid DTOs and automatic JSON body binding. |
| 9 | No `{id}` in the route, so it is impossible to request another user's data. |
| 10 | Two interfaces injected. No `[AllowAnonymous]`: the fallback policy requires a token for every action. |
| 12 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 13 | `GET /api/users/me`. |
| 14 | Documents a possible **200 OK** response with a `UserProfileResponse` body, for OpenAPI/Scalar. |
| 15 | Method `Get`. |
| 16 | User id from the token. |
| 18 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 19 | `PUT /api/users/me`. |
| 20 | Documents a possible **200 OK** response with a `UserProfileResponse` body, for OpenAPI/Scalar. |
| 21 | Documents a possible **400 BadRequest** response with a `ProblemDetails` body, for OpenAPI/Scalar. |
| 22 | Method `Update`. |
| 23 | Returns the updated profile. |
| 25 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 26 | `POST /api/users/me/change-password`. |
| 27 | Documents a possible **204 NoContent** response (no body). |
| 28 | Documents a possible **400 BadRequest** response with a `ProblemDetails` body, for OpenAPI/Scalar. |
| 29 | Method `ChangePassword`. |
| 31 | 400 if the current password is wrong. |
| 32 | **204 No Content**: success, nothing to return. |
| 35 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 36 | `DELETE /api/users/me` with a JSON body containing the password. |
| 37 | Documents a possible **204 NoContent** response (no body). |
| 38 | Documents a possible **400 BadRequest** response with a `ProblemDetails` body, for OpenAPI/Scalar. |
| 39 | Method `Delete`. |
| 41 | Deletes the account and all data; 204 on success. |
| 42 | **204 No Content**: success, nothing to return. |

### `voltsight/Controllers/HealthController.cs`

**HealthController (one attribute added).** Database health check from Step 0. Step 1 added `[AllowAnonymous]` (line marked **New**).

```csharp
 1  using Microsoft.AspNetCore.Mvc;
 2  using VoltSight.Core.Constants;
 3  using VoltSight.Core.Services;
 4  
 5  namespace VoltSight.Api.Controllers;
 6  
 7  [ApiController]
 8  [Route("api/[controller]")]
 9  [Microsoft.AspNetCore.Authorization.AllowAnonymous]
10  public class HealthController(ISubscriberCategoryService categories) : ControllerBase
11  {
12      /// <summary>Checks the database connection and that the seed categories exist.</summary>
13      [HttpGet("db")]
14      public async Task<IActionResult> Database(CancellationToken ct)
15      {
16          var list = await categories.GetAllAsync(ct);
17          return Ok(new
18          {
19              status = "connected",
20              categories = list.Select(c => c.CategoryCode),
21              hasSubsidized = list.Any(c => c.CategoryCode == SubscriberCategories.Subsidized),
22          });
23      }
24  }
```

| Line(s) | Explanation |
|---|---|
| 1 | Controller base types and attributes. |
| 2 | `SubscriberCategories`. |
| 3 | `ISubscriberCategoryService`. |
| 5 | File-scoped namespace `VoltSight.Api.Controllers`; it matches the folder the file is in. |
| 7 | Standard API controller behaviour. |
| 8 | `[controller]` = class name without “Controller” → `/api/health`. |
| 9 | **New.** Everything now requires login by default; the health check must stay public. |
| 10 | Depends on the service interface only. |
| 12 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 13 | `GET /api/health/db`. |
| 14 | Method `Database`. |
| 16 | Reads `subscriber_category`: proves the API reaches PostgreSQL. |
| 17 | 200 with an anonymous object: |
| 19 | Fixed text confirming the connection. |
| 20 | The 3 category codes. |
| 21 | True if the seed data is present. |

### `voltsight/Middleware/ExceptionHandlingMiddleware.cs`

**ExceptionHandlingMiddleware (one line added).** Global error handler from Step 0. Step 1 added the `UnauthorizedException` → 401 mapping (line marked **New**).

```csharp
 1  using Microsoft.AspNetCore.Mvc;
 2  using Microsoft.EntityFrameworkCore;
 3  using Npgsql;
 4  using VoltSight.Core.Exceptions;
 5  
 6  namespace VoltSight.Api.Middleware;
 7  
 8  /// <summary>Turns exceptions into RFC 7807 problem responses with the right status code.</summary>
 9  public class ExceptionHandlingMiddleware(RequestDelegate next, ILogger<ExceptionHandlingMiddleware> logger)
10  {
11      public async Task InvokeAsync(HttpContext context)
12      {
13          try
14          {
15              await next(context);
16          }
17          catch (Exception ex)
18          {
19              var (status, title) = ex switch
20              {
21                  NotFoundException => (StatusCodes.Status404NotFound, "Not found"),
22                  BusinessRuleException => (StatusCodes.Status400BadRequest, "Business rule violated"),
23                  ConflictException => (StatusCodes.Status409Conflict, "Conflict"),
24                  ForbiddenException => (StatusCodes.Status403Forbidden, "Forbidden"),
25                  UnauthorizedException => (StatusCodes.Status401Unauthorized, "Unauthorized"),
26                  // Database triggers and CHECK constraints raise these (e.g. a decreasing reading).
27                  DbUpdateException { InnerException: PostgresException pg } when pg.SqlState is "P0001" or "23514"
28                      => (StatusCodes.Status400BadRequest, "Business rule violated"),
29                  DbUpdateException { InnerException: PostgresException { SqlState: "23505" } }
30                      => (StatusCodes.Status409Conflict, "Conflict"),
31                  _ => (StatusCodes.Status500InternalServerError, "Server error"),
32              };
33  
34              if (status == StatusCodes.Status500InternalServerError)
35                  logger.LogError(ex, "Unhandled exception");
36  
37              var detail = ex switch
38              {
39                  DbUpdateException { InnerException: PostgresException pg } when status != 500 => pg.MessageText,
40                  _ when status != 500 => ex.Message,
41                  _ => "An unexpected error occurred.",
42              };
43  
44              context.Response.StatusCode = status;
45              await context.Response.WriteAsJsonAsync(new ProblemDetails
46              {
47                  Status = status,
48                  Title = title,
49                  Detail = detail,
50                  Instance = context.Request.Path,
51              });
52          }
53      }
54  }
```

| Line(s) | Explanation |
|---|---|
| 1 | `ProblemDetails`. |
| 2 | `DbUpdateException`. |
| 3 | `PostgresException` (carries the SQLSTATE code). |
| 4 | The 5 Core exception types. |
| 6 | File-scoped namespace `VoltSight.Api.Middleware`; it matches the folder the file is in. |
| 8 | XML documentation comment for the member below (shown by IntelliSense and in OpenAPI). |
| 9 | `next` = the rest of the pipeline; `logger` writes errors. |
| 11 | Called for every request. |
| 13 | Start of the protected block. |
| 15 | Run everything after this middleware. |
| 17 | Anything thrown later lands here. |
| 19 | Switch expression: exception type → (status, title). |
| 21 | 404. |
| 22 | 400. |
| 23 | 409. |
| 24 | 403. |
| 25 | **New in Step 1:** 401 (wrong credentials, no valid user). |
| 26 | Comment for the two database cases below. |
| 27 | PostgreSQL `RAISE EXCEPTION` (P0001) from a trigger, or a CHECK violation (23514)… |
| 28 | …→ 400. |
| 29 | Unique violation (e.g. same email in a race)… |
| 30 | …→ 409. |
| 31 | Anything else → 500. |
| 34 | Only unexpected errors… |
| 35 | …are logged with the full stack trace. |
| 37 | Message shown to the client: |
| 39 | the trigger's own message for database rule errors, |
| 40 | the exception's message for known errors, |
| 41 | a generic text for 500s, so internal details never leak. |
| 44 | Set the HTTP status. |
| 45 | Write RFC 7807 JSON: |
| 47 | HTTP status in the body. |
| 48 | Short category, e.g. “Conflict”. |
| 49 | The readable message. |
| 50 | Which URL failed. |

### `voltsight/Program.cs`

**Program.cs (rewritten).** The application start-up. Order of the middleware matters; each line is explained.

```csharp
 1  using Scalar.AspNetCore;
 2  using VoltSight.Api.Extensions;
 3  using VoltSight.Api.Middleware;
 4  using VoltSight.Infrastructure;
 5  
 6  var builder = WebApplication.CreateBuilder(args);
 7  
 8  builder.Services.AddControllers();
 9  builder.Services.AddOpenApiWithBearer();
10  builder.Services.AddInfrastructure(builder.Configuration);
11  builder.Services.AddJwtAuthentication(builder.Configuration);
12  builder.Services.AddAuthRateLimiting();
13  
14  var app = builder.Build();
15  
16  app.UseMiddleware<ExceptionHandlingMiddleware>();
17  
18  if (app.Environment.IsDevelopment())
19  {
20      app.MapOpenApi().AllowAnonymous();
21      app.MapScalarApiReference().AllowAnonymous(); // API test UI at /scalar
22  }
23  else
24  {
25      app.UseHsts(); // NFR-03: browsers must use HTTPS
26  }
27  
28  app.UseHttpsRedirection();
29  app.UseAuthentication();
30  app.UseAuthorization();
31  app.UseRateLimiter();
32  app.MapControllers();
33  
34  app.Run();
```

| Line(s) | Explanation |
|---|---|
| 1 | `MapScalarApiReference`. |
| 2 | **New**: the 3 extension classes. |
| 3 | Imports `VoltSight.Api.Middleware` so its types can be used without the full name. |
| 4 | `AddInfrastructure`. |
| 6 | Loads `appsettings.json`, `appsettings.Development.json`, **user secrets** (in Development) and environment variables, in that order. |
| 8 | Registers MVC controllers. |
| 9 | **Changed**: OpenAPI document with the Bearer scheme. |
| 10 | DbContext, 21 repositories, 21 services, and now the auth services. |
| 11 | **New**: token validation + login-required-by-default. |
| 12 | **New**: the `auth` rate-limit policy. |
| 14 | Builds the app; in Development it also validates every DI registration and the `JwtSettings`. |
| 16 | **First** in the pipeline, so it catches exceptions from everything after it. |
| 18 | Only when running locally (Development environment): |
| 20 | `/openapi/v1.json`. `AllowAnonymous()` is required now, otherwise the fallback policy would hide the docs behind login. |
| 21 | `/scalar` test page, also public. |
| 23 | In production… |
| 25 | …NFR-03: tells browsers to always use HTTPS for this site. |
| 28 | Redirects HTTP to HTTPS. |
| 29 | **New.** Reads and validates the Bearer token, and fills `HttpContext.User`. |
| 30 | **New.** Applies `[AllowAnonymous]`, `[Authorize]` and the fallback policy. Must come after authentication. |
| 31 | **New.** Applies `[EnableRateLimiting]`. Placed after authorization so the endpoint's policy is known. |
| 32 | Connects routes to controller actions. |
| 34 | Starts listening. |


---

## 14. Next step

**Step 2: Meters, household profile and lookup data (FR-06, FR-07, FR-08)**

| FR | Feature |
|---|---|
| FR-06 | Add, edit and delete meters (number, company, governorate, category) |
| FR-07 | Allow only one subsidized meter per user |
| FR-08 | Household profile per meter (occupants, area, AC, heating, water heater) |
| — | Lookup endpoints: governorates, distribution companies, subscriber categories (for the app's dropdowns) |
| — | Ownership check: a user can only see and change their own meters (403 otherwise) |
