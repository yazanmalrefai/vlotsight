import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/common.dart';
import '../reading_models.dart';
import '../readings_api.dart';

/// 04.5 Reading history: read-only (readings come from the meter simulator).
/// One month at a time, newest first, with the use since the reading before.
class ReadingHistoryScreen extends StatefulWidget {
  const ReadingHistoryScreen({super.key, required this.meterId});
  final int meterId;

  @override
  State<ReadingHistoryScreen> createState() => _ReadingHistoryScreenState();
}

class _ReadingHistoryScreenState extends State<ReadingHistoryScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  final _items = <Reading>[];
  int _page = 1;
  bool _hasMore = false;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({required bool reset}) async {
    if (reset) {
      _items.clear();
      _page = 1;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final last = DateTime(_month.year, _month.month + 1, 0);
      final p = await context
          .read<ReadingsApi>()
          .readings(widget.meterId, from: _month, to: last, page: _page);
      if (!mounted) return;
      setState(() {
        _items.addAll(p.items);
        _hasMore = p.hasMore;
        _page++;
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e;
        });
      }
    }
  }

  void _changeMonth(int delta) {
    final next = DateTime(_month.year, _month.month + delta);
    if (next.isAfter(DateTime.now())) return;
    setState(() => _month = next);
    _load(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final isCurrentMonth =
        _month.year == DateTime.now().year && _month.month == DateTime.now().month;

    Widget list;
    if (_items.isEmpty && _loading) {
      list = const Center(child: CircularProgressIndicator());
    } else if (_items.isEmpty && _error != null) {
      list = ErrorView(error: _error!, onRetry: () => _load(reset: true));
    } else if (_items.isEmpty) {
      list = Center(child: Text(l.noReadingsMonth, style: const TextStyle(color: AppColors.textMuted)));
    } else {
      list = ListView.separated(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        itemCount: _items.length + (_hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          if (i == _items.length) {
            return _loading
                ? const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
                : TextButton(onPressed: () => _load(reset: false), child: Text(l.loadMore));
          }
          final r = _items[i];
          // The list is newest first, so the reading before this one is the next item.
          final previous = i + 1 < _items.length ? _items[i + 1] : null;
          final diff = (previous == null || r.isReplacement) ? null : r.readingKwh - previous.readingKwh;
          return _ReadingTile(reading: r, diff: diff, lang: lang);
        },
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: BackHeader(title: l.readingHistory, subtitle: l.readingHistorySub),
            ),
            // Month filter.
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => _changeMonth(-1),
                      icon: Icon(context.isRtl ? Icons.chevron_right : Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(fmtMonthYear(_month, lang),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                    IconButton(
                      onPressed: isCurrentMonth ? null : () => _changeMonth(1),
                      icon: Icon(context.isRtl ? Icons.chevron_left : Icons.chevron_right),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(child: list),
          ],
        ),
      ),
    );
  }
}

class _ReadingTile extends StatelessWidget {
  const _ReadingTile({required this.reading, required this.diff, required this.lang});
  final Reading reading;
  final double? diff;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = reading.readingAt;
    final time = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconTile(reading.source == 'MANUAL' ? Icons.edit_note_rounded : Icons.sensors_rounded),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${fmtKwhExact(reading.readingKwh)} ${l.unitKwh}',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                Text('${fmtDayMonth(t, lang)} · $time · '
                    '${reading.source == 'MANUAL' ? l.sourceManual : l.sourceSimulated}',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
              ],
            ),
          ),
          if (reading.isReplacement)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                  color: AppColors.amber.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
              child: Text(l.meterReplaced,
                  style: const TextStyle(color: AppColors.amber, fontSize: 13, fontWeight: FontWeight.w700)),
            )
          else if (diff != null)
            Text('+${fmtKwh(diff!)}',
                textDirection: TextDirection.ltr,
                style: const TextStyle(color: AppColors.green, fontSize: 16, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
