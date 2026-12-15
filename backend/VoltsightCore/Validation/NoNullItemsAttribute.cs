using System.Collections;
using System.ComponentModel.DataAnnotations;

namespace VoltSight.Core.Validation;

/// <summary>Refuses a list such as [null].</summary>
public sealed class NoNullItemsAttribute() : ValidationAttribute("The list must not contain null.")
{
    public override bool IsValid(object? value) =>
        value is not IEnumerable items || items.Cast<object?>().All(item => item is not null);
}
