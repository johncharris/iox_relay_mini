import 'dart:async';
import 'dart:io';

import 'package:dart_periphery/dart_periphery.dart';
import 'package:iox_relay_mini_server/src/database/database.dart';
import 'package:iox_relay_mini_server/src/services/seed_service.dart';

/// Monitors the hardware reset button (GPIO 21, pull-up).
///
/// When the button is held for 5 seconds, performs a factory reset:
/// deletes all rows from all Drift tables and re-seeds default data,
/// then exits the process (systemd will restart it).
///
/// Simplified for Drift: instead of dropping PostgreSQL databases, we
/// delete all rows and re-run the seed service.
class ResetService {
  static final ResetService instance = ResetService._();

  ResetService._();

  GPIO? _resetPin;
  // ignore: unused_field
  Timer? _gpioReadTimer;

  DateTime? buttonDownTime;
  bool buttonPressed = false;

  void init() {
    try {
      _resetPin = GPIO.sysfs(21, GPIOdirection.gpioDirIn);
      _resetPin?.setGPIObias(GPIObias.gpioBiasPullUp);

      _gpioReadTimer = Timer.periodic(
          Duration(milliseconds: 100), (_) => readButtonState());
    } catch (e) {
      print('Error initializing reset button GPIO: $e');
    }
  }

  void readButtonState() {
    if (_resetPin == null) return;

    var reading = _resetPin!.read();
    // Pull-up: true = not pressed, false = pressed
    var isPressed = !reading;

    if (isPressed == buttonPressed) return;

    if (isPressed && !buttonPressed) {
      // Button just pressed
      print('Reset button pressed');
      buttonPressed = true;
      buttonDownTime = DateTime.now();
    } else if (!isPressed && buttonPressed) {
      // Button just released
      print('Reset button released');
      buttonPressed = false;
      if (buttonDownTime != null &&
          buttonDownTime!
              .add(Duration(seconds: 5))
              .isBefore(DateTime.now())) {
        reset();
      }
    }
  }

  Future<void> reset() async {
    print('=== FACTORY RESET STARTING ===');

    final db = DatabaseProvider.instance;

    try {
      // Delete all rows from all tables (order matters for foreign keys)
      print('Deleting relay events...');
      await db.delete(db.relayEvents).go();

      print('Deleting relay rules...');
      await db.delete(db.relayRules).go();

      print('Deleting sessions...');
      await db.delete(db.sessions).go();

      print('Deleting port forwards...');
      await db.delete(db.portForwards).go();

      print('Deleting relays...');
      await db.delete(db.relays).go();

      print('Deleting users...');
      await db.delete(db.users).go();

      print('Deleting settings...');
      await db.delete(db.appSettings).go();

      print('All tables cleared.');

      // Re-seed default data
      print('Re-seeding default data...');
      final seedService = SeedService(db);
      await seedService.seed();

      print('=== FACTORY RESET COMPLETE ===');
      print('Server will now exit and restart...');

      exit(0);
    } catch (e) {
      print('ERROR during factory reset: $e');
    }
  }
}
