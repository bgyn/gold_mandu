import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../theme/gold_theme.dart';

enum SiteTab { prices, calculator }

class SiteHeader extends StatelessWidget {
  const SiteHeader({
    super.key,
    required this.active,
    this.onPrices,
    this.onCalculator,
    this.onRefresh,
    this.loading = false,
  });

  final SiteTab active;
  final VoidCallback? onPrices;
  final VoidCallback? onCalculator;
  final VoidCallback? onRefresh;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: GoldColors.line, width: 2)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'GoldMandu',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Georgia',
                fontFamilyFallback: ['Times New Roman', 'Noto Serif', 'serif'],
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: GoldColors.ink,
                letterSpacing: -0.2,
              ),
            ),
          ),
          _NavLink(
            label: 'Prices',
            active: active == SiteTab.prices,
            onTap: onPrices,
          ),
          _NavLink(
            label: 'Calculator',
            active: active == SiteTab.calculator,
            onTap: onCalculator,
          ),
          if (onRefresh != null || loading)
            IconButton(
              onPressed: loading ? null : onRefresh,
              tooltip: 'Refresh rates',
              color: GoldColors.ink,
              disabledColor: GoldColors.hairline,
              icon: const Icon(Icons.refresh, size: 21),
            )
          else
            const SizedBox(width: 8),
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.active, this.onTap});

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Text(
          label,
          style: sansStyle(
            fontSize: 13.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w400,
            color: GoldColors.ink,
          ).copyWith(
            decoration: active ? TextDecoration.underline : null,
            decorationThickness: 1.6,
          ),
        ),
      ),
    );
  }
}
