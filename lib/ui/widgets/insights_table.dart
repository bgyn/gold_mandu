import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../models/price_summary.dart';
import '../../theme/gold_theme.dart';

class InsightsTable extends StatelessWidget {
  const InsightsTable({super.key, required this.summary});

  final PriceSummary summary;

  @override
  Widget build(BuildContext context) {
    final change = summary.fineGold;
    final delta = change.delta;
    final percent = change.percent;
    final changeColor = change.isUp
        ? GoldColors.up
        : change.isDown
        ? GoldColors.down
        : GoldColors.muted;

    final rows = <_InsightRow>[
      _InsightRow(
        label: 'Daily change (fine gold)',
        value: delta == null
            ? 'N/A'
            : '${formatSignedNpr(delta)} (${formatPercent(percent ?? 0)})',
        valueColor: changeColor,
      ),
      _InsightRow(
        label: '7-day average',
        value: formatNpr(summary.sevenDayAverage),
      ),
      _InsightRow(label: 'Month high', value: formatNpr(summary.monthHigh)),
      _InsightRow(label: 'Month low', value: formatNpr(summary.monthLow)),
      _InsightRow(
        label: 'Gold / silver ratio',
        value: '${summary.goldSilverRatio.toStringAsFixed(1)} : 1',
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: GoldColors.line),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            Container(
              decoration: BoxDecoration(
                border: i == 0
                    ? null
                    : const Border(
                        top: BorderSide(color: GoldColors.hairline),
                      ),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Container(
                        color: GoldColors.tableHead,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 9,
                        ),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          rows[i].label.toUpperCase(),
                          style: sansStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: GoldColors.ink,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 7,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 9,
                        ),
                        child: Text(
                          rows[i].value,
                          style: monoStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w400,
                            color: rows[i].valueColor ?? GoldColors.bodyText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InsightRow {
  const _InsightRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;
}
