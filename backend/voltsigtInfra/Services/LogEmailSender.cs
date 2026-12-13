using Microsoft.Extensions.Logging;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

/// <summary>
/// Development email sender: writes the email to the console log instead of sending it.
/// Replace with an SMTP implementation of IEmailSender for production; nothing else changes.
/// </summary>
public class LogEmailSender(ILogger<LogEmailSender> logger) : IEmailSender
{
    public Task SendAsync(string toEmail, string subject, string body, CancellationToken ct = default)
    {
        logger.LogInformation("EMAIL to {To} | {Subject}\n{Body}", toEmail, subject, body);
        return Task.CompletedTask;
    }
}
