using System.Threading.RateLimiting;

namespace VoltSight.Api.Extensions;

public static class RateLimitingExtensions
{
    /// <summary>Name of the policy applied to login, register and password-reset endpoints.</summary>
    public const string AuthPolicy = "auth";

    /// <summary>Auth: each IP address may send 10 requests per minute, to slow down password guessing.</summary>
    public static IServiceCollection AddApiRateLimiting(this IServiceCollection services)
    {
        services.AddRateLimiter(options =>
        {
            options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
            options.AddPolicy(AuthPolicy, httpContext =>
                RateLimitPartition.GetFixedWindowLimiter(
                    partitionKey: httpContext.Connection.RemoteIpAddress?.ToString() ?? "unknown",
                    factory: _ => new FixedWindowRateLimiterOptions
                    {
                        PermitLimit = 10,
                        Window = TimeSpan.FromMinutes(1),
                        QueueLimit = 0,
                    }));
        });
        return services;
    }
}
