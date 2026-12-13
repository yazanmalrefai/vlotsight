using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data.Configurations;

public class WeatherDailyConfiguration : IEntityTypeConfiguration<WeatherDaily>
{
    public void Configure(EntityTypeBuilder<WeatherDaily> b)
    {
        b.ToTable("weather_daily");
        b.HasKey(x => new { x.GovCode, x.Day });
        b.HasOne(x => x.Governorate).WithMany().HasForeignKey(x => x.GovCode);
    }
}
