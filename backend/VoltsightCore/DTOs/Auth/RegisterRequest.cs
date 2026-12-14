using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Validation;

namespace VoltSight.Core.DTOs.Auth;

/// <summary>FR-01 / FR-02 / UC-01: data needed to create an account.</summary>
public class RegisterRequest
{
    [Required, StringLength(150, MinimumLength = 2)]
    public string FullName { get; set; } = null!;

    [Required, EmailAddress, StringLength(255)]
    public string Email { get; set; } = null!;

    [Required, RegularExpression(ValidationPatterns.JordanMobile, ErrorMessage = ValidationPatterns.JordanMobileMessage)]
    public string Mobile { get; set; } = null!;

    [Required, StringLength(64, MinimumLength = 8),
     RegularExpression(ValidationPatterns.Password, ErrorMessage = ValidationPatterns.PasswordMessage)]
    public string Password { get; set; } = null!;

    [RegularExpression(ValidationPatterns.Language, ErrorMessage = ValidationPatterns.LanguageMessage)]
    public string Language { get; set; } = Constants.Languages.Arabic;

    /// <summary>FR-02: must be true, otherwise no account is created.</summary>
    public bool AcceptPrivacyNotice { get; set; }
}
