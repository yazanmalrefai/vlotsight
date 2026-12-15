using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class OtherChargeConfiguration : IEntityTypeConfiguration<OtherCharge>
{
    public void Configure(EntityTypeBuilder<OtherCharge> b)
    {
        b.ToTable("other_charge");
        b.HasKey(x => x.ChargeId);
        b.Property(x => x.ChargeId).UseIdentityAlwaysColumn();
        b.HasOne(x => x.Version).WithMany(v => v.OtherCharges).HasForeignKey(x => x.VersionId);
    }
}
