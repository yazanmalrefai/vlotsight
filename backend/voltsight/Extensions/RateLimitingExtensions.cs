using System.Threading.RateLimiting;

namespace VoltSight.Api.Extensions;

public static class RateLimitingExtensions
{
    /// <summary>Name of the policy applied to login, register and password-reset endpoints.</summary>
    public const string AuthPolicy = "auth";

    /// <summary>Name of the policy applied to the meter simulator's endpoint.</summary>
    public const string DevicePolicy = "device";

    /// <summary>The header with the meter simulator's device key.</summary>
    public const string DeviceKeyHeader = "X-Device-Key";

    /// <summary>
    /// Auth: each IP address may send 10 requests per minute, to slow down password guessing.
    /// Device: each device key may send 60 requests per minute (the simulator needs one per hour).
    /// </summary>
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
            options.AddPolicy(DevicePolicy, httpContext =>
                RateLimitPartition.GetFixedWindowLimiter(
                    partitionKey: httpContext.Request.Headers[DeviceKeyHeader].ToString() is { Length: > 0 } key
                        ? "key:" + key
                        : "ip:" + (httpContext.Connection.RemoteIpAddress?.ToString() ?? "unknown"),
                    factory: _ => new FixedWindowRateLimiterOptions
                    {
                        PermitLimit = 60,
                        Window = TimeSpan.FromMinutes(1),
                        QueueLimit = 0,
                    }));
        });
        return services;
    }
}
