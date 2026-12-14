namespace VoltSight.Core.Entities;

/// <summary>The report's USER entity (table app_user; "user" is reserved in PostgreSQL).</summary>
public class AppUser
{
    public long UserId { get; set; }
    public string FullName { get; set; } = null!;
    public string Email { get; set; } = null!;
    public string Mobile { get; set; } = null!;
    public string PasswordHash { get; set; } = null!;
    public string Role { get; set; } = Constants.UserRoles.User;
    public string Language { get; set; } = Constants.Languages.Arabic;
    public DateTimeOffset ConsentAt { get; set; }
    public bool IsActive { get; set; } = true;

    public ICollection<Meter> Meters { get; set; } = new List<Meter>();
    public ICollection<Notification> Notifications { get; set; } = new List<Notification>();
}
