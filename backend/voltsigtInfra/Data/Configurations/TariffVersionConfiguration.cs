using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class TariffVersionConfiguration : IEntityTypeConfiguration<TariffVersion>
{
    public void Configure(EntityTypeBuilder<TariffVersion> b)
    {
        b.ToTable("tariff_version");
        b.HasKey(x => x.VersionId);
        b.Property(x => x.VersionId).UseIdentityAlwaysColumn();
    }
}
