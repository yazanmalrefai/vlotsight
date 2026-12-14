# VoltSight API Contract (for the Flutter app)

| | |
|---|---|
| **Version** | 1.0.0 (Step 1: accounts & authentication) |
| **Date** | 14 December 2026 |
| **Machine-readable spec** | [`openapi.json`](openapi.json) (OpenAPI 3.1, generated from the running API) |
| **Live docs (while the API runs)** | `http://localhost:5254/scalar` |

This file lists every endpoint the app can call today, with the exact JSON it sends and receives, the errors to handle, and ready-to-use Dart models. New endpoints (meters, readings, bills, alerts…) will be added here as each backend step is finished.

---

## 1. Connection

| Where the app runs | Base URL |
|---|---|
| Android emulator | `http://10.0.2.2:5254` |
| iOS simulator, Flutter web, desktop | `http://localhost:5254` |
| Real phone on the same Wi-Fi | `http://<PC's IP address>:5254` (the API must be started with that address allowed) |

- All bodies are **JSON** (`Content-Type: application/json`).
- Field names are **camelCase** (`fullName`, `accessToken`).
- Dates are **ISO 8601 with offset**, e.g. `"2026-12-14T10:00:00+00:00"`. Use `DateTime.parse(...)`.
- IDs are JSON **numbers** (64-bit). Use Dart `int`.
- For Android with `http://` during development, allow cleartext traffic: `android:usesCleartextTraffic="true"` in `AndroidManifest.xml` (debug only).

---

## 2. Authentication

1. Call **register** or **login**. The response contains `accessToken` and `expiresAt`.
2. Store the token securely (e.g. `flutter_secure_storage`).
3. Send it on **every** other request:
   ```
   Authorization: Bearer <accessToken>
   ```
4. The token is valid for **60 minutes** (`expiresAt`). After that, or after a **401**, send the user to the login screen.
5. **Logout:** call `POST /api/auth/logout` (the token stops working on the server), then delete it from storage.

There is no refresh token yet: the user logs in again when the token expires.

**Public endpoints (no token):** register, login, forgot-password, reset-password, health.
**Every other endpoint requires the token.**

---

## 3. Endpoints summary

| # | Method | Path | Token | Request body | Success |
|---|---|---|---|---|---|
| 1 | POST | `/api/auth/register` | No | `RegisterRequest` | **201** `AuthResponse` |
| 2 | POST | `/api/auth/login` | No | `LoginRequest` | **200** `AuthResponse` |
| 3 | POST | `/api/auth/logout` | **Yes** | — | **204** |
| 4 | POST | `/api/auth/forgot-password` | No | `ForgotPasswordRequest` | **202** |
| 5 | POST | `/api/auth/reset-password` | No | `ResetPasswordRequest` | **204** |
| 6 | GET | `/api/users/me` | **Yes** | — | **200** `UserProfile` |
| 7 | PUT | `/api/users/me` | **Yes** | `UpdateProfileRequest` | **200** `UserProfile` |
| 8 | POST | `/api/users/me/change-password` | **Yes** | `ChangePasswordRequest` | **204** |
| 9 | DELETE | `/api/users/me` | **Yes** | `DeleteAccountRequest` | **204** |
| 10 | GET | `/api/health/db` | No | — | **200** |

`204` and `202` responses have **no body**.

---

## 4. Endpoints in detail

### 4.1 Register — `POST /api/auth/register`

Creates an account and logs the user in. The privacy-notice checkbox must be ticked.

**Request**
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

| Field | Type | Required | Rules |
|---|---|---|---|
| `fullName` | string | yes | 2–150 characters |
| `email` | string | yes | valid email, max 255. Case does not matter (`Ali@X.com` = `ali@x.com`) |
| `mobile` | string | yes | Jordanian: `07[7/8/9]XXXXXXX` or `+9627[7/8/9]XXXXXXX` |
| `password` | string | yes | 8–64 characters, at least one letter and one digit |
| `language` | string | no | `"ar"` (default) or `"en"` |
| `acceptPrivacyNotice` | bool | yes | must be `true` |

