namespace VoltSight.Core.Constants;

/// <summary>Values of appliance_type accepted by the API (FR-23, FR-25).</summary>
public static class ApplianceTypes
{
    public const string AirConditioner = "AIR_CONDITIONER";
    public const string Refrigerator = "REFRIGERATOR";
    public const string WashingMachine = "WASHING_MACHINE";
    public const string WaterHeater = "WATER_HEATER";
    public const string ElectricHeater = "ELECTRIC_HEATER";
    public const string Television = "TELEVISION";
    public const string Oven = "OVEN";
    public const string Microwave = "MICROWAVE";
    public const string Iron = "IRON";
    public const string Lighting = "LIGHTING";
    public const string WaterPump = "WATER_PUMP";
    public const string Other = "OTHER";

    /// <summary>The message of a validation error for a wrong type.</summary>
    public const string ErrorMessage =
        "ApplianceType must be AIR_CONDITIONER, REFRIGERATOR, WASHING_MACHINE, WATER_HEATER, ELECTRIC_HEATER, " +
        "TELEVISION, OVEN, MICROWAVE, IRON, LIGHTING, WATER_PUMP or OTHER.";
}
