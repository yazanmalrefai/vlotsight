using System.Globalization;
using VoltSight.Core.Constants;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Services;

/// <summary>
/// The texts of alerts in Arabic and English. They are written from the saved numbers,
/// so the whole list changes when the user changes the language.
/// </summary>
public static class AlertTexts
{
    /// <param name="alert">The alert; its rule is not needed.</param>
    /// <param name="meter">The meter of the rule.</param>
    /// <param name="day">The day of the alert in Jordan.</param>
    /// <param name="language">A value of <see cref="Languages"/>.</param>
    /// <returns>Null for a type that is not ours, e.g. from the demo scripts.</returns>
    public static (string Title, string Body)? Find(Alert alert, Meter meter, DateOnly day, string language)
    {
        var expected = alert.ExpectedValue ?? 0;
        var text = language == Languages.English
            ? English(alert.AlertType, alert.ObservedValue, expected)
            : Arabic(alert.AlertType, alert.ObservedValue, expected);
        if (text is null)
            return null;

        var where = $"{meter.Nickname ?? meter.MeterNumber} ({day.Month}/{day.Year})";
        return (text.Value.Title, $"{where}: {text.Value.Body}");
    }

    private static (string Title, string Body)? English(string type, decimal observed, decimal expected) => type switch
    {
        AlertTypes.KwhLimit => (
            $"You passed your limit of {Number(expected)} kWh",
            $"{Kwh(observed)} kWh used so far."),
        AlertTypes.BudgetJd => (
            $"Your bill passed your budget of {Number(expected)} JD",
            $"the bill is {Jd(observed)} JD so far (estimate, not an official bill)."),
        AlertTypes.BudgetForecast => (
            $"Your bill will probably pass your budget of {Number(expected)} JD",
            $"about {Jd(observed)} JD expected for the whole month (estimate, not an official bill)."),
        AlertTypes.TierWarning => (
            $"Only {Kwh(expected - observed)} kWh left before the next tier",
            $"{Kwh(observed)} kWh used so far. After {Number(expected)} kWh, each kWh costs more."),
        AlertTypes.AboveForecast => (
            "You are using more than expected",
            $"{Kwh(observed)} kWh used, but at most {Kwh(expected)} kWh was expected by now."),
        _ => null,
    };

    private static (string Title, string Body)? Arabic(string type, decimal observed, decimal expected) => type switch
    {
        AlertTypes.KwhLimit => (
            $"تجاوزت حد الاستهلاك الذي حددته: {Number(expected)} ك.و.س",
            $"الاستهلاك حتى الآن {Kwh(observed)} ك.و.س."),
        AlertTypes.BudgetJd => (
            $"تجاوزت فاتورتك الميزانية التي حددتها: {Number(expected)} دينار",
            $"قيمة الفاتورة حتى الآن {Jd(observed)} دينار (تقدير، وليست فاتورة رسمية)."),
        AlertTypes.BudgetForecast => (
            $"من المتوقع أن تتجاوز فاتورتك الميزانية التي حددتها: {Number(expected)} دينار",
            $"الفاتورة المتوقعة للشهر كاملًا {Jd(observed)} دينار تقريبًا (تقدير، وليست فاتورة رسمية)."),
        AlertTypes.TierWarning => (
            $"بقي {Kwh(expected - observed)} ك.و.س فقط قبل الشريحة التالية",
            $"الاستهلاك حتى الآن {Kwh(observed)} ك.و.س. بعد {Number(expected)} ك.و.س يصبح سعر الكيلوواط ساعة أعلى."),
        AlertTypes.AboveForecast => (
            "استهلاكك أعلى من المتوقع",
            $"الاستهلاك {Kwh(observed)} ك.و.س، وكان أقصى المتوقع حتى الآن {Kwh(expected)} ك.و.س."),
        _ => null,
    };

    private static string Kwh(decimal value) => value.ToString("0.#", CultureInfo.InvariantCulture);

    private static string Jd(decimal value) => value.ToString("0.000", CultureInfo.InvariantCulture);

    /// <summary>A limit, as the user entered it.</summary>
    private static string Number(decimal value) => value.ToString("0.###", CultureInfo.InvariantCulture);
}
