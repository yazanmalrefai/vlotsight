using VoltSight.Core.DTOs.MeterDevices;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-09: the user connects a meter to the meter simulator with a secret device key.</summary>
public class MeterDeviceService(
    IMeterDeviceRepository repository,
    IMeterRepository meterRepository,
    IMeterService meters,
    IJordanCalendar calendar,
    IUnitOfWork unitOfWork)
    : BaseService<MeterDevice>(repository, unitOfWork), IMeterDeviceService
{
    protected new IMeterDeviceRepository Repository { get; } = repository;

    public async Task<MeterDeviceStatusResponse> GetStatusAsync(long userId, long meterId, CancellationToken ct = default) =>
        (await meters.GetOwnedAsync(userId, meterId, ct)).Device.ToStatusResponse(calendar.Now);

    public async Task<DeviceKeyResponse> CreateKeyAsync(long userId, long meterId, CancellationToken ct = default)
    {
        var (key, hash, hint) = DeviceKeys.Create(meterId);
        var createdAt = DateTimeOffset.FromUnixTimeSeconds(calendar.Now.ToUnixTimeSeconds());
        await UnitOfWork.ExecuteInTransactionAsync(async token =>
        {
            // Two requests at the same moment: the second waits and then replaces the first key.
            await meterRepository.LockAsync(meterId, token);
            var meter = await meters.GetOwnedAsync(userId, meterId, token);
            if (meter.Device is null)
                await Repository.AddAsync(meter.Device = new MeterDevice { MeterId = meterId }, token);

            meter.Device.KeyHash = hash;
            meter.Device.KeyHint = hint;
            meter.Device.KeyCreatedAt = createdAt;
            meter.Device.LastReadingAt = null; // a new key starts WAITING for its simulator
            await UnitOfWork.SaveChangesAsync(token);
        }, ct);
        return new DeviceKeyResponse(meterId, key, createdAt);
    }

    public async Task DisconnectAsync(long userId, long meterId, CancellationToken ct = default)
    {
        var meter = await meters.GetOwnedAsync(userId, meterId, ct);
        if (meter.Device is null)
            return;
        Repository.Remove(meter.Device);
        await UnitOfWork.SaveChangesAsync(ct);
    }
}
