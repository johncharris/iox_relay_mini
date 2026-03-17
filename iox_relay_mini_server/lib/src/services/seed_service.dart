import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:iox_relay_mini_server/src/database/database.dart';

/// Seeds default data on first run using Drift/SQLite.
///
/// Creates an admin user with default credentials, four default relays
/// mapped to GPIO pins 42/41/57/58, and a default settings row.
class SeedService {
  final AppDatabase db;
  SeedService(this.db);

  Future<void> seed() async {
    // ── Seed admin user ────────────────────────────────────────────────
    final existingUsers = await db.select(db.users).get();
    if (existingUsers.isEmpty) {
      final passwordHash = sha256.convert(utf8.encode('admin')).toString();
      await db.into(db.users).insert(UsersCompanion.insert(
            username: 'admin',
            passwordHash: passwordHash,
            createdAt: DateTime.now(),
          ));
      print('Created default admin user');
    }

    // ── Seed relays ────────────────────────────────────────────────────
    final existingRelays = await db.select(db.relays).get();
    if (existingRelays.isEmpty) {
      final defaultRelays = [
        RelaysCompanion.insert(relayNumber: 1, name: 'Relay 1', gpioPin: 42),
        RelaysCompanion.insert(relayNumber: 2, name: 'Relay 2', gpioPin: 41),
        RelaysCompanion.insert(relayNumber: 3, name: 'Relay 3', gpioPin: 57),
        RelaysCompanion.insert(relayNumber: 4, name: 'Relay 4', gpioPin: 58),
      ];
      for (final relay in defaultRelays) {
        await db.into(db.relays).insert(relay);
      }
      print('Created 4 default relays');
    }

    // ── Seed settings ──────────────────────────────────────────────────
    final existingSettings = await db.select(db.appSettings).get();
    if (existingSettings.isEmpty) {
      await db.into(db.appSettings).insert(AppSettingsCompanion.insert());
      print('Created default settings');
    }

    // ── Update device start time ───────────────────────────────────────
    final settings = await db.select(db.appSettings).getSingle();
    await (db.update(db.appSettings)
          ..where((s) => s.id.equals(settings.id)))
        .write(AppSettingsCompanion(deviceStartTime: Value(DateTime.now())));
  }
}
