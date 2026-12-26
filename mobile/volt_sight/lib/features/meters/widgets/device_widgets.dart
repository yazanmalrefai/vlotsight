import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n.dart';
import '../../../core/theme.dart';

/// Colour of the simulator status: green online, amber waiting, coral offline, grey not connected.
Color deviceStatusColor(String status) => switch (status) {
      'ONLINE' => AppColors.green,
      'WAITING' => AppColors.amber,
      'OFFLINE' => AppColors.coral,
      _ => AppColors.textFaint,
    };

String deviceStatusText(AppLocalizations l, String status) => switch (status) {
      'ONLINE' => l.statusOnline,
      'WAITING' => l.statusWaiting,
      'OFFLINE' => l.statusOffline,
      _ => l.statusNotConnected,
    };

class StatusDot extends StatelessWidget {
  const StatusDot(this.status, {super.key, this.size = 10});
  final String status;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: deviceStatusColor(status), shape: BoxShape.circle),
      );
}

/// Shown on Home when the meter simulator is not sending readings.
class DeviceBanner extends StatelessWidget {
  const DeviceBanner({super.key, required this.meterId, required this.status});
  final int meterId;
  final String status;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final color = status == 'NOT_CONNECTED' ? AppColors.slate : deviceStatusColor(status);
    final text = switch (status) {
      'NOT_CONNECTED' => l.bannerNotConnected,
      'WAITING' => l.statusWaiting,
      _ => l.statusOffline,
    };
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: color.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push('/meters/$meterId/device'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(status == 'OFFLINE' ? Icons.portable_wifi_off_rounded : Icons.sensors_rounded,
                  color: color),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: TextStyle(color: color, fontSize: 15))),
              Icon(context.isRtl ? Icons.chevron_left : Icons.chevron_right, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
