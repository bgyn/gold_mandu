import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../theme/gold_theme.dart';

class PriceLineChart extends StatelessWidget {
  const PriceLineChart({
    super.key,
    required this.values,
    required this.color,
    required this.startLabel,
    required this.endLabel,
    this.height = 220,
  });

  final List<double> values;
  final Color color;
  final String startLabel;
  final String endLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _PriceLineChartPainter(
          values: values,
          color: color,
          startLabel: startLabel,
          endLabel: endLabel,
        ),
      ),
    );
  }
}

class _PriceLineChartPainter extends CustomPainter {
  _PriceLineChartPainter({
    required this.values,
    required this.color,
    required this.startLabel,
    required this.endLabel,
  });

  final List<double> values;
  final Color color;
  final String startLabel;
  final String endLabel;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 || size.width <= 0 || size.height <= 0) {
      _paintMessage(canvas, size, 'Not enough history yet');
      return;
    }

    const leftPad = 6.0;
    const rightPad = 52.0;
    const topPad = 10.0;
    const bottomPad = 20.0;
    final plot = Rect.fromLTRB(
      leftPad,
      topPad,
      math.max(leftPad + 1, size.width - rightPad),
      math.max(topPad + 1, size.height - bottomPad),
    );

    var minValue = values.reduce(math.min);
    var maxValue = values.reduce(math.max);
    if (maxValue == minValue) {
      maxValue += 1;
      minValue -= 1;
    }
    final span = maxValue - minValue;
    minValue -= span * 0.06;
    maxValue += span * 0.06;

    final gridPaint = Paint()
      ..color = GoldColors.hairline
      ..strokeWidth = 1;

    const gridLines = 4;
    for (var i = 0; i <= gridLines; i++) {
      final t = i / gridLines;
      final y = plot.bottom - t * plot.height;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);

      final labelValue = minValue + t * (maxValue - minValue);
      _paintLabel(
        canvas,
        formatCompactNpr(labelValue),
        Offset(size.width - 2, y),
        alignRight: true,
        centerVertically: true,
        color: GoldColors.muted,
      );
    }

    final points = _downsample(values, maxPoints: 320);
    final linePath = Path();
    final fillPath = Path();

    for (var i = 0; i < points.length; i++) {
      final x = plot.left + plot.width * (i / (points.length - 1));
      final normalized = (points[i] - minValue) / (maxValue - minValue);
      final y = plot.bottom - normalized * plot.height;
      if (i == 0) {
        linePath.moveTo(x, y);
        fillPath
          ..moveTo(x, plot.bottom)
          ..lineTo(x, y);
      } else {
        linePath.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath
      ..lineTo(plot.right, plot.bottom)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()..color = color.withValues(alpha: 0.08),
    );
    canvas.drawPath(
      linePath,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );

    final lastValue = points.last;
    final lastNormalized = (lastValue - minValue) / (maxValue - minValue);
    final lastOffset = Offset(plot.right, plot.bottom - lastNormalized * plot.height);
    canvas.drawCircle(lastOffset, 3.2, Paint()..color = color);
    canvas.drawCircle(
      lastOffset,
      6,
      Paint()
        ..color = color.withValues(alpha: 0.18)
        ..style = PaintingStyle.fill,
    );

    _paintLabel(
      canvas,
      startLabel,
      Offset(plot.left, plot.bottom + 6),
      color: GoldColors.muted,
    );
    _paintLabel(
      canvas,
      endLabel,
      Offset(plot.right, plot.bottom + 6),
      alignRight: true,
      color: GoldColors.muted,
    );
  }

  List<double> _downsample(List<double> input, {required int maxPoints}) {
    if (input.length <= maxPoints) return input;
    final step = input.length / maxPoints;
    return List<double>.generate(
      maxPoints,
      (index) => input[math.min(input.length - 1, (index * step).floor())],
    );
  }

  void _paintMessage(Canvas canvas, Size size, String message) {
    _paintLabel(
      canvas,
      message,
      Offset(size.width / 2, size.height / 2),
      alignRight: false,
      centerVertically: true,
      centerHorizontally: true,
      color: GoldColors.muted,
      fontSize: 12,
    );
  }

  void _paintLabel(
    Canvas canvas,
    String text,
    Offset anchor, {
    bool alignRight = false,
    bool centerVertically = false,
    bool centerHorizontally = false,
    Color color = GoldColors.muted,
    double fontSize = 9.5,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: sansStyle(fontSize: fontSize, fontWeight: FontWeight.w400, color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    var dx = anchor.dx;
    if (alignRight) dx -= painter.width;
    if (centerHorizontally) dx -= painter.width / 2;
    var dy = anchor.dy;
    if (centerVertically) dy -= painter.height / 2;

    painter.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(covariant _PriceLineChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.color != color ||
        oldDelegate.startLabel != startLabel ||
        oldDelegate.endLabel != endLabel;
  }
}
