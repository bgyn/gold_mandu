import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../theme/gold_theme.dart';

const double _leftPad = 6;
const double _rightPad = 52;
const double _topPad = 10;
const double _bottomPad = 20;

Rect _plotRectFor(Size size) => Rect.fromLTRB(
  _leftPad,
  _topPad,
  math.max(_leftPad + 1, size.width - _rightPad),
  math.max(_topPad + 1, size.height - _bottomPad),
);

bool _sameList<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Line chart with the website's Chart.js interaction: touch or drag anywhere
/// over the plot and a dark tooltip (date + amount) follows the nearest point.
class PriceLineChart extends StatefulWidget {
  const PriceLineChart({
    super.key,
    required this.labels,
    required this.values,
    required this.color,
    this.height = 220,
  });

  final List<String> labels;
  final List<double> values;
  final Color color;
  final double height;

  @override
  State<PriceLineChart> createState() => _PriceLineChartState();
}

class _PriceLineChartState extends State<PriceLineChart> {
  int? _selected;

  @override
  void didUpdateWidget(covariant PriceLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_sameList(oldWidget.values, widget.values) ||
        !_sameList(oldWidget.labels, widget.labels)) {
      _selected = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, widget.height);
        final (labels, values) = _sampled(constraints.maxWidth);
        final selected = _selected != null && _selected! < values.length
            ? _selected
            : null;