**Response 201**
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresAt": "2026-12-14T11:00:00+00:00",
  "user": {
    "userId": 1,
    "fullName": "Yamen Albashaireh",
    "email": "yamen@example.com",
    "mobile": "0791234567",
    "language": "ar",
    "role": "USER",
    "consentAt": "2026-12-14T10:00:00+00:00"
  }
}
```

**Errors**

| Status | When | Show the user |
|---|---|---|
| 400 (`errors`) | A field is invalid | The message under each field |
| 400 (`detail`) | `acceptPrivacyNotice` is false | "You must accept the privacy notice to create an account." |
| 409 | Email already registered | "An account with this email already exists." |
| 429 | More than 10 auth requests in a minute | "Too many attempts, try again in a minute." |

---

### 4.2 Login — `POST /api/auth/login`

**Request**
```json
{ "email": "yamen@example.com", "password": "secret123" }
```

**Response 200:** same `AuthResponse` as register.

**Errors**

| Status | `detail` |
|---|---|
| 400 | Missing/invalid email or empty password (`errors` per field) |
| 401 | "Invalid email or password." |
| 401 | "This account is disabled." |
| 429 | Too many attempts |

---

### 4.3 Logout — `POST /api/auth/logout`

Header `Authorization: Bearer <token>`. No body.
**Response 204.** The token is now rejected by the server; delete it from storage.
**401** if the token was already invalid (treat as logged out anyway).

---

### 4.4 Forgot password — `POST /api/auth/forgot-password`

```json
{ "email": "yamen@example.com" }
```

**Response 202 always**, even if the email is not registered (for privacy). Show: "If this email is registered, a reset code has been sent."

> **Development note:** emails are not sent yet. The reset code appears in the API's console window (a line starting with `EMAIL to`). Ask the backend team for it while testing.

---

### 4.5 Reset password — `POST /api/auth/reset-password`

```json
{ "token": "<reset code from the email>", "newPassword": "newpass123" }
```

| Field | Rules |
|---|---|
| `token` | required; the code from the email (a long text, paste it) |
| `newPassword` | same rules as the register password |

**Response 204.** Send the user to the login screen.
**400** `detail`: "The reset code is invalid or has expired." (also when the code was already used; codes are valid **30 minutes** and work **once**).

---

### 4.6 Get my profile — `GET /api/users/me`

Token required. **Response 200:**
```json
{
  "userId": 1,
  "fullName": "Yamen Albashaireh",
  "email": "yamen@example.com",
  "mobile": "0791234567",
  "language": "ar",
  "role": "USER",
  "consentAt": "2026-12-14T10:00:00+00:00"
}
```

| Field | Notes |
|---|---|
| `language` | `"ar"` or `"en"`: use it to set the app's locale after login |
| `role` | `"USER"` or `"ADMIN"`: show admin screens only for `ADMIN` |
| `consentAt` | When the privacy notice was accepted |

**401** no/expired token. **404** the account no longer exists (log out).

---

### 4.7 Update my profile — `PUT /api/users/me`

Token required. **All three fields are required** (send the current value for anything unchanged). Email cannot be changed.

```json
{ "fullName": "Yamen B.", "mobile": "+962781234567", "language": "en" }
```

**Response 200:** the updated `UserProfile`. **400** with `errors` if a field is invalid.

---

### 4.8 Change password — `POST /api/users/me/change-password`

Token required.
```json
{ "currentPassword": "secret123", "newPassword": "newpass123" }
```
**Response 204.** **400** `detail`: "The current password is incorrect." or field `errors`.

---

### 4.9 Delete my account — `DELETE /api/users/me`

Token required. **This DELETE has a JSON body.** Show a confirmation dialog that asks for the password.

```json
{ "password": "secret123" }
```

**Response 204:** the account and **all** its data (meters, readings, bills, alerts) are deleted, and the token stops working. Clear storage and go to the welcome screen.
**400** `detail`: "The password is incorrect."

---

### 4.10 Health — `GET /api/health/db`

No token. Useful on app start to check the server is reachable.
```json
{ "status": "connected", "categories": ["NON_SUBSIDIZED","SERVICE_METER","SUBSIDIZED"], "hasSubsidized": true }
```

---

## 5. Errors: one format for the whole API

Most errors return **ProblemDetails** JSON. Two shapes exist.

**A. Field validation (400)**: an `errors` object, one list of messages per field (field names start with a capital letter here):
```json
{
  "type": "https://tools.ietf.org/html/rfc9110#section-15.5.1",
  "title": "One or more validation errors occurred.",
  "status": 400,
  "errors": {
    "Mobile": ["Mobile must be a Jordanian number, e.g. 0791234567 or +962791234567."],
    "Password": ["Password must contain at least one letter and one digit."]
  }
}
```

**B. Business / auth errors (400, 401, 403, 404, 409)**: a readable `detail`:
```json
{
  "title": "Conflict",
  "status": 409,
  "detail": "An account with this email already exists.",
  "instance": "/api/auth/register"
}
```

| Status | Meaning | What the app should do |
|---|---|---|
| 400 | Invalid input or rule broken | Show `errors` under fields, or `detail` in a snackbar |
| 401 | Not logged in / token expired / logged out / wrong credentials | On login screen: show `detail`. Elsewhere: clear token → login screen |
| 403 | Not allowed (e.g. someone else's meter, later steps) | Show `detail` |
| 404 | Not found | Show `detail` |
| 409 | Conflict (e.g. email used) | Show `detail` |
| 429 | Too many attempts | "Try again in a minute." (**no body**) |
| 500 | Server error | "Something went wrong, try again." (`detail` is generic) |

> A **401 caused by a missing/expired token has no body**. Only the login endpoint's 401 has a `detail`.

---

## 6. Dart models

Plain Dart, no code generation needed.

```dart
class UserProfile {
  final int userId;
  final String fullName;
  final String email;
  final String mobile;
  final String language; // "ar" | "en"
  final String role;     // "USER" | "ADMIN"
  final DateTime consentAt;

