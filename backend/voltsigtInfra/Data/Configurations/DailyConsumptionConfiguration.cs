using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class DailyConsumptionConfiguration : IEntityTypeConfiguration<DailyConsumption>
{
    public void Configure(EntityTypeBuilder<DailyConsumption> b)
    {
        b.ToTable("daily_consumption");
        b.HasKey(x => new { x.MeterId, x.Day });
        b.HasOne(x => x.Meter).WithMany().HasForeignKey(x => x.MeterId).OnDelete(DeleteBehavior.Cascade);
    }
}
