import 'dart:math' as math;

import '../models/price_entry.dart';
import 'formatters.dart';

/// Nepal market conversion: 1 tola = 16 aana = 12 masha = 96 ratti ≈ 11.66 g.
const double gramsPerTola = 11.66;

enum WeightUnit {
  tola('Tola'),
  gram('Gram'),
  aana('Aana (आना)'),
  masha('Masha (माशा)'),
  ratti('Ratti / Lal (रत्ती)');

  const WeightUnit(this.label);

  final String label;
}

enum Metal {
  fine('Fine gold (24K)'),
  tejabi('Tejabi gold (22K)'),
  silver('Silver');

  const Metal(this.label);

  final String label;
}

enum RateUnit {
  tola('Tola', 'tola'),
  tenGrams('10 gram rate', 'gram');

  const RateUnit(this.label, this.resultLabel);

  final String label;
  final String resultLabel;
}

const Map<String, double> karatFactors = {
  '24K': .999,
  '22K': .916,
  '18K': .75,
  '14K': .585,
  '10K': .417,
};

const List<WeightUnit> conversionOrder = [
  WeightUnit.gram,
  WeightUnit.tola,
  WeightUnit.aana,
  WeightUnit.masha,
  WeightUnit.ratti,
];

double toGrams(double value, WeightUnit unit) => switch (unit) {
  WeightUnit.gram => value,
  WeightUnit.tola => value * gramsPerTola,
  WeightUnit.aana => value / 16 * gramsPerTola,
  WeightUnit.masha => value / 12 * gramsPerTola,
  WeightUnit.ratti => value / 96 * gramsPerTola,
};

double fromGrams(double grams, WeightUnit unit) => switch (unit) {
  WeightUnit.gram => grams,
  WeightUnit.tola => grams / gramsPerTola,
  WeightUnit.aana => grams / gramsPerTola * 16,
  WeightUnit.masha => grams / gramsPerTola * 12,
  WeightUnit.ratti => grams / gramsPerTola * 96,
};

/// Shortest representation with at most [decimals] places, like the website.
String trimFixed(double value, [int decimals = 3]) {
  if (!value.isFinite) return '\u2014';
  var text = value.toStringAsFixed(decimals);
  if (text.contains('.')) {
    text = text.replaceAll(RegExp(r'0+$'), '');
    text = text.replaceAll(RegExp(r'\.$'), '');
  }
  if (text == '-0') return '0';
  return text;
}

/// Echoes a parsed input the way JavaScript's `String(number)` does.
String displayNumber(double value) {
  if (!value.isFinite) return '\u2014';
  if (value == value.roundToDouble()) return value.round().toString();
  return value.toString();
}

class UnitConversion {
  const UnitConversion(this.unit, this.label, this.value);

  final WeightUnit unit;
  final String label;
  final String value;
}

List<UnitConversion> convertUnits(double value, WeightUnit unit) {
  final grams = toGrams(value, unit);
  return [
    for (final target in conversionOrder)
      UnitConversion(
        target,
        target.label,
        trimFixed(target == WeightUnit.gram ? grams : fromGrams(grams, target)),
      ),
  ];
}

/// "2 tola", "8 aana 3.25 aana-fraction", "0.41 aana" — the site's jewelry
/// style breakdown.
String jewelryStyle(double grams) {
  final tola = grams / gramsPerTola;
  final wholeTola = (tola + 1e-9).floor();
  final aanaTotal = (tola - wholeTola) * 16;
  final wholeAana = (aanaTotal + 1e-9).floor();
  final fraction = aanaTotal - wholeAana;

  if (wholeTola == 0 && wholeAana == 0) {
    return '${trimFixed(aanaTotal, 2)} aana';
  }

  var out = '';
  if (wholeTola > 0) out += '$wholeTola tola';
  if (wholeAana > 0) out += '${out.isEmpty ? '' : ' '}$wholeAana aana';
  if (fraction > .01 && wholeTola + wholeAana > 0) {
    out += ' ${trimFixed(fraction, 2)} aana-fraction';
  }
  return out.isEmpty ? '0' : out;
}

/// "Rs. 2,49,700" — rounded to whole rupees with Nepali grouping.
String formatRs(num value) {
  if (!value.isFinite) return 'N/A';
  return 'Rs. ${groupDigits(value.round())}';
}

double metalRate(PriceEntry latest, Metal metal, RateUnit unit) {
  if (unit == RateUnit.tenGrams) {
    return switch (metal) {
      Metal.fine => latest.fineGoldTenGrams,
      Metal.tejabi => latest.tejabiGoldTenGrams,
      Metal.silver => latest.silverTenGrams,
    };
  }
  return switch (metal) {
    Metal.fine => latest.fineGoldTola,
    Metal.tejabi => latest.tejabiGoldTola,
    Metal.silver => latest.silverTola,
  };
}

class SipProjection {
  const SipProjection({
    required this.invested,
    required this.projected,
    required this.gain,
  });

  final double invested;
  final double projected;
  final double gain;
}

/// Compound-monthly SIP estimate. Mirrors the website: a missing or zero
/// return falls back to 8% p.a. and zero years falls back to 1.
SipProjection projectSip({
  required double initial,
  required double monthly,
  required double years,
  required double annualReturnPercent,
}) {
  final safeInitial = initial.isFinite ? initial : 0;
  final safeMonthly = monthly.isFinite ? monthly : 0;
  final safeYears = years.isFinite && years != 0 ? years : 1.0;
  final percent = annualReturnPercent.isFinite && annualReturnPercent != 0
      ? annualReturnPercent
      : 8.0;

  final rate = percent / 100 / 12;
  final months = safeYears * 12;
  final growth = math.pow(1 + rate, months).toDouble();

  final fvInitial = safeInitial * growth;
  final fvMonthly = rate == 0
      ? safeMonthly * months
      : safeMonthly * ((growth - 1) / rate) * (1 + rate);

  final invested = safeInitial + safeMonthly * months;
  final projected = fvInitial + fvMonthly;

  return SipProjection(
    invested: invested,
    projected: projected,
    gain: projected - invested,
  );
}
