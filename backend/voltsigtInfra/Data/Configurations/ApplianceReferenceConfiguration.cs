using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class ApplianceReferenceConfiguration : IEntityTypeConfiguration<ApplianceReference>
{
    public void Configure(EntityTypeBuilder<ApplianceReference> b)
    {
        b.ToTable("appliance_reference");
        b.HasKey(x => x.RefId);
        b.Property(x => x.RefId).UseIdentityAlwaysColumn();
    }
}
