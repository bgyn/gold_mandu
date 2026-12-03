import 'package:shared_preferences/shared_preferences.dart';

import '../data/prices_repository.dart';
import '../models/price_summary.dart';
import 'notification_service.dart';

/// Fetches live rates, refreshes the cache and raises a notification when a
/// rate publication newer than the last one we announced appears.
class PriceUpdater {
  PriceUpdater({
    required this.repository,
    required this.notifications,
    required this.prefs,
  });

  static const String alertsEnabledKey = 'alerts_enabled';
  static const String lastNotifiedKey = 'last_notified_fingerprint';
  static const String lastCheckKey = 'last_check_epoch_ms';

  final PricesRepository repository;
  final NotificationService notifications;
  final SharedPreferences prefs;

  bool get alertsEnabled => prefs.getBool(alertsEnabledKey) ?? true;

  Future<void> setAlertsEnabled(bool enabled) async {
    await prefs.setBool(alertsEnabledKey, enabled);
  }

  DateTime? get lastCheckedAt {
    final epochMs = prefs.getInt(lastCheckKey);
    return epochMs == null ? null : DateTime.fromMillisecondsSinceEpoch(epochMs);
  }

  Future<PriceSummary> update({bool allowNotify = true}) async {
    final entries = await repository.fetchLive();
    final summary = PriceSummary.fromEntries(entries, fetchedAt: DateTime.now());
    await prefs.setInt(lastCheckKey, DateTime.now().millisecondsSinceEpoch);

    if (allowNotify) {
      await _notifyIfNew(summary);
    }
    return summary;
  }

  Future<void> _notifyIfNew(PriceSummary summary) async {
    final fingerprint = summary.latest.fingerprint;
    final lastNotified = prefs.getString(lastNotifiedKey);

    // First run establishes a baseline without buzzing the user.
    if (lastNotified == null) {
      await prefs.setString(lastNotifiedKey, fingerprint);
      return;
    }
    if (lastNotified == fingerprint) return;

    await prefs.setString(lastNotifiedKey, fingerprint);
    if (!alertsEnabled) return;

    await notifications.showPriceUpdate(summary);
  }
}
