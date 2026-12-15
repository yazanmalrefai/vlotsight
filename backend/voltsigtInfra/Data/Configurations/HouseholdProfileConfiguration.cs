using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class HouseholdProfileConfiguration : IEntityTypeConfiguration<HouseholdProfile>
{
    public void Configure(EntityTypeBuilder<HouseholdProfile> b)
    {
        b.ToTable("household_profile");
        b.HasKey(x => x.MeterId);
        b.HasOne(x => x.Meter).WithOne(m => m.HouseholdProfile)
            .HasForeignKey<HouseholdProfile>(x => x.MeterId).OnDelete(DeleteBehavior.Cascade);
    }
}
