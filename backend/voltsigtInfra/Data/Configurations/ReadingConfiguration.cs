using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class ReadingConfiguration : IEntityTypeConfiguration<Reading>
{
    public void Configure(EntityTypeBuilder<Reading> b)
    {
        b.HasKey(x => x.ReadingId);
        b.Property(x => x.ReadingId).UseIdentityAlwaysColumn();
        b.HasIndex(x => new { x.MeterId, x.ReadingAt }).IsUnique();
        b.HasOne(x => x.Meter).WithMany().HasForeignKey(x => x.MeterId).OnDelete(DeleteBehavior.Cascade);
        // Triggers in the database lock the meter row and reject decreasing readings.
        b.ToTable("reading", t => { t.HasTrigger("reading_lock_meter"); t.HasTrigger("reading_check_sequence"); });
    }
}
