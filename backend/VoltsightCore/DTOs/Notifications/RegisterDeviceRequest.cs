using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Constants;
using VoltSight.Core.Validation;

namespace VoltSight.Core.DTOs.Notifications;

/// <summary>FR-22: the phone that should receive push notifications.</summary>
public class RegisterDeviceRequest
{
    /// <summary>The token that Firebase Cloud Messaging gave to the app.</summary>
    [Required, StringLength(1000), RegularExpression(ValidationPatterns.FcmToken, ErrorMessage = ValidationPatterns.FcmTokenMessage)]
    public string FcmToken { get; set; } = null!;

    [Required, AllowedValues(DevicePlatforms.Android, DevicePlatforms.Ios, ErrorMessage = "Platform must be ANDROID or IOS.")]
    public string Platform { get; set; } = null!;
}
