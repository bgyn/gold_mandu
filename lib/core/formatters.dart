import 'package:flutter/widgets.dart';

/// Nepali (lakh/crore) digit grouping, matching the GoldMandu website:
/// 249700 -> "2,49,700".
String groupDigits(num value) {
  final whole = value.abs().truncate();
  final digits = whole.toString();

  String grouped;
  if (digits.length <= 3) {
    grouped = digits;
  } else {
    final last3 = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    grouped = '${groups.join(',')},$last3';
  }

  return '${value < 0 ? '-' : ''}$grouped';
}

/// Money with the website's "Rs. " prefix. Values with a real fractional part
/// (for example silver per gram) keep two decimals.
String formatNpr(num value, {bool forceDecimals = false}) {
  final hasFraction = (value - value.roundToDouble()).abs() > 0.004;
  if (forceDecimals || hasFraction) {
    return 'Rs. ${groupDigits(value)}.${_fraction(value)}';
  }
  return 'Rs. ${groupDigits(value)}';
}

String _fraction(num value) {
  final text = value.abs().toStringAsFixed(2);
  return text.substring(text.indexOf('.') + 1);
}

String formatSignedNpr(num value) {
  if (value == 0) return 'Rs. 0';
  final sign = value > 0 ? '+' : '\u2212';
  return '${sign}Rs. ${groupDigits(value.abs())}';
}

String formatPercent(num value) {
  if (value == 0) return '0.00%';
  final sign = value > 0 ? '+' : '\u2212';
  return '$sign${value.abs().toStringAsFixed(2)}%';
}

String formatTime(DateTime time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

/// Compact axis labels for the charts: 2,49,700 -> "2.50L".
String formatCompactNpr(num value) {
  final abs = value.abs();
  if (abs >= 10000000) return '${(value / 10000000).toStringAsFixed(2)}Cr';
  if (abs >= 100000) return '${(value / 100000).toStringAsFixed(2)}L';
  if (abs >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
  return value.round().toString();
}

TextStyle monoStyle({
  double fontSize = 14,
  FontWeight fontWeight = FontWeight.w700,
  Color? color,
  double? height,
}) {
  return TextStyle(
    fontFamily: 'Courier New',
    fontFamilyFallback: const ['Courier', 'Menlo', 'monospace'],
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

TextStyle sansStyle({
  double fontSize = 12,
  FontWeight fontWeight = FontWeight.w700,
  Color? color,
  double? letterSpacing,
}) {
  return TextStyle(
    fontFamily: 'Arial',
    fontFamilyFallback: const ['Helvetica', 'Roboto', 'sans-serif'],
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );
}
