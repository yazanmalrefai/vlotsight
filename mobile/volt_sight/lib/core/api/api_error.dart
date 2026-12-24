/// An error answer from the API (RFC 7807 ProblemDetails), or no answer at all.
class ApiError implements Exception {
  /// HTTP status. 0 means the server could not be reached.
  final int status;

  /// `detail` (or `title`) from the server, in English. May be empty.
  final String message;

  /// Stable code to switch on, e.g. `READING_DECREASED`. Some errors have none.
  final String? code;

  /// Field validation errors, keys like `Mobile`, `Email`.
  final Map<String, List<String>> fieldErrors;

  ApiError(this.status, this.message, {this.code, this.fieldErrors = const {}});

  bool get isOffline => status == 0;

  factory ApiError.fromResponse(int status, dynamic body) {
    if (body is Map<String, dynamic>) {
      final errors = <String, List<String>>{};
      final raw = body['errors'];
      if (raw is Map<String, dynamic>) {
        raw.forEach((k, v) => errors[k] = List<String>.from(v as List));
      }
      return ApiError(
        status,
        (body['detail'] ?? body['title'] ?? '') as String,
        code: body['code'] as String?,
        fieldErrors: errors,
      );
    }
    // 401 (expired token) and 429 have no body.
    return ApiError(status, '');
  }

  @override
  String toString() => 'ApiError($status, $code, $message)';
}
