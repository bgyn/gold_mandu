import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../models/price_entry.dart';
import '../../models/price_summary.dart';
import '../../theme/gold_theme.dart';
import 'price_line_chart.dart';

enum HistoryMetal {
  fineGold('Fine gold'),
  tejabiGold('Tejabi gold'),
  silver('Silver');

  const HistoryMetal(this.label);
  final String label;

  double valueOf(PriceEntry entry) => switch (this) {
    HistoryMetal.fineGold => entry.fineGoldTola,
    HistoryMetal.tejabiGold => entry.tejabiGoldTola,
    HistoryMetal.silver => entry.silverTola,
  };
}

enum ChartRange {
  oneMonth('1M', 30),
  sixMonths('6M', 180),
  oneYear('1Y', 365),
  all('All', null);

  const ChartRange(this.label, this.days);
  final String label;
  final int? days;
}

class HistoryCard extends StatelessWidget {
  const HistoryCard({
    super.key,
    required this.summary,
    required this.metal,
    required this.range,
    required this.onMetalChanged,
    required this.onRangeChanged,
  });

  final PriceSummary summary;
  final HistoryMetal metal;
  final ChartRange range;
  final ValueChanged<HistoryMetal> onMetalChanged;
  final ValueChanged<ChartRange> onRangeChanged;

  @override
  Widget build(BuildContext context) {
    final days = range.days;
    final entries = days == null || days >= summary.history.length
        ? summary.history
        : summary.history.sublist(summary.history.length - days);
    final values = entries.map(metal.valueOf).toList();
    final currentValue = values.isEmpty ? 0.0 : values.last;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: GoldColors.line),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${metal.label} \u00b7 per tola',
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontFamilyFallback: ['Times New Roman', 'Noto Serif', 'serif'],
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: GoldColors.ink,
                  ),
                ),
              ),
              Text(
                formatNpr(currentValue),
                style: monoStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: GoldColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < HistoryMetal.values.length; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: _MetalTab(
                    label: HistoryMetal.values[i].label,
                    active: HistoryMetal.values[i] == metal,
                    onTap: () => onMetalChanged(HistoryMetal.values[i]),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final option in ChartRange.values)
                  _RangeChip(
                    label: option.label,
                    active: option == range,
                    onTap: () => onRangeChanged(option),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (values.length < 2)
            const SizedBox(
              height: 220,
              child: Center(
                child: Text(
                  'Not enough history yet',
                  style: TextStyle(fontSize: 12, color: GoldColors.muted),
                ),
              ),
            )
          else
            PriceLineChart(
              values: values,
              color: GoldColors.accent,
              startLabel: entries.first.dateLabel,
              endLabel: entries.last.dateLabel,
            ),
        ],
      ),
    );
  }
}

class _MetalTab extends StatelessWidget {
  const _MetalTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(bottom: 7),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? GoldColors.accent : GoldColors.hairline,
              width: active ? 2 : 1,
            ),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: sansStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w700 : FontWeight.w400,
            color: active ? GoldColors.ink : GoldColors.muted,
          ),
        ),
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 46,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: active ? GoldColors.ink : Colors.white,
          border: Border.all(
            color: active ? GoldColors.ink : GoldColors.hairline,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: sansStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : GoldColors.bodyText,
            ),
          ),
        ),
      ),
    );
  }
}
