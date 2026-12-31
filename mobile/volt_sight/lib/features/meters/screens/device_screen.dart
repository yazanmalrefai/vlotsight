import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../meter_models.dart';
import '../meters_api.dart';
import '../widgets/device_widgets.dart';

/// The meter simulator (contract 7.8): is it sending readings? A registered meter needs no setup.
class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key, required this.meterId});
  final int meterId;

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  DeviceStatus? _status;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final s = await context.read<MetersApi>().deviceStatus(widget.meterId);
      if (mounted) setState(() => _status = s);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = _status;

    Widget body;
    if (s == null) {
      body = _error != null
          ? ErrorView(error: _error!, onRetry: _load)
          : const Center(child: CircularProgressIndicator());
    } else {
      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          children: [
            _StatusCard(status: s),
            const SizedBox(height: 14),
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppColors.textMuted),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l.deviceHowTo, style: const TextStyle(color: AppColors.textMuted, fontSize: 15, height: 1.4))),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: BackHeader(title: l.deviceTitle, subtitle: l.deviceSubtitle),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status});
  final DeviceStatus status;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    String when(DateTime? t) => t == null ? '—' : '${fmtDayMonth(t, lang)} · ${_hm(t)}';

    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              StatusDot(status.status, size: 12),
              const SizedBox(width: 10),
              Expanded(
                child: Text(deviceStatusText(l, status.status),
                    style: TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700, color: deviceStatusColor(status.status))),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Row(l.lastSimReading, when(status.lastReadingAt)),
        ],
      ),
    );
  }

  String _hm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 15))),
          Text(value,
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        ],
      );
}
