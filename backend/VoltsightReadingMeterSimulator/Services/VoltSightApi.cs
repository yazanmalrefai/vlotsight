using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Logging;
using VoltSight.MeterSimulator.Interfaces;
using VoltSight.MeterSimulator.Models;

namespace VoltSight.MeterSimulator.Services;

/// <summary>Calls the device endpoints of the API (contract Section 13A). No key: the API accepts them only from this computer.</summary>
public class VoltSightApi(HttpClient http, ILogger<VoltSightApi> logger) : IVoltSightApi
{
    /// <summary>camelCase names, as the API expects and answers.</summary>
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    public async Task<IReadOnlyList<RegisteredMeter>?> ListMetersAsync(CancellationToken ct = default)
    {
        try
        {
            using var response = await http.GetAsync("api/device/meters", ct);
            if (response.IsSuccessStatusCode)
                return await response.Content.ReadFromJsonAsync<List<RegisteredMeter>>(Json, ct);
            logger.LogWarning("The meters could not be loaded: {Reason}.", await DescribeAsync(response, ct));
        }
        catch (Exception e) when (IsTemporary(e, ct))
        {
            logger.LogWarning("The meters could not be loaded: {Reason}", e.Message);
        }
        return null;
    }

    public async Task<SendResult> SendAsync(long meterId, NewReading reading, CancellationToken ct = default)
    {
        try
        {
            using var response = await http.PostAsJsonAsync(
                $"api/device/meters/{meterId}/readings", new { readings = new[] { reading } }, Json, ct);
            if (!response.IsSuccessStatusCode)
                return new SendResult.Failed(await DescribeAsync(response, ct));
            var answer = await response.Content.ReadFromJsonAsync<Answer>(Json, ct);
            return new SendResult.Saved(answer!.AlertsTriggered);
        }
        catch (Exception e) when (IsTemporary(e, ct))
        {
            return new SendResult.Failed(e.Message);
        }
    }

    /// <summary>No connection, no answer in time, or an answer that is not JSON. Not when the program is stopping.</summary>
    private static bool IsTemporary(Exception e, CancellationToken ct) =>
        !ct.IsCancellationRequested && e is (HttpRequestException or TaskCanceledException or JsonException);

    private static async Task<string> DescribeAsync(HttpResponseMessage response, CancellationToken ct)
    {
        var status = (int)response.StatusCode;
        try
        {
            var problem = await response.Content.ReadFromJsonAsync<Problem>(Json, ct);
            return $"{status} {problem?.Code} {problem?.Detail}".Trim();
        }
        catch (Exception e) when (e is JsonException or NotSupportedException)
        {
            return $"the server answered {status}";
        }
    }

    private sealed record Answer(int AlertsTriggered);

    private sealed record Problem(string? Code, string? Detail);
}
