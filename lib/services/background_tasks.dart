import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../data/prices_repository.dart';
import 'notification_service.dart';
import 'price_updater.dart';

/// Registers and runs the 30-minute price check. The periodic task is handed
/// to Android WorkManager (and iOS BGTaskScheduler); the task itself is a
/// no-op before 8:00 AM local time.
class PriceCheckTask {
  static const String uniqueName = 'com.bihanitech.goldmandu.priceCheck';
  static const String taskName = 'goldPriceCheck';
  static const int startHour = 8;
  static const Duration interval = Duration(minutes: 30);

  static Future<void> register() async {
    await Workmanager().initialize(callbackDispatcher);
    await Workmanager().registerPeriodicTask(
      uniqueName,
      taskName,
      frequency: interval,
      initialDelay: initialDelay(DateTime.now()),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
  }

  /// First check lands on the next half-hour slot, or at 8:00 if it is still
  /// before the daily start time.
  static Duration initialDelay(DateTime now) {
    final eight = DateTime(now.year, now.month, now.day, startHour);
    if (now.isBefore(eight)) return eight.difference(now);
    final minutes = 30 - (now.minute % 30);
    return Duration(minutes: minutes);
  }

  static Future<bool> run({DateTime? now}) async {
    final current = now ?? DateTime.now();
    if (current.hour < startHour) return true;

    final prefs = await SharedPreferences.getInstance();
    final updater = PriceUpdater(
      repository: PricesRepository(prefs: prefs),
      notifications: NotificationService(),
      prefs: prefs,
    );
    if (!updater.alertsEnabled) return true;

    try {
      await updater.update();
    } catch (error, stack) {
      debugPrint('GoldMandu background price check failed: $error\n$stack');
    }
    return true;
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) => PriceCheckTask.run());
}
