using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Validation;

namespace VoltSight.Core.DTOs.Users;

/// <summary>FR-04: editable profile fields. Email is the login name and is not changed here.</summary>
public class UpdateProfileRequest
{
    [Required, StringLength(150, MinimumLength = 2)]
    public string FullName { get; set; } = null!;

    [Required, RegularExpression(ValidationPatterns.JordanMobile, ErrorMessage = ValidationPatterns.JordanMobileMessage)]
    public string Mobile { get; set; } = null!;

    [Required, RegularExpression(ValidationPatterns.Language, ErrorMessage = ValidationPatterns.LanguageMessage)]
    public string Language { get; set; } = null!;
}
