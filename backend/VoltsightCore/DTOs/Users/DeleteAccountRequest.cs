using System.ComponentModel.DataAnnotations;

namespace VoltSight.Core.DTOs.Users;

/// <summary>FR-05: the password is asked again so a stolen token cannot delete the account.</summary>
public class DeleteAccountRequest
{
    [Required]
    public string Password { get; set; } = null!;
}
