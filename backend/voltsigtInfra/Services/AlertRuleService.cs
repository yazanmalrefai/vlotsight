using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Alerts;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-20 and FR-21: the alert rules. They are checked when the next reading is saved.</summary>
public class AlertRuleService(
    IAlertRuleRepository repository,
    IMeterRepository meterRepository,
    IMeterService meters,
    IUnitOfWork unitOfWork)
    : BaseService<AlertRule>(repository, unitOfWork), IAlertRuleService
{
    protected new IAlertRuleRepository Repository { get; } = repository;

    public async Task<IReadOnlyList<AlertRuleResponse>> ListAsync(long userId, long meterId, CancellationToken ct = default)
    {
        await meters.GetOwnedAsync(userId, meterId, ct);
        return (await Repository.ListByMeterAsync(meterId, ct)).Select(r => r.ToResponse()).ToList();
    }

    public async Task<AlertRuleResponse> AddAsync(long userId, long meterId, CreateAlertRuleRequest request, CancellationToken ct = default)
    {
        var rule = new AlertRule
        {
            MeterId = meterId,
            RuleType = request.RuleType,
            ThresholdValue = ReadThreshold(request.RuleType, request.ThresholdValue),
            IsActive = request.IsActive,
        };
        await UnitOfWork.ExecuteInTransactionAsync(async token =>
        {
            // The lock makes a second request wait, so it sees this rule.
            await meterRepository.LockAsync(meterId, token);
            await meters.GetOwnedAsync(userId, meterId, token);
            if (await Repository.AnyAsync(r => r.MeterId == meterId && r.RuleType == rule.RuleType, token))
                throw new ConflictException("The meter already has a rule of this type. Edit that rule instead.", ErrorCodes.RuleExists);
            await Repository.AddAsync(rule, token);
        }, ct);
        return rule.ToResponse();
    }

    public async Task<AlertRuleResponse> ChangeAsync(long userId, long ruleId, AlertRuleRequest request, CancellationToken ct = default)
    {
        var rule = await GetOwnedAsync(userId, ruleId, ct);
        rule.ThresholdValue = ReadThreshold(rule.RuleType, request.ThresholdValue);
        rule.IsActive = request.IsActive;
        await UnitOfWork.SaveChangesAsync(ct);
        return rule.ToResponse();
    }

    public async Task RemoveAsync(long userId, long ruleId, CancellationToken ct = default)
    {
        var rule = await GetOwnedAsync(userId, ruleId, ct);
        await UnitOfWork.ExecuteInTransactionAsync(async token =>
        {
            // A reading that is being saved now may still add an alert to this rule: wait for it.
            await meterRepository.LockAsync(rule.MeterId, token);
            Repository.Remove(rule);
        }, ct);
    }

    private async Task<AlertRule> GetOwnedAsync(long userId, long ruleId, CancellationToken ct) =>
        await Repository.GetByUserAsync(userId, ruleId, ct)
        ?? throw new NotFoundException("The alert rule was not found.", ErrorCodes.RuleNotFound);

    private static decimal ReadThreshold(string ruleType, decimal? value)
    {
        if (ruleType == AlertRuleTypes.AboveForecast)
            return 0;

        var rounded = Math.Round(value ?? 0, 3, MidpointRounding.AwayFromZero);
        return rounded > 0
            ? rounded
            : throw new BusinessRuleException("The limit of this rule must be more than 0.", ErrorCodes.InvalidThreshold);
    }
}
