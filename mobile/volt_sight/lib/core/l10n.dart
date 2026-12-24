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
    case 'METER_NUMBER_TAKEN':
      return l.errMeterNumberTaken;
    case 'SUBSIDIZED_METER_EXISTS':
      return l.errSubsidizedExists;
    case 'INVALID_REFERENCE':
      return l.errInvalidReference;
    case 'METER_NOT_FOUND':
      return l.errMeterNotFound;
    case 'NO_ACTIVE_TARIFF':
      return l.errNoTariff;
    case 'READINGS_UP_TO_DATE':
      return l.errReadingsUpToDate;
    case 'METER_NOT_SIMULATED':
      return l.errMeterNotSimulated;
    case 'INVALID_DATE_RANGE':
      return l.errInvalidDateRange;
    case 'BILL_NOT_FOUND':
      return l.errBillNotFound;
  }
  if (error.status == 429) return l.errTooMany;
  if (error.status == 401 && error.message.isEmpty) return l.errSession;
  if (error.status >= 500) return l.errServer;
  if (error.fieldErrors.isNotEmpty) return error.fieldErrors.values.first.first;
  return error.message.isNotEmpty ? error.message : l.errServer;
}

/// Category name from its code (SUBSIDIZED, NON_SUBSIDIZED, SERVICE_METER).
String categoryName(AppLocalizations l, String code) => switch (code) {
      'SUBSIDIZED' => l.catSubsidized,
      'NON_SUBSIDIZED' => l.catNonSubsidized,
      'SERVICE_METER' => l.catService,
      _ => code,
    };

/// The API has company names in English only, so they are translated here.
String companyName(AppLocalizations l, String code, String fallback) => switch (code) {
      'JEPCO' => l.companyJEPCO,
      'IDECO' => l.companyIDECO,
      'EDCO' => l.companyEDCO,
      _ => fallback,
    };
