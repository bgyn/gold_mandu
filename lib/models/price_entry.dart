class PriceEntry {
  const PriceEntry({
    required this.day,
    required this.month,
    required this.year,
    required this.fineGoldTenGrams,
    required this.tejabiGoldTenGrams,
    required this.silverTenGrams,
    required this.fineGoldTola,
    required this.tejabiGoldTola,
    required this.silverTola,
  });

  final String day;
  final String month;
  final String year;
  final double fineGoldTenGrams;
  final double tejabiGoldTenGrams;
  final double silverTenGrams;
  final double fineGoldTola;
  final double tejabiGoldTola;
  final double silverTola;

  /// Example: "17 Mansir 2083".
  String get dateLabel => '$day $month $year';

  /// Identifies this exact rate publication, used to detect new rates.
  String get fingerprint =>
      '$year|$month|$day|$fineGoldTola|$tejabiGoldTola|$silverTola';

  bool get isValid =>
      fineGoldTola > 0 && tejabiGoldTola > 0 && silverTola > 0;

  factory PriceEntry.fromJson(Map<String, dynamic> json) {
    return PriceEntry(
      day: (json['day'] ?? '').toString(),
      month: (json['month'] ?? '').toString(),
      year: (json['year'] ?? '').toString(),
      fineGoldTenGrams: _parse(json['fine_gold_gram']),
      tejabiGoldTenGrams: _parse(json['tejabi_gold_gram']),
      silverTenGrams: _parse(json['silver_gram']),
      fineGoldTola: _parse(json['fine_gold_tola']),
      tejabiGoldTola: _parse(json['tejabi_gold_tola']),
      silverTola: _parse(json['silver_tola']),
    );
  }

  Map<String, dynamic> toJson() => {
    'day': day,
    'month': month,
    'year': year,
    'fine_gold_gram': fineGoldTenGrams,
    'tejabi_gold_gram': tejabiGoldTenGrams,
    'silver_gram': silverTenGrams,
    'fine_gold_tola': fineGoldTola,
    'tejabi_gold_tola': tejabiGoldTola,
    'silver_tola': silverTola,
  };

  static double _parse(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim()) ?? 0;
    return 0;
  }
}
