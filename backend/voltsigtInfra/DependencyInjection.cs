using FirebaseAdmin;
using FirebaseAdmin.Messaging;
using Google.Apis.Auth.OAuth2;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Forecasting;
using VoltSight.Infrastructure.Notifications;
using VoltSight.Infrastructure.Persistence;
using VoltSight.Infrastructure.Repositories;
using VoltSight.Infrastructure.Services;
using VoltSight.Infrastructure.Settings;

namespace VoltSight.Infrastructure;

public static class DependencyInjection
{
    /// <summary>Registers the database and every implementation of a Core interface (repositories and services).</summary>
    public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration)
    {
        var connectionString = configuration.GetConnectionString("VoltSight")
            ?? throw new InvalidOperationException("Connection string 'VoltSight' is not configured.");

        services.AddDbContext<VoltSightDbContext>(options => options
            .UseNpgsql(connectionString)
            .UseSnakeCaseNamingConvention());

        services.AddScoped<IUnitOfWork, UnitOfWork>();
        services.AddRepositories();
        services.AddServices();
        services.AddAuthServices();
        services.AddConsumptionServices();
        services.AddBillServices();
        services.AddAnalyticsServices();
        services.AddForecastServices();
        services.AddAlertServices(configuration);
        services.AddDashboardServices();

        return services;
    }

    /// <summary>One line per entity: Core/Repositories interface → Infrastructure/Repositories implementation.</summary>
    private static void AddRepositories(this IServiceCollection services)
    {
        services.AddScoped<IUserRepository, UserRepository>();
        services.AddScoped<IGovernorateRepository, GovernorateRepository>();
        services.AddScoped<IDistributionCompanyRepository, DistributionCompanyRepository>();
        services.AddScoped<ISubscriberCategoryRepository, SubscriberCategoryRepository>();
        services.AddScoped<IMeterRepository, MeterRepository>();
        services.AddScoped<IHouseholdProfileRepository, HouseholdProfileRepository>();
        services.AddScoped<IReadingRepository, ReadingRepository>();
        services.AddScoped<IDailyConsumptionRepository, DailyConsumptionRepository>();
        services.AddScoped<IWeatherDailyRepository, WeatherDailyRepository>();
        services.AddScoped<ITariffVersionRepository, TariffVersionRepository>();
        services.AddScoped<ITariffTierRepository, TariffTierRepository>();
        services.AddScoped<ISubsidyDeductionRepository, SubsidyDeductionRepository>();
        services.AddScoped<IOtherChargeRepository, OtherChargeRepository>();
        services.AddScoped<IModelVersionRepository, ModelVersionRepository>();
        services.AddScoped<IBillEstimateRepository, BillEstimateRepository>();
        services.AddScoped<IBillLineRepository, BillLineRepository>();
        services.AddScoped<IAlertRuleRepository, AlertRuleRepository>();
        services.AddScoped<IAlertRepository, AlertRepository>();
        services.AddScoped<INotificationRepository, NotificationRepository>();
        services.AddScoped<IDeviceTokenRepository, DeviceTokenRepository>();
        services.AddScoped<IApplianceReferenceRepository, ApplianceReferenceRepository>();
        services.AddScoped<IApplianceRepository, ApplianceRepository>();
        services.AddScoped<IMeterDeviceRepository, MeterDeviceRepository>();
    }

    /// <summary>One line per entity: Core/Services interface → Infrastructure/Services implementation.</summary>
    private static void AddServices(this IServiceCollection services)
    {
        services.AddScoped<IUserService, UserService>();
        services.AddScoped<IGovernorateService, GovernorateService>();
        services.AddScoped<IDistributionCompanyService, DistributionCompanyService>();
        services.AddScoped<ISubscriberCategoryService, SubscriberCategoryService>();
        services.AddScoped<IMeterService, MeterService>();
        services.AddScoped<IHouseholdProfileService, HouseholdProfileService>();
        services.AddScoped<IReadingService, ReadingService>();
        services.AddScoped<IDailyConsumptionService, DailyConsumptionService>();
        services.AddScoped<IWeatherDailyService, WeatherDailyService>();
        services.AddScoped<ITariffVersionService, TariffVersionService>();
        services.AddScoped<ITariffTierService, TariffTierService>();
        services.AddScoped<ISubsidyDeductionService, SubsidyDeductionService>();
        services.AddScoped<IOtherChargeService, OtherChargeService>();
        services.AddScoped<IModelVersionService, ModelVersionService>();
        services.AddScoped<IBillEstimateService, BillEstimateService>();
        services.AddScoped<IBillLineService, BillLineService>();
        services.AddScoped<IAlertRuleService, AlertRuleService>();
        services.AddScoped<IAlertService, AlertService>();
        services.AddScoped<INotificationService, NotificationService>();
        services.AddScoped<IDeviceTokenService, DeviceTokenService>();
        services.AddScoped<IApplianceReferenceService, ApplianceReferenceService>();
        services.AddScoped<IApplianceService, ApplianceService>();
        services.AddScoped<IMeterDeviceService, MeterDeviceService>();
    }

    /// <summary>Step 3: stateless helpers that turn readings into consumption.</summary>
    private static void AddConsumptionServices(this IServiceCollection services)
    {
        services.AddSingleton<IJordanCalendar, JordanCalendar>();
        services.AddSingleton<IConsumptionCalculator, ConsumptionCalculator>();
    }

    /// <summary>Step 4: the bill calculation, the tariff checks and the update of saved bills.</summary>
    private static void AddBillServices(this IServiceCollection services)
    {
        services.AddSingleton<IBillCalculator, BillCalculator>();
        services.AddSingleton<ITariffValidator, TariffValidator>();
        services.AddScoped<IBillUpdater, BillUpdater>();
    }

    /// <summary>Step 5: charts and comparisons.</summary>
    private static void AddAnalyticsServices(this IServiceCollection services)
    {
        services.AddScoped<IUsagePricer, UsagePricer>();
        services.AddScoped<IAnalyticsService, AnalyticsService>();
    }

    /// <summary>Step 6: the forecast. The models stay in memory, so the store is a singleton.</summary>
    private static void AddForecastServices(this IServiceCollection services)
    {
        services.AddSingleton<IForecastModelStore, ForecastModelStore>();
        services.AddSingleton<IMonthForecaster, MonthForecaster>();
        services.AddScoped<IMeterForecaster, MeterForecaster>();
        services.AddScoped<IForecastService, ForecastService>();
    }

    /// <summary>Step 7: the alert check, and the push in the background.</summary>
    private static void AddAlertServices(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddSingleton<IAlertEvaluator, AlertEvaluator>();
        services.AddScoped<IAlertChecker, AlertChecker>();

        services.AddSingleton<IPushQueue, PushQueue>();
        services.AddHostedService<PushWorker>();

        // The key file of the Firebase project. It is a secret: keep it outside the repository.
        var keyFile = configuration["Firebase:CredentialsFile"];
        if (string.IsNullOrWhiteSpace(keyFile))
        {
            services.AddSingleton<IPushSender, LogPushSender>();
            return;
        }

        // Read here, so the app refuses to start when the file is missing or wrong.
        var credential = CredentialFactory.FromFile<ServiceAccountCredential>(keyFile).ToGoogleCredential();
        services.AddSingleton(_ => FirebaseMessaging.GetMessaging(FirebaseApp.Create(new AppOptions { Credential = credential })));
        services.AddSingleton<IPushSender, FcmPushSender>();
    }

    /// <summary>Step 8: the home screen, made from the other services.</summary>
    private static void AddDashboardServices(this IServiceCollection services)
    {
        services.AddScoped<IDashboardService, DashboardService>();
    }

    /// <summary>Step 1: authentication support services.</summary>
    private static void AddAuthServices(this IServiceCollection services)
    {
        // Settings from the "Jwt" section; the app refuses to start if they are missing or invalid.
        services.AddOptions<JwtSettings>()
            .BindConfiguration(JwtSettings.SectionName)
            .ValidateDataAnnotations()
            .ValidateOnStart();

        services.AddSingleton(TimeProvider.System);
        services.AddHttpContextAccessor();

        services.AddSingleton<IPasswordHasher, BcryptPasswordHasher>();
        services.AddSingleton<ITokenService, JwtTokenService>();
        services.AddSingleton<IRevokedTokenStore, InMemoryRevokedTokenStore>();
        services.AddSingleton<IEmailSender, LogEmailSender>();
        services.AddScoped<ICurrentUserService, CurrentUserService>();
        services.AddScoped<IAuthService, AuthService>();
    }
}
