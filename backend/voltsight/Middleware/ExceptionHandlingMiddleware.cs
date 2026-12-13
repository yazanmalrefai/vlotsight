using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using VoltSight.Core.Exceptions;

namespace VoltSight.Api.Middleware;

/// <summary>Turns exceptions into RFC 7807 problem responses with the right status code.</summary>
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
            var (status, title) = ex switch
            {
                NotFoundException => (StatusCodes.Status404NotFound, "Not found"),
                BusinessRuleException => (StatusCodes.Status400BadRequest, "Business rule violated"),
                ConflictException => (StatusCodes.Status409Conflict, "Conflict"),
                ForbiddenException => (StatusCodes.Status403Forbidden, "Forbidden"),
                UnauthorizedException => (StatusCodes.Status401Unauthorized, "Unauthorized"),
                // Database triggers and CHECK constraints raise these (e.g. a decreasing reading).
                DbUpdateException { InnerException: PostgresException pg } when pg.SqlState is "P0001" or "23514"
                    => (StatusCodes.Status400BadRequest, "Business rule violated"),
                DbUpdateException { InnerException: PostgresException { SqlState: "23505" } }
                    => (StatusCodes.Status409Conflict, "Conflict"),
                _ => (StatusCodes.Status500InternalServerError, "Server error"),
            };

            if (status == StatusCodes.Status500InternalServerError)
                logger.LogError(ex, "Unhandled exception");

            var detail = ex switch
            {
                DbUpdateException { InnerException: PostgresException pg } when status != 500 => pg.MessageText,
                _ when status != 500 => ex.Message,
                _ => "An unexpected error occurred.",
            };

            context.Response.StatusCode = status;
            await context.Response.WriteAsJsonAsync(new ProblemDetails
            {
                Status = status,
                Title = title,
                Detail = detail,
                Instance = context.Request.Path,
            });
        }
    }
}
