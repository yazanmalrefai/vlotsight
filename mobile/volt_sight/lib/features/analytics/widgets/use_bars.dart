import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../analytics_models.dart';

/// A simple bar chart for daily, monthly and yearly use (05.1 to 05.3).
///
/// - the highest bar is amber
/// - a partial period (today, this month) is an outlined, lighter bar
/// - a day without a reading (spread from the readings around it) is striped
/// - an unknown point (kwh null) is a gap, never 0
class UseBars extends StatelessWidget {
  const UseBars({
    super.key,
    required this.data,
    required this.label,
    required this.showLabel,
    this.height = 220,
  });

  final ChartData data;

  /// Text under a bar, e.g. "5" or "Jul".
  final String Function(ChartPoint) label;

  /// Which bars get a label under them (there is no room for all 31 days).
  final bool Function(int index) showLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final points = data.points;
    final highest = data.highest;
    final max = highest?.kwh ?? 0;
    final gap = points.length > 20 ? 3.0 : 6.0;

    // Time runs left to right also in Arabic (design 11.5).
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < points.length; i++) ...[
                  if (i > 0) SizedBox(width: gap),
                  Expanded(
                    child: _Bar(
                      point: points[i],
                      fraction: max <= 0 || points[i].kwh == null ? 0 : points[i].kwh! / max,
                      isHighest: identical(points[i], highest),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < points.length; i++) ...[
                if (i > 0) SizedBox(width: gap),
                // A fixed height: the label may be wider than its bar, but never taller.
                Expanded(
                  child: SizedBox(
                    height: 18,
                    child: showLabel(i)
                        ? Text(
                            label(points[i]),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.visible,
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                          )
                        : null,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.point, required this.fraction, required this.isHighest});
  final ChartPoint point;
  final double fraction;
  final bool isHighest;

  @override
  Widget build(BuildContext context) {
    if (point.kwh == null) return const SizedBox.shrink(); // unknown: a gap
    final radius = BorderRadius.circular(6);
    return LayoutBuilder(
      builder: (context, c) {
        final h = (c.maxHeight * fraction).clamp(4.0, c.maxHeight);
        BoxDecoration deco;
        if (point.isPartial) {
          deco = BoxDecoration(
            color: AppColors.card,
            borderRadius: radius,
            border: Border.all(color: AppColors.slate.withValues(alpha: 0.7), width: 1.5),
          );
        } else if (isHighest) {
          deco = BoxDecoration(color: AppColors.amber, borderRadius: radius);
        } else if (point.isInterpolated) {
          // Horizontal stripes.
          deco = BoxDecoration(
            borderRadius: radius,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment(0, -0.97),
              colors: [AppColors.slateFill, AppColors.slateFill, Colors.transparent, Colors.transparent],
              stops: [0, 0.55, 0.55, 1],
              tileMode: TileMode.repeated,
            ),
          );
        } else {
          deco = BoxDecoration(color: AppColors.slateFill, borderRadius: radius);
        }
        return Align(
          alignment: Alignment.bottomCenter,
          child: Container(height: h, decoration: deco),
        );
      },
    );
  }
}

/// A small square + text, for the chart legend.
class LegendItem extends StatelessWidget {
  const LegendItem(this.text, {super.key, required this.kind});
  final String text;
  final LegendKind kind;

  @override
  Widget build(BuildContext context) {
    final deco = switch (kind) {
      LegendKind.full => BoxDecoration(color: AppColors.slateFill, borderRadius: BorderRadius.circular(4)),
      LegendKind.highest => BoxDecoration(color: AppColors.amber, borderRadius: BorderRadius.circular(4)),
      LegendKind.partial => BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.slate.withValues(alpha: 0.7), width: 1.5),
      ),
      LegendKind.spread => BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment(0, -0.6),
          colors: [AppColors.slateFill, AppColors.slateFill, Colors.transparent, Colors.transparent],
          stops: [0, 0.55, 0.55, 1],
          tileMode: TileMode.repeated,
        ),
      ),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 16, height: 16, decoration: deco),
        const SizedBox(width: 8),
        Flexible(child: Text(text, style: const TextStyle(color: AppColors.textMuted, fontSize: 14))),
      ],
    );
  }
}

enum LegendKind { full, highest, partial, spread }
