using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class NotificationRepository(VoltSightDbContext db) : Repository<Notification>(db), INotificationRepository
{
    private IQueryable<Notification> WithDetails => Set.AsNoTracking()
        .Include(n => n.User)
        .Include(n => n.Alert).ThenInclude(a => a.Rule).ThenInclude(r => r.Meter);

    public async Task<(IReadOnlyList<Notification> Items, int TotalCount)> GetPageAsync(
        long userId, bool unreadOnly, int page, int pageSize, CancellationToken ct = default)
    {
        var query = WithDetails.Where(n => n.UserId == userId && (!unreadOnly || !n.IsRead));

        var total = await query.CountAsync(ct);
        var items = await query
            .OrderByDescending(n => n.Alert.TriggeredAt).ThenByDescending(n => n.NotificationId)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(ct);
        return (items, total);
    }

    public Task<Notification?> GetWithDetailsAsync(long notificationId, CancellationToken ct = default) =>
        WithDetails.FirstOrDefaultAsync(n => n.NotificationId == notificationId, ct);

    public async Task<bool> MarkReadAsync(long userId, long notificationId, CancellationToken ct = default) =>
        await Set
            .Where(n => n.NotificationId == notificationId && n.UserId == userId)
            .ExecuteUpdateAsync(n => n.SetProperty(x => x.IsRead, true), ct) > 0;

    public Task MarkAllReadAsync(long userId, CancellationToken ct = default) =>
        Set.Where(n => n.UserId == userId && !n.IsRead)
            .ExecuteUpdateAsync(n => n.SetProperty(x => x.IsRead, true), ct);

    public Task MarkSentAsync(long notificationId, DateTimeOffset sentAt, CancellationToken ct = default) =>
        Set.Where(n => n.NotificationId == notificationId)
            .ExecuteUpdateAsync(n => n.SetProperty(x => x.SentAt, sentAt), ct);
}
