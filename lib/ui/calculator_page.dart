import 'package:material_ui/material_ui.dart';

import '../core/calculator.dart';
import '../core/formatters.dart';
import '../models/price_entry.dart';
import '../theme/gold_theme.dart';
import 'widgets/site_header.dart';
import 'widgets/status_panels.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({
    super.key,
    required this.latest,
    required this.asOfLabel,
  });

  final PriceEntry latest;
  final String asOfLabel;

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  late final TextEditingController _convertWeight;
  late final TextEditingController _priceWeight;
  late final TextEditingController _jewelryWeight;
  late final TextEditingController _makingCharge;
  late final TextEditingController _wastage;
  late final TextEditingController _karat24;
  late final TextEditingController _invInitial;
  late final TextEditingController _invMonthly;
  late final TextEditingController _invYears;
  late final TextEditingController _invReturn;

  WeightUnit _convertUnit = WeightUnit.tola;
  Metal _priceMetal = Metal.fine;
  RateUnit _priceUnit = RateUnit.tola;
  WeightUnit _jewelryUnit = WeightUnit.tola;

  _ConversionResult? _convertResult;
  String? _convertError;
  _PriceResult? _priceResult;
  String? _priceError;
  _JewelryResult? _jewelryResult;
  String? _jewelryError;
  List<MapEntry<String, double>>? _karatRows;
  SipProjection? _sipResult;

  @override
  void initState() {
    super.initState();
    _convertWeight = TextEditingController();
    _priceWeight = TextEditingController();
    _jewelryWeight = TextEditingController();
    _makingCharge = TextEditingController(text: '1000');
    _wastage = TextEditingController(text: '8');
    _karat24 = TextEditingController(
      text: widget.latest.fineGoldTola.round().toString(),
    );
    _invInitial = TextEditingController();
    _invMonthly = TextEditingController();
    _invYears = TextEditingController(text: '5');
    _invReturn = TextEditingController(text: '8');
  }

  @override
  void dispose() {
    _convertWeight.dispose();
    _priceWeight.dispose();
    _jewelryWeight.dispose();
    _makingCharge.dispose();
    _wastage.dispose();
    _karat24.dispose();
    _invInitial.dispose();
    _invMonthly.dispose();
    _invYears.dispose();
    _invReturn.dispose();
    super.dispose();
  }

  double? _parse(TextEditingController controller) {
    final text = controller.text.trim();
    if (text.isEmpty) return null;
    final value = double.tryParse(text);
    if (value == null || !value.isFinite) return null;
    return value;
  }

  void _runConvert() {
    final value = _parse(_convertWeight);
    if (value == null || value <= 0) {
      setState(() {
        _convertResult = null;
        _convertError = 'Enter a positive weight to convert.';
      });
      return;
    }
    setState(() {
      _convertError = null;
      _convertResult = _ConversionResult(
        rows: convertUnits(value, _convertUnit),
        inputUnit: _convertUnit,
        grams: toGrams(value, _convertUnit),
      );
    });
  }

  void _runPrice() {
    final weight = _parse(_priceWeight);
    if (weight == null || weight == 0) {
      setState(() {
        _priceResult = null;
        _priceError = 'Enter a weight to price the metal.';
      });
      return;
    }
    final rate = metalRate(widget.latest, _priceMetal, _priceUnit);
    setState(() {
      _priceError = null;
      _priceResult = _PriceResult(
        weight: weight,
        unit: _priceUnit,
        rate: rate,
        total: weight * rate,
      );
    });
  }

  void _runJewelry() {
    final weight = _parse(_jewelryWeight);
    if (weight == null || weight <= 0) {
      setState(() {
        _jewelryResult = null;
        _jewelryError = 'Enter a positive gold weight.';
      });
      return;
    }
    final charge = _parse(_makingCharge) ?? 0;
    final wastagePercent = _parse(_wastage) ?? 0;
    final grams = toGrams(weight, _jewelryUnit);
    final tolaEquivalent = fromGrams(grams, WeightUnit.tola);
    final gold = tolaEquivalent * widget.latest.fineGoldTola;
    final making = tolaEquivalent * charge;
    final wastage = wastagePercent / 100 * gold;
    setState(() {
      _jewelryError = null;
      _jewelryResult = _JewelryResult(
        grams: grams,
        gold: gold,
        making: making,
        wastage: wastage,
        total: gold + making + wastage,
      );
    });
  }

  void _runKarat() {
    final parsed = _parse(_karat24);
    final base = parsed != null && parsed != 0
        ? parsed
        : widget.latest.fineGoldTola;
    setState(() {
      _karatRows = [
        for (final entry in karatFactors.entries)
          MapEntry(entry.key, base * entry.value),
      ];
    });
  }

  void _runSip() {
    final projection = projectSip(
      initial: _parse(_invInitial) ?? 0,
      monthly: _parse(_invMonthly) ?? 0,
      years: _parse(_invYears) ?? 0,
      annualReturnPercent: _parse(_invReturn) ?? 0,
    );
    setState(() => _sipResult = projection);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SiteHeader(
              active: SiteTab.calculator,
              onPrices: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  const Text(
                    'Gold & silver calculator',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontFamilyFallback: [
                        'Times New Roman',
                        'Noto Serif',
                        'serif',
                      ],
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                      color: GoldColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Uses the latest published rates \u00b7 '
                    '${widget.asOfLabel}. Amounts in NPR.',
                    style: sansStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w400,
                      color: GoldColors.muted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _unitConverterSection(),
                  const SizedBox(height: 6),
                  _priceSection(),
                  const SizedBox(height: 6),
                  _jewelrySection(),
                  const SizedBox(height: 6),
                  _karatSection(),
                  const SizedBox(height: 6),
                  _sipSection(),
                  const SizedBox(height: 20),
                  const FooterNote(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _unitConverterSection() {
    final result = _convertResult;
    final error = _convertError;
    return _FieldSet(
      legend: 'Unit converter (Nepal)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '1 tola = 16 aana = 12 masha = 96 ratti \u2248 11.66 g. '
            'Enter weight in any unit; all others are shown.',
            style: sansStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
              color: GoldColors.muted,
            ).copyWith(height: 1.35),
          ),
          const _FieldLabel('Weight'),
          _CalcInput(
            controller: _convertWeight,
            hint: 'e.g. 2',
            onSubmitted: _runConvert,
          ),
          const SizedBox(height: 6),
          const _FieldLabel('Unit'),
          _Select<WeightUnit>(
            value: _convertUnit,
            items: const [
              WeightUnit.tola,
              WeightUnit.gram,
              WeightUnit.aana,
              WeightUnit.masha,
              WeightUnit.ratti,
            ],
            labelOf: (unit) => unit.label,
            onChanged: (unit) => setState(() => _convertUnit = unit),
          ),
          _PrimaryAction(label: 'Convert', onPressed: _runConvert),
          _ResultPanel(
            pending: result == null && error == null,
            pendingText: 'Enter a weight \u2014 e.g. 2 tola or 8 aana.',
            children: [
              if (error != null) _monoLine([_mono(error)]),
              if (result != null) ..._convertLines(result),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _convertLines(_ConversionResult result) {
    return [
      for (final row in result.rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: _monoLine([
            _mono('${row.label}: '),
            _mono(row.value, bold: true),
            if (row.unit == result.inputUnit) _mono('  \u2190 input'),
          ]),
        ),
      const SizedBox(height: 4),
      _monoLine([
        _mono('Jewelry style: '),
        _mono(jewelryStyle(result.grams), bold: true),
      ]),
    ];
  }

  Widget _priceSection() {
    final result = _priceResult;
    final error = _priceError;
    return _FieldSet(
      legend: 'Price calculator',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FieldLabel('Metal'),
          _Select<Metal>(
            value: _priceMetal,
            items: Metal.values,
            labelOf: (metal) => metal.label,
            onChanged: (metal) => setState(() => _priceMetal = metal),
          ),
          const SizedBox(height: 6),
          const _FieldLabel('Unit'),
          _Select<RateUnit>(
            value: _priceUnit,
            items: RateUnit.values,
            labelOf: (unit) => unit.label,
            onChanged: (unit) => setState(() => _priceUnit = unit),
          ),
          const _FieldLabel('Weight'),
          _CalcInput(
            controller: _priceWeight,
            hint: 'e.g. 1.5',
            onSubmitted: _runPrice,
          ),
          _PrimaryAction(label: 'Calculate price', onPressed: _runPrice),
          _ResultPanel(
            pending: result == null && error == null,
            pendingText: 'Enter a weight to price the metal.',
            children: [
              if (error != null) _monoLine([_mono(error)]),
              if (result != null)
                _monoLine([
                  _mono(
                    '${displayNumber(result.weight)} '
                    '${result.unit.resultLabel} \u00d7 '
                    '${formatRs(result.rate)} = ',
                  ),
                  _mono(formatRs(result.total), bold: true),
                ]),
            ],
          ),
        ],
      ),
    );
  }

  Widget _jewelrySection() {
    final result = _jewelryResult;
    final error = _jewelryError;
    return _FieldSet(
      legend: 'Jewelry price',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FieldLabel('Gold weight'),
          _CalcInput(
            controller: _jewelryWeight,
            hint: 'e.g. 2',
            onSubmitted: _runJewelry,
          ),
          const SizedBox(height: 6),
          const _FieldLabel('Unit'),
          _Select<WeightUnit>(
            value: _jewelryUnit,
            items: const [
              WeightUnit.tola,
              WeightUnit.aana,
              WeightUnit.gram,
            ],
            labelOf: (unit) => unit.label,
            onChanged: (unit) => setState(() => _jewelryUnit = unit),
          ),
          const _FieldLabel('Making charge / tola (Rs.)'),
          _CalcInput(
            controller: _makingCharge,
            hint: '1000',
            onSubmitted: _runJewelry,
          ),
          const _FieldLabel('Wastage (%)'),
          _CalcInput(
            controller: _wastage,
            hint: '8',
            onSubmitted: _runJewelry,
          ),
          _PrimaryAction(label: 'Estimate jewelry', onPressed: _runJewelry),
          _ResultPanel(
            pending: result == null && error == null,
            pendingText: 'Uses current fine gold rate.',
            children: [
              if (error != null) _monoLine([_mono(error)]),
              if (result != null)
                _monoLine([
                  _mono(
                    '${trimFixed(result.grams)} g '
                    '(${jewelryStyle(result.grams)}) \u00b7 '
                    'Gold ${formatRs(result.gold)} + '
                    'making ${formatRs(result.making)} + '
                    'wastage ${formatRs(result.wastage)} = ',
                  ),
                  _mono(formatRs(result.total), bold: true),
                ]),
            ],
          ),
        ],
      ),
    );
  }

  Widget _karatSection() {
    final rows = _karatRows;
    return _FieldSet(
      legend: 'Karat prices',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FieldLabel('24K price per tola (Rs.)'),
          _CalcInput(
            controller: _karat24,
            hint: 'auto from latest rate',
            onSubmitted: _runKarat,
          ),
          _PrimaryAction(label: 'Show all karats', onPressed: _runKarat),
          _ResultPanel(
            pending: rows == null,
            pendingText: 'Shows 24K \u00b7 22K \u00b7 18K \u00b7 14K \u00b7 10K.',
            children: [
              if (rows != null)
                for (final row in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: _monoLine([
                      _mono('${row.key}: '),
                      _mono(formatRs(row.value), bold: true),
                    ]),
                  ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sipSection() {
    final result = _sipResult;
    return _FieldSet(
      legend: 'Gold SIP',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FieldLabel('Initial (Rs.)'),
          _CalcInput(
            controller: _invInitial,
            hint: '100000',
            onSubmitted: _runSip,
          ),
          const SizedBox(height: 6),
          const _FieldLabel('Monthly (Rs.)'),
          _CalcInput(
            controller: _invMonthly,
            hint: '5000',
            onSubmitted: _runSip,
          ),
          const SizedBox(height: 6),
          const _FieldLabel('Years'),
          _CalcInput(
            controller: _invYears,
            hint: '5',
            onSubmitted: _runSip,
          ),
          const SizedBox(height: 6),
          const _FieldLabel('Return % p.a.'),
          _CalcInput(
            controller: _invReturn,
            hint: '8',
            onSubmitted: _runSip,
          ),
          _PrimaryAction(label: 'Project returns', onPressed: _runSip),
          _ResultPanel(
            pending: result == null,
            pendingText: 'Compound monthly estimate.',
            children: [
              if (result != null)
                _monoLine([
                  _mono('Invested ${formatRs(result.invested)} \u2192 '),
                  _mono(formatRs(result.projected), bold: true),
                  _mono(' (gain ${formatRs(result.gain)})'),
                ]),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConversionResult {
  const _ConversionResult({
    required this.rows,
    required this.inputUnit,
    required this.grams,
  });

  final List<UnitConversion> rows;
  final WeightUnit inputUnit;
  final double grams;
}

class _PriceResult {
  const _PriceResult({
    required this.weight,
    required this.unit,
    required this.rate,
    required this.total,
  });

  final double weight;
  final RateUnit unit;
  final double rate;
  final double total;
}

class _JewelryResult {
  const _JewelryResult({
    required this.grams,
    required this.gold,
    required this.making,
    required this.wastage,
    required this.total,
  });

  final double grams;
  final double gold;
  final double making;
  final double wastage;
  final double total;
}

TextSpan _mono(String text, {bool bold = false, bool italic = false}) {
  return TextSpan(
    text: text,
    style: monoStyle(
      fontSize: 14,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: GoldColors.ink,
      height: 1.45,
    ).copyWith(fontStyle: italic ? FontStyle.italic : null),
  );
}

Widget _monoLine(List<InlineSpan> spans) {
  return Text.rich(TextSpan(children: spans));
}

class _FieldSet extends StatelessWidget {
  const _FieldSet({required this.legend, required this.child});

  final String legend;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: GoldColors.line),
              borderRadius: BorderRadius.circular(6),
            ),
            padding: const EdgeInsets.fromLTRB(10, 14, 10, 11),
            child: child,
          ),
          Positioned(
            left: 8,
            top: -7,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                legend.toUpperCase(),
                style: sansStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: GoldColors.ink,
                  letterSpacing: 0.35,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 3),
      child: Text(
        text,
        style: sansStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w400,
          color: GoldColors.bodyText,
        ),
      ),
    );
  }
}

class _CalcInput extends StatelessWidget {
  const _CalcInput({
    required this.controller,
    this.hint,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String? hint;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: GoldColors.line),
    );
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.done,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      cursorColor: GoldColors.accent,
      style: monoStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: GoldColors.ink,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        hintText: hint,
        hintStyle: monoStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF949494),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: GoldColors.accent, width: 2),
        ),
      ),
    );
  }
}

