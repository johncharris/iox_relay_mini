import 'package:drift/drift.dart';
import 'package:serverpod/serverpod.dart';
import 'package:iox_relay_mini_server/src/database/database.dart' as db;

/// Custom Serverpod authentication handler for IOX Relay Mini.
///
/// Looks up the provided token in the Sessions table via Drift.
/// Returns [AuthenticationInfo] with the userId and an empty scope set
/// if a valid, non-expired session is found; otherwise returns null.
Future<AuthenticationInfo?> authHandler(Session session, String token) async {
  final database = db.DatabaseProvider.instance;

  final sessionRow = await (database.select(database.sessions)
        ..where((s) => s.token.equals(token))
        ..where(
            (s) => s.expiresAt.isBiggerThanValue(DateTime.now())))
      .getSingleOrNull();

  if (sessionRow == null) return null;

  return AuthenticationInfo(sessionRow.userId.toString(), {},
      authId: sessionRow.token);
}
