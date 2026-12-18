namespace VoltSight.Core.Constants;

/// <summary>Values of "code" in error responses. Part of the API contract: never rename one.</summary>
public static class ErrorCodes
{
    public const string NotFound = "NOT_FOUND";

    // Step 1: accounts
    public const string ConsentRequired = "CONSENT_REQUIRED";
    public const string EmailTaken = "EMAIL_TAKEN";
    public const string InvalidCredentials = "INVALID_CREDENTIALS";
    public const string AccountDisabled = "ACCOUNT_DISABLED";
    public const string InvalidResetCode = "INVALID_RESET_CODE";
    public const string WrongPassword = "WRONG_PASSWORD";

    // Step 2: meters
    public const string MeterNotFound = "METER_NOT_FOUND";
    public const string HouseholdProfileNotFound = "HOUSEHOLD_PROFILE_NOT_FOUND";
    public const string MeterNumberTaken = "METER_NUMBER_TAKEN";
    public const string SubsidizedMeterExists = "SUBSIDIZED_METER_EXISTS";
    public const string InvalidReference = "INVALID_REFERENCE";

    // Step 3: readings
    public const string ReadingNotFound = "READING_NOT_FOUND";
    public const string ReadingDecreased = "READING_DECREASED";
    public const string ReadingAboveNext = "READING_ABOVE_NEXT";
    public const string ReadingInFuture = "READING_IN_FUTURE";
    public const string ReadingTooOld = "READING_TOO_OLD";
    public const string ReadingDuplicateTime = "READING_DUPLICATE_TIME";
    public const string ReadingMarksReplacement = "READING_MARKS_REPLACEMENT";
    public const string MeterNotSimulated = "METER_NOT_SIMULATED";
    public const string ReadingsUpToDate = "READINGS_UP_TO_DATE";
    public const string InvalidDateRange = "INVALID_DATE_RANGE";

    // Step 4: bills and tariffs
    public const string NoActiveTariff = "NO_ACTIVE_TARIFF";
    public const string BillNotFound = "BILL_NOT_FOUND";
    public const string TariffNotFound = "TARIFF_NOT_FOUND";
    public const string TariffNotDraft = "TARIFF_NOT_DRAFT";
    public const string TariffNotTested = "TARIFF_NOT_TESTED";
    public const string TariffTestFailed = "TARIFF_TEST_FAILED";
    public const string TariffOverlap = "TARIFF_OVERLAP";

    // Step 5: analytics
    public const string NotEnoughData = "NOT_ENOUGH_DATA";

    // Step 6: forecast models
    public const string ModelNotFound = "MODEL_NOT_FOUND";
    public const string ModelNameTaken = "MODEL_NAME_TAKEN";
    public const string ModelFilesInvalid = "MODEL_FILES_INVALID";

    // Step 7: alerts and notifications
    public const string RuleNotFound = "RULE_NOT_FOUND";
    public const string RuleExists = "RULE_EXISTS";
    public const string InvalidThreshold = "INVALID_THRESHOLD";
    public const string NotificationNotFound = "NOTIFICATION_NOT_FOUND";

    // Step 8: appliances
    public const string ApplianceNotFound = "APPLIANCE_NOT_FOUND";
    public const string ApplianceReferenceNotFound = "APPLIANCE_REFERENCE_NOT_FOUND";
    public const string ApplianceReferenceExists = "APPLIANCE_REFERENCE_EXISTS";

    // Step 9: meter simulator
    public const string InvalidDeviceKey = "INVALID_DEVICE_KEY";
}
