using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class MeterConfiguration : IEntityTypeConfiguration<Meter>
{
    public void Configure(EntityTypeBuilder<Meter> b)
    {
        b.ToTable("meter");
        b.HasKey(x => x.MeterId);
        b.Property(x => x.MeterId).UseIdentityAlwaysColumn();
        b.HasIndex(x => new { x.CompanyId, x.MeterNumber }).IsUnique();
        b.HasOne(x => x.User).WithMany(u => u.Meters).HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Cascade);
        b.HasOne(x => x.Company).WithMany().HasForeignKey(x => x.CompanyId);
        b.HasOne(x => x.Category).WithMany().HasForeignKey(x => x.CategoryCode);
        b.HasOne(x => x.Governorate).WithMany().HasForeignKey(x => x.GovCode);
    }
}
