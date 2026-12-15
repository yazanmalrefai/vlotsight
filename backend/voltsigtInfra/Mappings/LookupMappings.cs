using VoltSight.Core.DTOs.Lookups;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Mappings;

/// <summary>Converts the lookup entities to response DTOs.</summary>
public static class LookupMappings
{
    public static GovernorateResponse ToResponse(this Governorate g) => new(g.GovCode, g.NameEn, g.NameAr);

    public static CompanyResponse ToResponse(this DistributionCompany c) => new(c.CompanyId, c.Code, c.Name);

    public static CategoryResponse ToResponse(this SubscriberCategory c) =>
        new(c.CategoryCode, c.NameEn, c.NameAr, c.HasFixedDeduction, c.ApplyCeiling);
}
