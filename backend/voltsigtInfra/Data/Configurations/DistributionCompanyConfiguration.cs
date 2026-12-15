using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class DistributionCompanyConfiguration : IEntityTypeConfiguration<DistributionCompany>
{
    public void Configure(EntityTypeBuilder<DistributionCompany> b)
    {
        b.ToTable("distribution_company");
        b.HasKey(x => x.CompanyId);
        b.Property(x => x.CompanyId).UseIdentityAlwaysColumn();
        b.HasIndex(x => x.Code).IsUnique();
    }
}
