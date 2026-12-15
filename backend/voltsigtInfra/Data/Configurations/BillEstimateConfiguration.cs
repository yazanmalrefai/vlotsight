using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class BillEstimateConfiguration : IEntityTypeConfiguration<BillEstimate>
{
    public void Configure(EntityTypeBuilder<BillEstimate> b)
    {
        b.HasKey(x => x.BillId);
        b.Property(x => x.BillId).UseIdentityAlwaysColumn();
        b.HasOne(x => x.Meter).WithMany().HasForeignKey(x => x.MeterId).OnDelete(DeleteBehavior.Cascade);
        b.HasOne(x => x.Version).WithMany().HasForeignKey(x => x.VersionId);
        b.HasOne(x => x.Model).WithMany().HasForeignKey(x => x.ModelId);
        // Budget-alert demo trigger (automate_demo_budget_alerts.sql) may exist on this table.
        b.ToTable("bill_estimate", t => t.HasTrigger("forecast_budget_check"));
    }
}
