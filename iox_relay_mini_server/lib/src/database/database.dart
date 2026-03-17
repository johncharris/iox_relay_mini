import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sql3;

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Relays,
    RelayRules,
    RelayEvents,
    AppSettings,
    Users,
    Sessions,
    PortForwards,
    VoltageReadings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase({String? dbPath}) : super(_openConnection(dbPath));

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.createTable(voltageReadings);
          }
        },
      );

  // ── Relay Event Retention ──────────────────────────────────────────────

  Future<int> cleanOldEvents({int retainDays = 30}) async {
    final cutoff = DateTime.now().subtract(Duration(days: retainDays));
    return (delete(relayEvents)
          ..where((e) => e.timestamp.isSmallerThanValue(cutoff)))
        .go();
  }

  // ── Voltage Reading Retention ─────────────────────────────────────────

  Future<int> cleanOldVoltageReadings({int retainDays = 90}) async {
    final cutoff = DateTime.now().subtract(Duration(days: retainDays));
    return (delete(voltageReadings)
          ..where((r) => r.timestamp.isSmallerThanValue(cutoff)))
        .go();
  }

  // ── Session Cleanup ────────────────────────────────────────────────────

  Future<int> cleanExpiredSessions() async {
    final now = DateTime.now();
    return (delete(sessions)
          ..where((s) => s.expiresAt.isSmallerThanValue(now)))
        .go();
  }

  static QueryExecutor _openConnection([String? dbPath]) {
    final path = dbPath ?? '/opt/iox-relay/data';
    final dbFolder = Directory(path);
    if (!dbFolder.existsSync()) {
      dbFolder.createSync(recursive: true);
    }
    final file = File('${dbFolder.path}/iox_relay_mini.db');
    return NativeDatabase.createInBackground(file);
  }
}

/// Global singleton for database access from services.
class DatabaseProvider {
  static AppDatabase? _instance;

  static void initialize(AppDatabase db) {
    _instance = db;
  }

  static AppDatabase get instance {
    if (_instance == null) {
      throw StateError('DatabaseProvider not initialized. '
          'Call DatabaseProvider.initialize() first.');
    }
    return _instance!;
  }
}
