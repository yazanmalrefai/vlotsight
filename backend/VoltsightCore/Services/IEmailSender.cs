namespace VoltSight.Core.Services;

/// <summary>Sends emails (password reset). The development version only writes to the log.</summary>
public interface IEmailSender
{
    Task SendAsync(string toEmail, string subject, string body, CancellationToken ct = default);
}