class _Select<T> extends StatelessWidget {
  const _Select({
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
  });

  final T value;
  final List<T> items;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: GoldColors.line),
        borderRadius: BorderRadius.circular(6),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          borderRadius: BorderRadius.circular(6),
          dropdownColor: Colors.white,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 20,
            color: GoldColors.ink,
          ),
          style: monoStyle(
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: GoldColors.ink,
          ),
          items: [
            for (final item in items)
              DropdownMenuItem<T>(
                value: item,
                child: Text(
                  labelOf(item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: monoStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: GoldColors.ink,
                  ),
                ),
              ),
          ],
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
        ),
      ),
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  const _PrimaryAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Align(
        alignment: Alignment.centerRight,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: GoldColors.ink,
            foregroundColor: Colors.white,
            minimumSize: const Size(136, 48),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
              side: const BorderSide(color: GoldColors.ink),
            ),
            textStyle: sansStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.15,
            ),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.pending,
    required this.pendingText,
    this.children = const [],
  });

  final bool pending;
  final String pendingText;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 42),
      margin: const EdgeInsets.only(top: 9),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        border: Border.all(color: GoldColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'RESULT',
            style: sansStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: GoldColors.muted,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 4),
          if (pending)
            Text(
              pendingText,
              style: monoStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: GoldColors.muted,
                height: 1.45,
              ).copyWith(fontStyle: FontStyle.italic),
            )
          else
            ...children,
        ],
      ),
    );
  }
}
