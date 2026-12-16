namespace VoltSight.Core.Validation;

/// <summary>Shared input rules used by the request DTOs.</summary>
public static class ValidationPatterns
{
    /// <summary>Jordanian mobile: 07X XXXXXXX or +9627X XXXXXXX, where X after 7 is 7, 8 or 9.</summary>
    public const string JordanMobile = @"^(\+9627|07)[789]\d{7}$";
    public const string JordanMobileMessage = "Mobile must be a Jordanian number, e.g. 0791234567 or +962791234567.";

    /// <summary>At least one letter and one digit (length is checked separately).</summary>
    public const string Password = @"^(?=.*[A-Za-z])(?=.*\d).+$";
    public const string PasswordMessage = "Password must contain at least one letter and one digit.";

    public const string Language = "^(ar|en)$";
    public const string LanguageMessage = "Language must be 'ar' or 'en'.";

    /// <summary>Also a folder name, so no slashes and no dot at the start or end.</summary>
    public const string ModelName = "^[A-Za-z0-9]([A-Za-z0-9._-]*[A-Za-z0-9])?$";
    public const string ModelNameMessage = "Name may contain letters, digits, '.', '_' and '-', and must start and end with a letter or digit.";

    /// <summary>The characters Firebase uses in device tokens. The token is also part of an address.</summary>
    public const string FcmToken = "^[A-Za-z0-9_:.-]+$";
    public const string FcmTokenMessage = "The device token is not valid.";
}
