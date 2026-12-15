using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class NotificationConfiguration : IEntityTypeConfiguration<Notification>
{
    public void Configure(EntityTypeBuilder<Notification> b)
    {
        b.HasKey(x => x.NotificationId);
        b.Property(x => x.NotificationId).UseIdentityAlwaysColumn();
        b.HasIndex(x => x.AlertId).IsUnique();
        b.HasOne(x => x.User).WithMany(u => u.Notifications).HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Cascade);
        b.HasOne(x => x.Alert).WithOne(a => a.Notification)
            .HasForeignKey<Notification>(x => x.AlertId).OnDelete(DeleteBehavior.Cascade);
        // Database trigger checks that the recipient owns the alerted meter.
        b.ToTable("notification", t => t.HasTrigger("notification_check_owner"));
    }
}
