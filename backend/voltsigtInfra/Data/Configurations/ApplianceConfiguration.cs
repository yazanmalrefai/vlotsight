using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class ApplianceConfiguration : IEntityTypeConfiguration<Appliance>
{
    public void Configure(EntityTypeBuilder<Appliance> b)
    {
        b.ToTable("appliance");
        b.HasKey(x => x.ApplianceId);
        b.Property(x => x.ApplianceId).UseIdentityAlwaysColumn();
        b.HasOne(x => x.Meter).WithMany().HasForeignKey(x => x.MeterId).OnDelete(DeleteBehavior.Cascade);
        b.HasOne(x => x.Reference).WithMany().HasForeignKey(x => x.RefId).OnDelete(DeleteBehavior.SetNull);
    }
}
