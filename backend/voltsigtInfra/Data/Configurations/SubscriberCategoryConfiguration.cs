using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class SubscriberCategoryConfiguration : IEntityTypeConfiguration<SubscriberCategory>
{
    public void Configure(EntityTypeBuilder<SubscriberCategory> b)
    {
        b.ToTable("subscriber_category");
        b.HasKey(x => x.CategoryCode);
        b.Property(x => x.CategoryCode).HasMaxLength(30);
    }
}
