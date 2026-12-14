using System.ComponentModel.DataAnnotations;

namespace VoltSight.Core.DTOs.Auth;

/// <summary>FR-03: login credentials.</summary>
public class LoginRequest
{
    [Required, EmailAddress]
    public string Email { get; set; } = null!;

    [Required]
    public string Password { get; set; } = null!;
}
