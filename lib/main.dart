import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/prices_repository.dart';
import 'services/background_tasks.dart';
import 'services/notification_service.dart';
import 'services/price_updater.dart';
import 'theme/gold_theme.dart';
import 'ui/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final repository = PricesRepository(prefs: prefs);
  final notifications = NotificationService();
  try {
    await notifications.initialize();
  } catch (error) {
    debugPrint('Local notifications unavailable: $error');
  }
  final updater = PriceUpdater(
    repository: repository,
    notifications: notifications,
    prefs: prefs,
  );

  unawaited(
    PriceCheckTask.register().catchError((Object error) {
      debugPrint('Background price checks unavailable: $error');
    }),
  );

  runApp(
    GoldManduApp(
      prefs: prefs,
      repository: repository,
      updater: updater,
      notifications: notifications,
    ),
  );
}

class GoldManduApp extends StatelessWidget {
  const GoldManduApp({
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
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoldMandu',
      debugShowCheckedModeBanner: false,
      theme: GoldTheme.build(),
      home: HomePage(
        prefs: prefs,
        repository: repository,
        updater: updater,
        notifications: notifications,
      ),
    );
  }
}
