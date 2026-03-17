import 'package:drift/drift.dart';
import 'package:serverpod/serverpod.dart';

import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/database/database.dart' as db;
import 'package:iox_relay_mini_server/src/services/converter.dart';

/// Provides voltage reading history and CSV export.
class VoltageHistoryEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Return all voltage readings ordered ascending (oldest first) for charting.
  Future<List<VoltageReading>> getVoltageReadings(Session session) async {
    final database = db.DatabaseProvider.instance;

    final rows = await (database.select(database.voltageReadings)
          ..orderBy([(r) => OrderingTerm.asc(r.timestamp)]))
        .get();

    return rows.map(voltageReadingFromRow).toList();
  }

  /// Return all voltage readings as a CSV string for download.
  Future<String> exportVoltageReadingsCsv(Session session) async {
    final database = db.DatabaseProvider.instance;

    final rows = await (database.select(database.voltageReadings)
          ..orderBy([(r) => OrderingTerm.asc(r.timestamp)]))
        .get();

    final buf = StringBuffer('timestamp,voltage\n');
    for (final row in rows) {
      buf.writeln('${row.timestamp.toIso8601String()},${row.voltage}');
    }
    return buf.toString();
  }
}
