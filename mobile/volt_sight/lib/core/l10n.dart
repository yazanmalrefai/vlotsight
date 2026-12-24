import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import 'api/api_error.dart';

export '../l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}

/// Text to show the user for an [ApiError], in the app's language.
/// Known codes are translated; anything else falls back to the server's `detail`.
String errorText(BuildContext context, Object error) {
  final l = context.l10n;
  if (error is! ApiError) return l.errServer;

  if (error.isOffline) return l.errOffline;
  switch (error.code) {
    case 'INVALID_CREDENTIALS':
      return l.errInvalidCredentials;
    case 'ACCOUNT_DISABLED':
      return l.errAccountDisabled;
    case 'EMAIL_TAKEN':
      return l.errEmailTaken;
    case 'CONSENT_REQUIRED':
      return l.errConsentRequired;
    case 'INVALID_RESET_CODE':
      return l.errInvalidResetCode;
    case 'WRONG_PASSWORD':
      return l.errWrongPassword;
    case 'NOT_FOUND':
      return l.errNotFound;
  }
  if (error.status == 429) return l.errTooMany;
  if (error.status == 401 && error.message.isEmpty) return l.errSession;
  if (error.status >= 500) return l.errServer;
  if (error.fieldErrors.isNotEmpty) return error.fieldErrors.values.first.first;
  return error.message.isNotEmpty ? error.message : l.errServer;
}
