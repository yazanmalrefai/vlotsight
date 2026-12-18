using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class MeterDeviceConfiguration : IEntityTypeConfiguration<MeterDevice>
{
    public void Configure(EntityTypeBuilder<MeterDevice> b)
    {
        b.ToTable("meter_device");
        b.HasKey(x => x.MeterId);
        b.Property(x => x.KeyHash).HasMaxLength(64).IsFixedLength();
        b.HasIndex(x => x.KeyHash).IsUnique();
        b.HasOne(x => x.Meter).WithOne(m => m.Device)
            .HasForeignKey<MeterDevice>(x => x.MeterId).OnDelete(DeleteBehavior.Cascade);
    }
}
