import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_error.dart';
import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../meter_models.dart';
import '../meters_api.dart';
import '../meters_cubit.dart';
import '../widgets/device_widgets.dart';

/// Connect the meter simulator (contract 7.8): status, device key (shown once), disconnect.
class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key, required this.meterId});
  final int meterId;

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  DeviceStatus? _status;
  Object? _error;
  bool _busy = false;

  /// The full key, only right after it was created. Never saved on the phone.
  String? _newKey;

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

  Future<void> _createKey() async {
    final l = context.l10n;
    // Replacing a key: the old one stops working at once, so ask first.
    if (_status != null && _status!.status != 'NOT_CONNECTED') {
      final ok = await _confirm(l.newKey, l.newKeyWarning, l.newKey);
      if (ok != true) return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      final key = await context.read<MetersApi>().createDeviceKey(widget.meterId);
      if (!mounted) return;
      setState(() => _newKey = key.deviceKey);
      await _load();
      if (mounted) context.read<MetersCubit>().refresh();
    } on ApiError catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _disconnect() async {
    final l = context.l10n;
    final ok = await _confirm(l.disconnectTitle, l.disconnectBody, l.disconnect);
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await context.read<MetersApi>().disconnectDevice(widget.meterId);
      if (!mounted) return;
      setState(() => _newKey = null);
      await _load();
      if (mounted) context.read<MetersCubit>().refresh();
    } on ApiError catch (e) {
      if (mounted) showSnack(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool?> _confirm(String title, String body, String action) => showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(title),
          content: Text(body, style: const TextStyle(color: AppColors.textMuted)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(context.l10n.notNow)),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(action, style: const TextStyle(color: AppColors.coral)),
            ),
          ],
        ),
      );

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
            if (_newKey != null) ...[
              const SizedBox(height: 14),
              _KeyCard(deviceKey: _newKey!),
            ],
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
            if (s.status != 'NOT_CONNECTED') ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _busy ? null : _disconnect,
                icon: const Icon(Icons.link_off_rounded, color: AppColors.coral),
                label: Text(l.disconnect,
                    style: const TextStyle(color: AppColors.coral, fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ],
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
            if (s != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: PrimaryButton(
                  label: s.status == 'NOT_CONNECTED' ? l.connectSimulator : l.newKey,
                  loading: _busy,
                  onPressed: _createKey,
                ),
              ),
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
          if (status.status != 'NOT_CONNECTED') ...[
            const SizedBox(height: 16),
            _Row(l.deviceKeyLabel, '…${status.keyHint ?? ''}'),
            const SizedBox(height: 8),
            _Row(l.keyCreated, when(status.keyCreatedAt)),
            const SizedBox(height: 8),
            _Row(l.lastSimReading, when(status.lastReadingAt)),
          ],
        ],
      ),
    );
  }

  String _hm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

/// The new key with a copy button. Shown only once.
class _KeyCard extends StatelessWidget {
  const _KeyCard({required this.deviceKey});
  final String deviceKey;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.keyShownOnce, style: const TextStyle(color: AppColors.amber, fontSize: 15, height: 1.4)),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: SelectableText(
              deviceKey,
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 15),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: deviceKey));
              if (context.mounted) showSnack(context, l.copied);
            },
            icon: const Icon(Icons.copy_rounded),
            label: Text(l.copy),
          ),
        ],
      ),
    );
  }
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
