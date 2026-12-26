import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../meter_models.dart';

/// 03.2 Meter added, or 03.3 Saved as non-subsidized when `categoryAdjusted` is true.
class MeterAddedScreen extends StatelessWidget {
  const MeterAddedScreen({super.key, required this.created});
  final MeterCreated created;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final m = created.meter;
    final adjusted = created.categoryAdjusted;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    const SizedBox(height: 24),
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Icon(
                        adjusted
                            ? Icons.info_outline_rounded
                            : Icons.check_rounded,
                        size: 48,
                        color: adjusted ? AppColors.amber : AppColors.green,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      adjusted ? l.savedNonSubsidizedTitle : l.meterAddedTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    // The server's `notice` is English only, so the app's own text is shown.
                    Text(
                      adjusted
                          ? l.savedNonSubsidizedBody
                          : (m.isSimulated
                                ? l.meterAddedDemoBody
                                : l.meterAddedBody),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 28),
                    AppCard(
                      child: Row(
                        children: [
                          IconTile(
                            m.isSimulated
                                ? Icons.science_outlined
                                : Icons.speed_rounded,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.displayName,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${m.meterNumber} · ${m.companyCode}',
                                  textDirection: TextDirection.ltr,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            categoryName(l, m.categoryCode),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: m.categoryCode == 'SUBSIDIZED'
                                  ? AppColors.green
                                  : AppColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Next steps. Order for a demo: demo history first, then the simulator (contract 8.4).
                    if (m.isSimulated) ...[
                      ListCard(
                        icon: Icons.history_rounded,
                        title: l.demoHistory,
                        subtitle: l.demoHistorySub,
                        onTap: () => context.push('/meters/${m.meterId}/demo'),
                      ),
                      const SizedBox(height: 12),
                    ],
                    ListCard(
                      icon: Icons.sensors_rounded,
                      title: l.connectSimulator,
                      subtitle: l.deviceSubtitle,
                      onTap: () => context.push('/meters/${m.meterId}/device'),
                    ),
                    if (!adjusted) ...[
                      const SizedBox(height: 12),
                      ListCard(
                        icon: Icons.home_work_outlined,
                        title: l.householdProfile,
                        subtitle: l.householdProfileSub,
                        onTap: () =>
                            context.push('/meters/${m.meterId}/household'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (adjusted) ...[
                FilledButton(
                  onPressed: () => context.go('/home'),
                  child: Text(l.ok),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () =>
                      context.pushReplacement('/meters/${m.meterId}/edit'),
                  child: Text(
                    l.editThisMeter,
                    style: const TextStyle(fontSize: 17),
                  ),
                ),
              ] else ...[
                FilledButton(
                  onPressed: () => context.go('/home'),
                  child: Text(l.goHome),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
