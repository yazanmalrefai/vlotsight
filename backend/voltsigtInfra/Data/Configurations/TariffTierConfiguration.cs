using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class TariffTierConfiguration : IEntityTypeConfiguration<TariffTier>
{
    public void Configure(EntityTypeBuilder<TariffTier> b)
    {
        b.ToTable("tariff_tier");
        b.HasKey(x => x.TierId);
        b.Property(x => x.TierId).UseIdentityAlwaysColumn();
        b.HasIndex(x => new { x.VersionId, x.CategoryCode, x.TierNo }).IsUnique();
        b.HasOne(x => x.Version).WithMany(v => v.Tiers).HasForeignKey(x => x.VersionId);
        b.HasOne<SubscriberCategory>().WithMany().HasForeignKey(x => x.CategoryCode);
    }
}
