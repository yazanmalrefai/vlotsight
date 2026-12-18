using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Data;

/// <summary>
/// Maps onto the existing PostgreSQL schema created by create_voltsight_schema.sql.
/// The schema is owned by that script, not by EF migrations. Column names are
/// snake_case (UseSnakeCaseNamingConvention in DependencyInjection).
/// </summary>
public class VoltSightDbContext(DbContextOptions<VoltSightDbContext> options) : DbContext(options)
{
    public DbSet<AppUser> Users => Set<AppUser>();
    public DbSet<Governorate> Governorates => Set<Governorate>();
    public DbSet<DistributionCompany> DistributionCompanies => Set<DistributionCompany>();
    public DbSet<SubscriberCategory> SubscriberCategories => Set<SubscriberCategory>();
    public DbSet<Meter> Meters => Set<Meter>();
    public DbSet<HouseholdProfile> HouseholdProfiles => Set<HouseholdProfile>();
    public DbSet<Reading> Readings => Set<Reading>();
    public DbSet<DailyConsumption> DailyConsumptions => Set<DailyConsumption>();
    public DbSet<WeatherDaily> WeatherDaily => Set<WeatherDaily>();
    public DbSet<TariffVersion> TariffVersions => Set<TariffVersion>();
    public DbSet<TariffTier> TariffTiers => Set<TariffTier>();
    public DbSet<SubsidyDeduction> SubsidyDeductions => Set<SubsidyDeduction>();
    public DbSet<OtherCharge> OtherCharges => Set<OtherCharge>();
    public DbSet<ModelVersion> ModelVersions => Set<ModelVersion>();
    public DbSet<BillEstimate> BillEstimates => Set<BillEstimate>();
    public DbSet<BillLine> BillLines => Set<BillLine>();
    public DbSet<AlertRule> AlertRules => Set<AlertRule>();
    public DbSet<Alert> Alerts => Set<Alert>();
    public DbSet<Notification> Notifications => Set<Notification>();
    public DbSet<DeviceToken> DeviceTokens => Set<DeviceToken>();
    public DbSet<ApplianceReference> ApplianceReferences => Set<ApplianceReference>();
    public DbSet<Appliance> Appliances => Set<Appliance>();
    public DbSet<MeterDevice> MeterDevices => Set<MeterDevice>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.HasDefaultSchema("public");
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(VoltSightDbContext).Assembly);
    }
}