  UserProfile({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.language,
    required this.role,
    required this.consentAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        userId: (j['userId'] as num).toInt(),
        fullName: j['fullName'] as String,
        email: j['email'] as String,
        mobile: j['mobile'] as String,
        language: j['language'] as String,
        role: j['role'] as String,
        consentAt: DateTime.parse(j['consentAt'] as String),
      );

  bool get isAdmin => role == 'ADMIN';
}

class AuthResponse {
  final String accessToken;
  final DateTime expiresAt;
  final UserProfile user;

  AuthResponse({required this.accessToken, required this.expiresAt, required this.user});

  factory AuthResponse.fromJson(Map<String, dynamic> j) => AuthResponse(
        accessToken: j['accessToken'] as String,
        expiresAt: DateTime.parse(j['expiresAt'] as String),
        user: UserProfile.fromJson(j['user'] as Map<String, dynamic>),
      );
}

class RegisterRequest {
  final String fullName, email, mobile, password, language;
  final bool acceptPrivacyNotice;

  RegisterRequest({
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.password,
    this.language = 'ar',
    required this.acceptPrivacyNotice,
  });

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'mobile': mobile,
        'password': password,
        'language': language,
        'acceptPrivacyNotice': acceptPrivacyNotice,
      };
}

class UpdateProfileRequest {
  final String fullName, mobile, language;
  UpdateProfileRequest({required this.fullName, required this.mobile, required this.language});
  Map<String, dynamic> toJson() => {'fullName': fullName, 'mobile': mobile, 'language': language};
}

/// Parsed error from any failed call.
class ApiError implements Exception {
  final int status;
  final String message;                        // detail, title, or a fallback
  final Map<String, List<String>> fieldErrors; // keys like "Mobile", "Password"

  ApiError(this.status, this.message, [this.fieldErrors = const {}]);

  factory ApiError.fromResponse(int status, dynamic body) {
    if (body is Map<String, dynamic>) {
      final errors = <String, List<String>>{};
      final raw = body['errors'];
      if (raw is Map<String, dynamic>) {
        raw.forEach((k, v) => errors[k] = List<String>.from(v as List));
      }
      final msg = (body['detail'] ?? body['title'] ?? 'Request failed') as String;
      return ApiError(status, msg, errors);
    }
    return ApiError(status, switch (status) {
      401 => 'Please log in again.',
      429 => 'Too many attempts, try again in a minute.',
      _ => 'Something went wrong, try again.',
    });
  }
}
```

### Request bodies for the small calls

```dart
{'email': email, 'password': password}                      // login
{'email': email}                                            // forgot-password
{'token': code, 'newPassword': newPassword}                 // reset-password
{'currentPassword': current, 'newPassword': newPassword}    // change-password
{'password': password}                                      // delete account
```

---

## 7. Example client (Dio)

```dart
import 'package:dio/dio.dart';

