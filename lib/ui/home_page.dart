import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/formatters.dart';
import '../data/prices_repository.dart';
import '../models/price_summary.dart';
import '../services/background_tasks.dart';
import '../services/notification_service.dart';
import '../services/price_updater.dart';
import '../theme/gold_theme.dart';
import 'calculator_page.dart';
import 'widgets/history_card.dart';
import 'widgets/insights_table.dart';
import 'widgets/price_card.dart';
import 'widgets/site_header.dart';
import 'widgets/status_panels.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.prefs,
    required this.repository,
    required this.updater,
    required this.notifications,
  });

  final SharedPreferences prefs;
  final PricesRepository repository;
  final PriceUpdater updater;
  final NotificationService notifications;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  static const String _permissionAskedKey = 'notification_permission_asked';

  PriceSummary? _summary;
  bool _loading = false;
  String? _error;
  bool _alertsEnabled = true;
  HistoryMetal _metal = HistoryMetal.fineGold;
  ChartRange _range = ChartRange.sixMonths;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _alertsEnabled = widget.updater.alertsEnabled;

    final cached = widget.repository.readCached();
    if (cached != null) {
      _summary = PriceSummary.fromEntries(
        cached,
        fetchedAt: widget.repository.cachedAt,
      );
    }

    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(PriceCheckTask.interval, (_) => _scheduledTick());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeAskPermission();
      _refresh(silent: true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh(silent: true);
    }
  }

  void _scheduledTick() {
    if (DateTime.now().hour < PriceCheckTask.startHour) return;
    _refresh(silent: true);
  }

  Future<void> _maybeAskPermission() async {
    if (widget.prefs.getBool(_permissionAskedKey) ?? false) return;
    await widget.prefs.setBool(_permissionAskedKey, true);
    try {
      await widget.notifications.requestPermission();
    } catch (error) {
      debugPrint('Notification permission unavailable: $error');
    }
  }

  Future<void> _refresh({bool silent = false}) async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final summary = await widget.updater.update();
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
      });
      if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Update failed \u2014 ${error.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleAlerts(bool value) async {
    if (value) {
      var granted = false;
      try {
        granted = await widget.notifications.requestPermission();
      } catch (error) {
        debugPrint('Notification permission unavailable: $error');
      }
      if (!mounted) return;
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Notifications are blocked. Allow them in system settings to '
              'receive price alerts.',
            ),
          ),
        );
      }
    }
    await widget.updater.setAlertsEnabled(value);
    if (!mounted) return;
    setState(() => _alertsEnabled = value);
  }

  void _openCalculator() {
    final summary = _summary;
    if (summary == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CalculatorPage(
          latest: summary.latest,
          asOfLabel: summary.asOfLabel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SiteHeader(
              active: SiteTab.prices,
              loading: _loading,
              onRefresh: () => _refresh(),
              onCalculator: _summary == null ? null : _openCalculator,
            ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    final summary = _summary;
    if (summary == null) {
      if (_loading) {
        return const Center(child: CircularProgressIndicator());
      }
      return _ErrorView(message: _error, onRetry: () => _refresh());
    }

    return RefreshIndicator(
      onRefresh: () => _refresh(),
      color: GoldColors.accent,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          const Text(
            'Nepal gold & silver prices',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontFamilyFallback: ['Times New Roman', 'Noto Serif', 'serif'],
              fontSize: 25,
              fontWeight: FontWeight.w700,
              height: 1.15,
              color: GoldColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'As of ${summary.asOfLabel} \u00b7 ${summary.tradingDays} trading days',
            style: sansStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
              color: GoldColors.muted,
            ),
          ),
          const SizedBox(height: 12),
          const _SectionTitle("Today's rates (NPR)"),
          const SizedBox(height: 10),
          for (final quote in summary.metals) PriceCard(quote: quote),
          const SizedBox(height: 10),
          const _SectionTitle('Market insights'),
          const SizedBox(height: 10),
          InsightsTable(summary: summary),
          const SizedBox(height: 22),
          const _SectionTitle('Price history'),
          const SizedBox(height: 10),
          HistoryCard(
            summary: summary,
            metal: _metal,
            range: _range,
            onMetalChanged: (metal) => setState(() => _metal = metal),
            onRangeChanged: (range) => setState(() => _range = range),
          ),
          const SizedBox(height: 22),
          AlertsPanel(enabled: _alertsEnabled, onChanged: _toggleAlerts),
          const SizedBox(height: 16),
          const FooterNote(),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Georgia',
        fontFamilyFallback: ['Times New Roman', 'Noto Serif', 'serif'],
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: GoldColors.ink,
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Couldn't load rates",
              style: TextStyle(
                fontFamily: 'Georgia',
                fontFamilyFallback: ['Times New Roman', 'Noto Serif', 'serif'],
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: GoldColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message ?? 'Check your connection and try again.',
              textAlign: TextAlign.center,
              style: sansStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: GoldColors.muted,
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: GoldColors.ink,
                side: const BorderSide(color: GoldColors.line),
                shape: const RoundedRectangleBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
              ),
              child: Text(
                'Try again',
                style: sansStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: GoldColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