        return Semantics(
          container: true,
          label: _semanticsLabel(labels, values, selected),
          child: SizedBox(
            height: widget.height,
            width: double.infinity,
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (event) =>
                  _updateSelection(event.localPosition, size, values.length),
              onPointerMove: (event) =>
                  _updateSelection(event.localPosition, size, values.length),
              onPointerUp: (event) => _dismissIfOutside(event.localPosition, size),
              onPointerCancel: (_) => _clearSelection(),
              child: CustomPaint(
                painter: _PriceLineChartPainter(
                  labels: labels,
                  values: values,
                  color: widget.color,
                  selected: selected,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Matches the site's point budget: the canvas is downsampled to roughly
  /// 80/120/180 points depending on screen width before plotting.
  (List<String>, List<double>) _sampled(double width) {
    final labels = widget.labels;
    final values = widget.values;
    final maxPoints = width < 480 ? 80 : (width < 900 ? 120 : 180);
    if (values.length <= maxPoints) return (labels, values);

    final outLabels = <String>[];
    final outValues = <double>[];
    final step = (values.length - 1) / (maxPoints - 1);
    for (var i = 0; i < maxPoints; i++) {
      final index = (i * step).round();
      outLabels.add(index < labels.length ? labels[index] : '');
      outValues.add(values[index]);
    }
    return (outLabels, outValues);
  }

  void _updateSelection(Offset position, Size size, int count) {
    if (count < 2) return;
    final plot = _plotRectFor(size);
    if (!plot.contains(position)) {
      _clearSelection();
      return;
    }
    final ratio = (position.dx - plot.left) / plot.width;
    final index = math.min(
      count - 1,
      math.max(0, (ratio * (count - 1)).round()),
    );
    if (index != _selected) {
      setState(() => _selected = index);
    }
  }

  void _dismissIfOutside(Offset position, Size size) {
    if (!_plotRectFor(size).contains(position)) {
      _clearSelection();
    }
  }

  void _clearSelection() {
    if (_selected != null) {
      setState(() => _selected = null);
    }
  }

  String _semanticsLabel(List<String> labels, List<double> values, int? selected) {
    if (selected == null || selected >= values.length) {
      return 'Price history chart';
    }
    final label = selected < labels.length ? labels[selected] : '';
    return 'Price history chart. $label: ${formatNpr(values[selected])}';
  }
}

class _PriceLineChartPainter extends CustomPainter {
  _PriceLineChartPainter({
    required this.labels,
    required this.values,
    required this.color,
    required this.selected,
  });

  final List<String> labels;
  final List<double> values;
  final Color color;
  final int? selected;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 || size.width <= 0 || size.height <= 0) {
      _paintMessage(canvas, size, 'Not enough history yet');
      return;
    }

    final plot = _plotRectFor(size);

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

    final linePath = Path();
    final fillPath = Path();

    for (var i = 0; i < values.length; i++) {
      final x = plot.left + plot.width * (i / (values.length - 1));
      final normalized = (values[i] - minValue) / (maxValue - minValue);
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

    final lastValue = values.last;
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
      labels.isNotEmpty ? labels.first : '',
      Offset(plot.left, plot.bottom + 6),
      color: GoldColors.muted,
    );
    _paintLabel(
      canvas,
      labels.isNotEmpty ? labels.last : '',
      Offset(plot.right, plot.bottom + 6),
      alignRight: true,
      color: GoldColors.muted,
    );

    final index = selected;
    if (index != null && index >= 0 && index < values.length) {
      _paintSelection(canvas, size, plot, index, minValue, maxValue);
    }
  }

  void _paintSelection(
    Canvas canvas,
    Size size,
    Rect plot,
    int index,
    double minValue,
    double maxValue,
  ) {
    final x = plot.left + plot.width * (index / (values.length - 1));
    final normalized = (values[index] - minValue) / (maxValue - minValue);
    final point = Offset(x, plot.bottom - normalized * plot.height);

    canvas.drawCircle(point, 3, Paint()..color = color);
    canvas.drawCircle(
      point,
      3,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final title = index < labels.length ? labels[index] : '';
    _paintTooltip(canvas, size, point, title, formatNpr(values[index]));
  }

  void _paintTooltip(
    Canvas canvas,
    Size size,
    Offset point,
    String title,
    String body,
  ) {
    final titlePainter = TextPainter(
      text: TextSpan(
        text: title,
        style: sansStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final bodyPainter = TextPainter(
      text: TextSpan(
        text: body,
        style: monoStyle(
          fontSize: 11,
          fontWeight: FontWeight.w400,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    const padding = 8.0;
    const gap = 6.0;
    const radius = 6.0;
    const caretSize = 5.0;
    const caretPadding = 2.0;

    final boxWidth = math.max(titlePainter.width, bodyPainter.width) + padding * 2;
    final boxHeight =
        titlePainter.height + gap + bodyPainter.height + padding * 2;

    final left = math.min(
      math.max(1.0, point.dx - boxWidth / 2),
      math.max(1.0, size.width - boxWidth - 1),
    );
    var top = point.dy - caretPadding - caretSize - boxHeight;
    var caretUp = false;
    if (top < 1) {
      top = point.dy + caretPadding + caretSize;
      caretUp = true;
    }

    final rect = Rect.fromLTWH(left, top, boxWidth, boxHeight);
    final paint = Paint()..color = GoldColors.ink;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(radius)),
      paint,
    );

    final caretX = math.min(
      rect.right - radius - caretSize,
      math.max(rect.left + radius + caretSize, point.dx),
    );
    final caret = Path();
    if (caretUp) {
      caret
        ..moveTo(caretX, rect.top - caretSize)
        ..lineTo(caretX - caretSize, rect.top)
        ..lineTo(caretX + caretSize, rect.top);
    } else {
      caret
        ..moveTo(caretX, rect.bottom + caretSize)
        ..lineTo(caretX - caretSize, rect.bottom)
        ..lineTo(caretX + caretSize, rect.bottom);
    }
    canvas.drawPath(caret..close(), paint);

    titlePainter.paint(canvas, Offset(left + padding, top + padding));
    bodyPainter.paint(
      canvas,
      Offset(left + padding, top + padding + titlePainter.height + gap),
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
    return !_sameList(oldDelegate.values, values) ||
        !_sameList(oldDelegate.labels, labels) ||
        oldDelegate.color != color ||
        oldDelegate.selected != selected;
  }
}
