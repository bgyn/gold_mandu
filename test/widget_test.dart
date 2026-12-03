import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gold_mandu/core/calculator.dart';
import 'package:gold_mandu/core/formatters.dart';
import 'package:gold_mandu/data/prices_repository.dart';
import 'package:gold_mandu/models/price_entry.dart';
import 'package:gold_mandu/models/price_summary.dart';
import 'package:gold_mandu/services/notification_service.dart';
import 'package:gold_mandu/services/price_updater.dart';
import 'package:gold_mandu/theme/gold_theme.dart';
import 'package:gold_mandu/ui/home_page.dart';
import 'package:gold_mandu/ui/widgets/price_line_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';

PriceEntry _entry({
  required String day,
  required double fineGoldTola,
  required double tejabiGoldTola,
  required double silverTola,
  String month = 'Mansir',
  String year = '2083',
}) {
  return PriceEntry(
    day: day,
    month: month,
    year: year,
    fineGoldTenGrams: fineGoldTola / 11.6638 * 10,
    tejabiGoldTenGrams: tejabiGoldTola / 11.6638 * 10,
    silverTenGrams: silverTola / 11.6638 * 10,
    fineGoldTola: fineGoldTola,
    tejabiGoldTola: tejabiGoldTola,
    silverTola: silverTola,
  );
}

final List<PriceEntry> _sampleEntries = [
  _entry(day: '16', fineGoldTola: 244300, tejabiGoldTola: 231755, silverTola: 3300),
  _entry(day: '17', fineGoldTola: 249700, tejabiGoldTola: 237215, silverTola: 3355),
];

class _FakeRepository extends PricesRepository {
  _FakeRepository({required super.prefs});

  @override
  Future<List<PriceEntry>> fetchLive() async => _sampleEntries;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('formatters', () {
    test('groups digits the Nepali way', () {
      expect(groupDigits(700), '700');
      expect(groupDigits(3355), '3,355');
      expect(groupDigits(249700), '2,49,700');
      expect(groupDigits(1234567), '12,34,567');
    });

    test('formats money and changes', () {
      expect(formatNpr(249700), 'Rs. 2,49,700');
      expect(formatNpr(3355), 'Rs. 3,355');
      expect(formatNpr(681.5), 'Rs. 681.50');
      expect(formatSignedNpr(5400), '+Rs. 5,400');
      expect(formatSignedNpr(-1200), '\u2212Rs. 1,200');
      expect(formatPercent(2.2104), '+2.21%');
      expect(formatPercent(-1.5), '\u22121.50%');
    });

    test('uses compact axis labels', () {
      expect(formatCompactNpr(249700), '2.50L');
      expect(formatCompactNpr(3355), '3.4k');
    });
  });

  group('price data', () {
    test('parses string values from the GoldMandu feed', () {
      final entry = PriceEntry.fromJson({
        'day': '17',
        'month': 'Mansir',
        'year': '2083',
        'fine_gold_gram': '214080',
        'tejabi_gold_gram': '203376',
        'silver_gram': '2876',
        'fine_gold_tola': '249700',
        'tejabi_gold_tola': '237215',
        'silver_tola': '3355',
      });

      expect(entry.dateLabel, '17 Mansir 2083');
      expect(entry.fineGoldTola, 249700);
      expect(entry.silverTenGrams, 2876);
      expect(entry.isValid, isTrue);
    });

    test('computes deltas and insights', () {
      final summary = PriceSummary.fromEntries(_sampleEntries);

      expect(summary.latest.dateLabel, '17 Mansir 2083');
      expect(summary.fineGold.delta, 5400);
      expect(summary.fineGold.percent, closeTo(2.2104, 0.001));
      expect(summary.metals[1].delta, 5460);
      expect(summary.metals[2].delta, 55);
      expect(summary.sevenDayAverage, 247000);
      expect(summary.monthHigh, 249700);
      expect(summary.monthLow, 244300);
      expect(summary.goldSilverRatio, closeTo(74.42, 0.01));

      expect(
        summary.notificationBody,
        'Fine 24K: Rs. 2,49,700 (+Rs. 5,400)\n'
        'Tejabi 22K: Rs. 2,37,215 (+Rs. 5,460)\n'
        'Silver: Rs. 3,355 (+Rs. 55)',
      );
    });
  });

