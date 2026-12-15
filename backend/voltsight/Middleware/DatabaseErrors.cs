using Npgsql;
using VoltSight.Core.Constants;

namespace VoltSight.Api.Middleware;

/// <summary>
/// Translates PostgreSQL errors into safe API errors. The services check these rules first;
/// this only runs when two requests arrive at the same moment, or when a trigger refuses a row.
/// </summary>
public static class DatabaseErrors
{
    public sealed record ApiError(int Status, string Title, string Detail, string? Code = null);

    /// <summary>Returns null when the error is not an expected one (→ 500).</summary>
    public static ApiError? Translate(PostgresException pg) => pg.SqlState switch
    {
        PostgresErrorCodes.UniqueViolation => pg.ConstraintName switch
        {
            "app_user_email_key" => Conflict("An account with this email already exists.", ErrorCodes.EmailTaken),
            "meter_company_id_meter_number_key" => Conflict("This meter number is already registered for this company.", ErrorCodes.MeterNumberTaken),
            "one_subsidized_meter_per_user" => Conflict("You already have a subsidized meter.", ErrorCodes.SubsidizedMeterExists),
            _ => Conflict("This data already exists."),
        },
        PostgresErrorCodes.ExclusionViolation => Conflict("The dates overlap another published tariff.", ErrorCodes.TariffOverlap),
        PostgresErrorCodes.ForeignKeyViolation => Conflict("The request refers to data that does not exist.", ErrorCodes.InvalidReference),
        PostgresErrorCodes.CheckViolation => Rule("A value is outside the allowed range."),
        // RAISE EXCEPTION in our own triggers (e.g. a decreasing reading): the text is written for users.
        PostgresErrorCodes.RaiseException => Rule(pg.MessageText),
        _ => null,
    };

    private static ApiError Conflict(string detail, string? code = null) =>
        new(StatusCodes.Status409Conflict, "Conflict", detail, code);

    private static ApiError Rule(string detail) =>
        new(StatusCodes.Status400BadRequest, "Business rule violated", detail);
}
