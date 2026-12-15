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
}
