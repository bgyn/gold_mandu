import '../core/formatters.dart';
import 'price_entry.dart';

class MetalQuote {
  const MetalQuote({
    required this.label,
    required this.shortLabel,
    required this.perTola,
    required this.perTenGrams,
    required this.previousTola,
  });

  final String label;
  final String shortLabel;
  final double perTola;
  final double perTenGrams;
  final double? previousTola;

  double? get delta => previousTola == null ? null : perTola - previousTola!;

  double? get percent {
    final previous = previousTola;
    if (previous == null || previous == 0) return null;
    return (perTola - previous) / previous * 100;
  }

  bool get isUp => (delta ?? 0) > 0;
  bool get isDown => (delta ?? 0) < 0;
}

class PriceSummary {
  PriceSummary._({required this.history, required this.fetchedAt});

  /// Ascending by publication date; the last entry is the latest rate.
  final List<PriceEntry> history;
  final DateTime? fetchedAt;

  factory PriceSummary.fromEntries(
    List<PriceEntry> entries, {
    DateTime? fetchedAt,
  }) {
    if (entries.isEmpty) {
      throw ArgumentError('PriceSummary needs at least one entry');
    }
    return PriceSummary._(
      history: List.unmodifiable(entries),
      fetchedAt: fetchedAt,
    );
  }

  PriceEntry get latest => history.last;

  PriceEntry? get previous => history.length > 1 ? history[history.length - 2] : null;

  String get asOfLabel => latest.dateLabel;

  int get tradingDays => history.length;

  List<MetalQuote> get metals => [
    MetalQuote(
      label: 'Fine gold (24K)',
      shortLabel: 'Fine 24K',
      perTola: latest.fineGoldTola,
      perTenGrams: latest.fineGoldTenGrams,
      previousTola: previous?.fineGoldTola,
    ),
    MetalQuote(
      label: 'Tejabi gold (22K)',
      shortLabel: 'Tejabi 22K',
      perTola: latest.tejabiGoldTola,
      perTenGrams: latest.tejabiGoldTenGrams,
      previousTola: previous?.tejabiGoldTola,
    ),
    MetalQuote(
      label: 'Silver',
      shortLabel: 'Silver',
      perTola: latest.silverTola,
      perTenGrams: latest.silverTenGrams,
      previousTola: previous?.silverTola,
    ),
  ];

  MetalQuote get fineGold => metals[0];

  double get sevenDayAverage {
    final window = history.length <= 7 ? history : history.sublist(history.length - 7);
    final sum = window.fold<double>(0, (total, entry) => total + entry.fineGoldTola);
    return sum / window.length;
  }

  List<PriceEntry> get _sameMonth => history
      .where((entry) => entry.month == latest.month && entry.year == latest.year)
      .toList();

  double get monthHigh {
    final window = _sameMonth.isEmpty ? history : _sameMonth;
    return window.map((entry) => entry.fineGoldTola).reduce((a, b) => a > b ? a : b);
  }

  double get monthLow {
    final window = _sameMonth.isEmpty ? history : _sameMonth;
    return window.map((entry) => entry.fineGoldTola).reduce((a, b) => a < b ? a : b);
  }

  double get goldSilverRatio {
    if (latest.silverTola == 0) return 0;
    return latest.fineGoldTola / latest.silverTola;
  }

  String get notificationTitle => 'New rates \u00b7 $asOfLabel';

  String get notificationBody {
    return metals.map((quote) {
      final delta = quote.delta;
      final change = delta == null ? '' : ' (${formatSignedNpr(delta)})';
      return '${quote.shortLabel}: ${formatNpr(quote.perTola)}$change';
    }).join('\n');
  }
}
