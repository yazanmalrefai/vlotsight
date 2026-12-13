using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Validation;

namespace VoltSight.Core.DTOs.Users;

/// <summary>Change the password while logged in.</summary>
public class ChangePasswordRequest
{
    [Required]
    public string CurrentPassword { get; set; } = null!;

    [Required, StringLength(64, MinimumLength = 8),
     RegularExpression(ValidationPatterns.Password, ErrorMessage = ValidationPatterns.PasswordMessage)]
    public string NewPassword { get; set; } = null!;
}
