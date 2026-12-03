import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../models/price_summary.dart';
import '../../theme/gold_theme.dart';

class PriceCard extends StatelessWidget {
  const PriceCard({super.key, required this.quote});

  final MetalQuote quote;

  @override
  Widget build(BuildContext context) {
    final delta = quote.delta;
    final percent = quote.percent;
    final changeColor = quote.isUp
        ? GoldColors.up
        : quote.isDown
        ? GoldColors.down
        : GoldColors.muted;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: GoldColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: GoldColors.tableHead,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    quote.label.toUpperCase(),
                    style: sansStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: GoldColors.ink,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                if (delta != null)
                  Text(
                    '${formatSignedNpr(delta)}  ${formatPercent(percent ?? 0)}',
                    style: monoStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: changeColor,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatNpr(quote.perTola),
                        style: monoStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          color: GoldColors.ink,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Per 10 grams   ${formatNpr(quote.perTenGrams)}',
                        style: monoStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: GoldColors.bodyText,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '/tola',
                  style: sansStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: GoldColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
