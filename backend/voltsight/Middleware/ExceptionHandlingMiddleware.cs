using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using VoltSight.Core.Exceptions;
using static VoltSight.Api.Middleware.DatabaseErrors;

namespace VoltSight.Api.Middleware;

/// <summary>Turns exceptions into RFC 7807 problem responses with the right status and a stable "code".</summary>
public class ExceptionHandlingMiddleware(RequestDelegate next, ILogger<ExceptionHandlingMiddleware> logger)
{
    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await next(context);
        }
        catch (Exception ex)
        {
            var error = ToApiError(ex);
            if (error is null)
            {
                logger.LogError(ex, "Unhandled exception");
                error = new ApiError(StatusCodes.Status500InternalServerError, "Server error", "An unexpected error occurred.");
            }

            var problem = new ProblemDetails
            {
                Status = error.Status,
                Title = error.Title,
                Detail = error.Detail,
                Instance = context.Request.Path,
            };
            if (error.Code is not null)
                problem.Extensions["code"] = error.Code;
            if (ex is AppException app)
                foreach (var (name, value) in app.Extensions)
                    problem.Extensions[name] = value;

            context.Response.StatusCode = error.Status;
            await context.Response.WriteAsJsonAsync(problem);
        }
    }

    /// <summary>Returns null for unexpected exceptions (→ 500, details only in the log).</summary>
    private static ApiError? ToApiError(Exception ex) => ex switch
    {
        NotFoundException e => new(StatusCodes.Status404NotFound, "Not found", e.Message, e.Code),
        BusinessRuleException e => new(StatusCodes.Status400BadRequest, "Business rule violated", e.Message, e.Code),
        NotEnoughDataException e => new(StatusCodes.Status422UnprocessableEntity, "Not enough data", e.Message, e.Code),
        ConflictException e => new(StatusCodes.Status409Conflict, "Conflict", e.Message, e.Code),
        ForbiddenException e => new(StatusCodes.Status403Forbidden, "Forbidden", e.Message, e.Code),
        UnauthorizedException e => new(StatusCodes.Status401Unauthorized, "Unauthorized", e.Message, e.Code),
        DbUpdateException { InnerException: PostgresException pg } => Translate(pg),
        _ => null,
    };
}
