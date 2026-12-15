using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class SubsidyDeductionConfiguration : IEntityTypeConfiguration<SubsidyDeduction>
{
    public void Configure(EntityTypeBuilder<SubsidyDeduction> b)
    {
        b.ToTable("subsidy_deduction");
        b.HasKey(x => x.DeductionId);
        b.Property(x => x.DeductionId).UseIdentityAlwaysColumn();
        b.HasOne(x => x.Version).WithMany(v => v.Deductions).HasForeignKey(x => x.VersionId);
        b.HasOne<SubscriberCategory>().WithMany().HasForeignKey(x => x.CategoryCode);
    }
}
