using System.ComponentModel.DataAnnotations;

namespace VoltSight.Core.DTOs.Auth;

/// <summary>FR-03: ask for a password-reset email.</summary>
public class ForgotPasswordRequest
{
    [Required, EmailAddress]
    public string Email { get; set; } = null!;
}
