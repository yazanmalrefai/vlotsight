using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Validation;

namespace VoltSight.Core.DTOs.Auth;

/// <summary>FR-03: set a new password using the token from the reset email.</summary>
public class ResetPasswordRequest
{
    [Required]
    public string Token { get; set; } = null!;

    [Required, StringLength(64, MinimumLength = 8),
     RegularExpression(ValidationPatterns.Password, ErrorMessage = ValidationPatterns.PasswordMessage)]
    public string NewPassword { get; set; } = null!;
}
