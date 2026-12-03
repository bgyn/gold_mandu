import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../theme/gold_theme.dart';

class AlertsPanel extends StatelessWidget {
  const AlertsPanel({
    super.key,
    required this.enabled,
    required this.onChanged,
  });

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: GoldColors.line),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daily price alerts',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontFamilyFallback: ['Times New Roman', 'Noto Serif', 'serif'],
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: GoldColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  enabled
                      ? 'On \u00b7 new rates trigger a notification with the full summary.'
                      : 'Off \u00b7 enable to get notified when GoldMandu publishes new rates.',
                  style: sansStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w400,
                    color: GoldColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(value: enabled, onChanged: onChanged),
        ],
      ),
    );
  }
}

class FooterNote extends StatelessWidget {
  const FooterNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: GoldColors.line)),
      ),
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Rates from the Federation of Nepal Gold & Silver Dealers' "
            'Association (Fenegosida). Tejabi gold is estimated at 95% of '
            'fine gold when the association publishes a single gold rate.',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontFamilyFallback: ['Times New Roman', 'Noto Serif', 'serif'],
              fontSize: 11.5,
              height: 1.45,
              color: GoldColors.muted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Source: goldmandu.chandanshakya.com.np',
            style: sansStyle(
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: GoldColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