  group('calculator', () {
    test('converts tola into every Nepali weight unit', () {
      final rows = convertUnits(2, WeightUnit.tola);
      expect(rows.map((row) => '${row.label}=${row.value}'), [
        'Gram=23.32',
        'Tola=2',
        'Aana (आना)=32',
        'Masha (माशा)=24',
        'Ratti / Lal (रत्ती)=192',
      ]);
    });

    test('breaks weights into jewelry style', () {
      expect(jewelryStyle(23.32), '2 tola');
      expect(jewelryStyle(11.66), '1 tola');
      expect(jewelryStyle(0.3), '0.41 aana');
      expect(trimFixed(2.0), '2');
      expect(trimFixed(23.32), '23.32');
    });

    test('formats rupee amounts with Nepali grouping', () {
      expect(formatRs(249700), 'Rs. 2,49,700');
      expect(formatRs(249450.3), 'Rs. 2,49,450');
      expect(formatRs(681.5), 'Rs. 682');
    });

    test('projects a SIP with compound monthly returns', () {
      final projection = projectSip(
        initial: 100000,
        monthly: 5000,
        years: 5,
        annualReturnPercent: 8,
      );
      expect(projection.invested, 400000);
      expect(projection.projected, greaterThan(500000));
      expect(projection.gain, closeTo(projection.projected - 400000, 0.001));
    });

    test('treats a zero return as the site default of 8%', () {
      final zero = projectSip(
        initial: 100000,
        monthly: 0,
        years: 1,
        annualReturnPercent: 0,
      );
      final eight = projectSip(
        initial: 100000,
        monthly: 0,
        years: 1,
        annualReturnPercent: 8,
      );
      expect(zero.projected, closeTo(eight.projected, 0.001));
    });

    test('prices metal from the latest published rate', () {
      final entry = _sampleEntries.last;
      expect(metalRate(entry, Metal.fine, RateUnit.tola), 249700);
      expect(metalRate(entry, Metal.silver, RateUnit.tola), 3355);
      expect(
        metalRate(entry, Metal.fine, RateUnit.tenGrams),
        entry.fineGoldTenGrams,
      );
    });
  });

  testWidgets('calculator page converts weights', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = _FakeRepository(prefs: prefs);
    final notifications = NotificationService();
    final updater = PriceUpdater(
      repository: repository,
      notifications: notifications,
      prefs: prefs,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: GoldTheme.build(),
        home: HomePage(
          prefs: prefs,
          repository: repository,
          updater: updater,
          notifications: notifications,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calculator'));
    await tester.pumpAndSettle();
    expect(find.text('Gold & silver calculator'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '2');
    await tester.tap(find.text('Convert'));
    await tester.pumpAndSettle();

    expect(find.textContaining('23.32', findRichText: true), findsOneWidget);
    expect(
      find.textContaining('Jewelry style:', findRichText: true),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('price history chart shows a tooltip while touched', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        theme: GoldTheme.build(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: PriceLineChart(
              labels: const ['16 Mansir 2083', '17 Mansir 2083'],
              values: const [244300, 249700],
              color: GoldColors.accent,
            ),
          ),
        ),
      ),
    );

    expect(
      find.bySemanticsLabel('Price history chart'),
      findsOneWidget,
    );

    final chart = find.byType(PriceLineChart);
    final rect = tester.getRect(chart);
    await tester.tapAt(Offset(rect.left + rect.width * 0.3, rect.center.dy));
    await tester.pump();

    expect(
      find.bySemanticsLabel(RegExp(r'16 Mansir 2083: Rs\. 2,44,300')),
      findsOneWidget,
    );

    await tester.tapAt(Offset(rect.right - 54, rect.center.dy));
    await tester.pump();

    expect(
      find.bySemanticsLabel(RegExp(r'17 Mansir 2083: Rs\. 2,49,700')),
      findsOneWidget,
    );

    semantics.dispose();
  });

  testWidgets('home page renders rates and insights', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = _FakeRepository(prefs: prefs);
    final notifications = NotificationService();
    final updater = PriceUpdater(
      repository: repository,
      notifications: notifications,
      prefs: prefs,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: GoldTheme.build(),
        home: HomePage(
          prefs: prefs,
          repository: repository,
          updater: updater,
          notifications: notifications,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GoldMandu'), findsOneWidget);
    expect(find.text('Nepal gold & silver prices'), findsOneWidget);
    expect(find.textContaining('AUTO-CHECK'), findsNothing);
    expect(find.text('Rs. 2,49,700'), findsWidgets);
    expect(find.text("Today's rates (NPR)"), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
