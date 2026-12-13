namespace VoltSight.Core.Entities;

public class WeatherDaily
{
    public string GovCode { get; set; } = null!;
    public DateOnly Day { get; set; }
    public decimal? AvgTempC { get; set; }
    public decimal? MaxTempC { get; set; }
    public string Source { get; set; } = null!;

    public Governorate Governorate { get; set; } = null!;
}
