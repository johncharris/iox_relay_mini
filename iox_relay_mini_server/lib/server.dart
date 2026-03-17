import 'dart:async';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

import 'src/auth/auth_handler.dart';
import 'src/database/database.dart';
import 'src/generated/endpoints.dart';
import 'src/generated/protocol.dart';
import 'src/services/iox_net_service.dart';
import 'src/services/notification_service.dart';
import 'src/services/power_monitor_service.dart';
import 'src/services/relay_scheduler_service.dart';
import 'src/services/relay_service.dart';
import 'src/services/reset_service.dart';
import 'src/services/rtc_service.dart';
import 'src/services/seed_service.dart';

void run(List<String> args) async {
  final pod = Serverpod(
    args,
    Protocol(),
    Endpoints(),
    authenticationHandler: authHandler,
  );

  // Serve static files for the Jaspr web application (SPA with client-side routing)
  pod.webServer.addRoute(
    SpaRoute(
      Directory('web/static'),
      fallback: File('web/static/index.html'),
      cacheControlFactory: StaticRoute.public(maxAge: Duration(hours: 1)),
    ),
    '/',
  );

  await pod.start();

  // Initialize Drift/SQLite database
  // Use local data directory in development, /opt/iox-relay/data in production
  final runMode = args.contains('--mode')
      ? args[args.indexOf('--mode') + 1]
      : 'development';
  final dbPath = runMode == 'production' ? null : 'data';
  final db = AppDatabase(dbPath: dbPath);
  DatabaseProvider.initialize(db);
  print('SQLite database initialized (path: ${dbPath ?? "/opt/iox-relay/data"})');

  // Seed default data (admin user, relays, settings)
  await SeedService(db).seed();

  // Initialize relay GPIO pins
  await RelayService.instance.initRelays();
  print('Relay GPIO pins initialized');

  // Initialize RTC (hardware clock sync)
  RtcService.instance.init();

  // Initialize power monitor (INA226 voltage reading)
  PowerMonitorService.instance.init();

  // Initialize relay scheduler (cron rules + ping monitoring)
  await RelaySchedulerService.instance.init();
  print('Relay scheduler initialized');

  // Initialize reset service (hardware button)
  ResetService.instance.init();

  // Initialize IoxNet service
  print('Initializing IoxNet service...');
  try {
    await IoxNetService.initialize();
    print('IoxNet service initialization completed');
  } catch (e) {
    print('ERROR during IoxNet initialization: $e');
  }

  // Run daily event cleanup
  Timer.periodic(Duration(hours: 24), (_) async {
    try {
      final deleted = await db.cleanOldEvents(retainDays: 30);
      if (deleted > 0) print('Cleaned $deleted old relay events');
      final deletedVoltage = await db.cleanOldVoltageReadings(retainDays: 90);
      if (deletedVoltage > 0) print('Cleaned $deletedVoltage old voltage readings');
      await db.cleanExpiredSessions();
    } catch (e) {
      print('Error during daily cleanup: $e');
    }
  });

  // Send device restart notification (in background)
  NotificationService.instance.sendDeviceRestartNotification().catchError(
        (error) => print('Error sending restart notification: $error'),
      );

  print('IOX Relay Mini startup complete');
}