class VoltSightApi {
  VoltSightApi(String baseUrl, this._readToken)
      : _dio = Dio(BaseOptions(baseUrl: baseUrl, contentType: 'application/json')) {
    _dio.interceptors.add(InterceptorsWrapper(onRequest: (o, h) async {
      final token = await _readToken();
      if (token != null) o.headers['Authorization'] = 'Bearer $token';
      h.next(o);
    }));
  }

  final Dio _dio;
  final Future<String?> Function() _readToken;

  Future<T> _call<T>(Future<Response> Function() send, [T Function(dynamic)? parse]) async {
    try {
      final r = await send();
      return parse == null ? null as T : parse(r.data);
    } on DioException catch (e) {
      final r = e.response;
      if (r == null) throw ApiError(0, 'Cannot reach the server.');
      throw ApiError.fromResponse(r.statusCode ?? 0, r.data);
    }
  }

  Future<AuthResponse> register(RegisterRequest req) =>
      _call(() => _dio.post('/api/auth/register', data: req.toJson()), (d) => AuthResponse.fromJson(d));

  Future<AuthResponse> login(String email, String password) =>
      _call(() => _dio.post('/api/auth/login', data: {'email': email, 'password': password}),
          (d) => AuthResponse.fromJson(d));

  Future<void> logout() => _call(() => _dio.post('/api/auth/logout'));

  Future<void> forgotPassword(String email) =>
      _call(() => _dio.post('/api/auth/forgot-password', data: {'email': email}));

  Future<void> resetPassword(String code, String newPassword) =>
      _call(() => _dio.post('/api/auth/reset-password', data: {'token': code, 'newPassword': newPassword}));

  Future<UserProfile> me() => _call(() => _dio.get('/api/users/me'), (d) => UserProfile.fromJson(d));

  Future<UserProfile> updateMe(UpdateProfileRequest req) =>
      _call(() => _dio.put('/api/users/me', data: req.toJson()), (d) => UserProfile.fromJson(d));

  Future<void> changePassword(String current, String next) => _call(() => _dio
      .post('/api/users/me/change-password', data: {'currentPassword': current, 'newPassword': next}));

  Future<void> deleteAccount(String password) =>
      _call(() => _dio.delete('/api/users/me', data: {'password': password}));
}
```

Handle a `401` from any call except login by clearing the stored token and opening the login screen.

---

## 8. Client-side validation (same rules as the server)

Validating in the app gives instant feedback; the server checks again anyway.

```dart
final jordanMobile = RegExp(r'^(\+9627|07)[789]\d{7}$');
final strongPassword = RegExp(r'^(?=.*[A-Za-z])(?=.*\d).+$'); // plus length 8–64

String? validateMobile(String v) =>
    jordanMobile.hasMatch(v.trim()) ? null : 'Enter a Jordanian mobile, e.g. 0791234567';

String? validatePassword(String v) =>
    v.length < 8 || v.length > 64 || !strongPassword.hasMatch(v)
        ? '8–64 characters, with a letter and a digit'
        : null;
```

---

## 9. Generating code from `openapi.json` (optional)

Instead of writing models by hand, the team can generate a Dart client:

```
dart pub global activate openapi_generator_cli   # or use the openapi-generator Docker image
openapi-generator generate -i openapi.json -g dart-dio -o lib/api
```

Regenerate whenever this contract version changes.

---

## 10. Coming next (not available yet)

| Backend step | Endpoints (planned) |
|---|---|
| 2 | Meters, household profile, lists of governorates / companies / categories |
| 3 | Meter readings and daily consumption |
| 4 | Bill estimate with tier breakdown, kWh left before the next tier |
| 5 | Charts: daily / monthly / yearly, period comparison |
| 6 | Month-end forecast with low–high range |
| 7 | Alert rules and notifications |
| 8 | Appliances, admin data |

Each will be added to this file and to `openapi.json` when finished.

---

## 11. Changelog

| Version | Date | Change |
|---|---|---|
| 1.0.0 | 2026-12-14 | First version: accounts & authentication (10 endpoints) |
