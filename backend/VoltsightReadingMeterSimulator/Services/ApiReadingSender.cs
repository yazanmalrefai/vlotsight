using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using VoltSight.MeterSimulator.Interfaces;
using VoltSight.MeterSimulator.Models;

namespace VoltSight.MeterSimulator.Services;

/// <summary>Sends readings to POST /api/device/readings (contract Section 13A) and turns the answer into a <see cref="SendResult"/>.</summary>
public class ApiReadingSender(HttpClient http) : IReadingSender
{
    public const string KeyHeader = "X-Device-Key";

    /// <summary>camelCase names, as the API expects and answers.</summary>
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    public async Task<SendResult> SendAsync(string deviceKey, IReadOnlyList<PendingReading> readings, CancellationToken ct = default)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, "api/device/readings")
        {
            Content = JsonContent.Create(new { readings }, options: Json),
        };
        request.Headers.Add(KeyHeader, deviceKey);

        HttpResponseMessage response;
        try
        {
            response = await http.SendAsync(request, ct);
        }
        catch (HttpRequestException e)
        {
            return new SendResult.TryLater($"no connection to the server: {e.Message}");
        }
        catch (TaskCanceledException) when (!ct.IsCancellationRequested)
        {
            return new SendResult.TryLater("the server did not answer in time");
        }

        using (response)
        {
            switch (response.StatusCode)
            {
                case HttpStatusCode.OK:
                    var answer = (await response.Content.ReadFromJsonAsync<Answer>(Json, ct))!;
                    return new SendResult.Saved(answer.Accepted, answer.Skipped, answer.LastReading.ReadingKwh,
                        answer.LastReading.ReadingAt, answer.AlertsTriggered);
                case HttpStatusCode.Unauthorized:
                    return new SendResult.InvalidKey();
                case HttpStatusCode.BadRequest or HttpStatusCode.Conflict:
                    var problem = await ReadProblemAsync(response, ct);
                    return new SendResult.Refused((int)response.StatusCode, problem?.Code, Describe(problem), problem?.ReadingIndex);
                case HttpStatusCode.TooManyRequests:
                    return new SendResult.TryLater("too many requests (more than 60 a minute)");
                default:
                    return new SendResult.TryLater($"the server answered {(int)response.StatusCode}");
            }
        }
    }

    private static async Task<Problem?> ReadProblemAsync(HttpResponseMessage response, CancellationToken ct)
    {
        try
        {
            return await response.Content.ReadFromJsonAsync<Problem>(Json, ct);
        }
        catch (JsonException)
        {
            return null;
        }
    }

    /// <summary>The server's text, or the field errors of a 400 without a code.</summary>
    private static string? Describe(Problem? problem) =>
        problem?.Errors is { Count: > 0 } errors
            ? string.Join(" ", errors.SelectMany(e => e.Value.Select(text => $"{e.Key}: {text}")))
            : problem?.Detail;

    private sealed record Answer(long MeterId, int Accepted, int Skipped, AnswerReading LastReading, int AlertsTriggered);

    private sealed record AnswerReading(decimal ReadingKwh, DateTimeOffset ReadingAt);

    private sealed record Problem(string? Code, string? Detail, int? ReadingIndex, Dictionary<string, string[]>? Errors);
}
