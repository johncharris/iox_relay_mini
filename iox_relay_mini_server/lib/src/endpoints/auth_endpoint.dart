import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:serverpod/serverpod.dart';

import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/database/database.dart' as db;

/// Authentication endpoint for login, logout, password management, and
/// session validation.
///
/// This endpoint does NOT require login globally so that [login] can be
/// called without a token. Methods that need authentication check the
/// token manually via [_authenticatedUserId].
class AuthEndpoint extends Endpoint {
  @override
  bool get requireLogin => false;

  // ── Public: login ────────────────────────────────────────────────────

  /// Authenticate with [username] and [password].
  ///
  /// Returns an [AuthResponse] containing a bearer token on success.
  Future<AuthResponse> login(
    Session session,
    String username,
    String password,
  ) async {
    final database = db.DatabaseProvider.instance;
    final passwordHash = sha256.convert(utf8.encode(password)).toString();

    final user = await (database.select(database.users)
          ..where((u) => u.username.equals(username))
          ..where((u) => u.passwordHash.equals(passwordHash)))
        .getSingleOrNull();

    if (user == null) {
      return AuthResponse(
        success: false,
        message: 'Invalid username or password',
      );
    }

    // Generate a cryptographically-random token.
    final token = _generateToken();
    final now = DateTime.now();

    await database.into(database.sessions).insert(
          db.SessionsCompanion.insert(
            userId: user.id,
            token: token,
            createdAt: now,
            expiresAt: now.add(const Duration(days: 30)),
          ),
        );

    // Housekeeping – remove expired sessions in the background.
    database.cleanExpiredSessions();

    return AuthResponse(
      success: true,
      token: token,
      username: user.username,
    );
  }

  // ── Requires auth: changePassword ────────────────────────────────────

  /// Change the password for the currently-authenticated user.
  ///
  /// The caller must supply their [currentPassword] for verification.
  Future<bool> changePassword(
    Session session,
    String currentPassword,
    String newPassword,
  ) async {
    final userId = await _authenticatedUserId(session);
    if (userId == null) return false;

    final database = db.DatabaseProvider.instance;

    final user = await (database.select(database.users)
          ..where((u) => u.id.equals(userId)))
        .getSingleOrNull();
    if (user == null) return false;

    // Verify current password.
    final currentHash =
        sha256.convert(utf8.encode(currentPassword)).toString();
    if (user.passwordHash != currentHash) return false;

    // Update to new password hash.
    final newHash = sha256.convert(utf8.encode(newPassword)).toString();
    await (database.update(database.users)
          ..where((u) => u.id.equals(userId)))
        .write(db.UsersCompanion(passwordHash: Value(newHash)));

    return true;
  }

  // ── Requires auth: logout ────────────────────────────────────────────

  /// Delete the session identified by the current bearer token.
  Future<bool> logout(Session session) async {
    final token = session.authenticationKey;
    if (token == null || token.isEmpty) return false;

    final database = db.DatabaseProvider.instance;
    final deleted = await (database.delete(database.sessions)
          ..where((s) => s.token.equals(token)))
        .go();

    return deleted > 0;
  }

  // ── Requires auth: validateSession ───────────────────────────────────

  /// Returns `true` when the bearer token attached to [session] is valid
  /// and has not expired.
  Future<bool> validateSession(Session session) async {
    final userId = await _authenticatedUserId(session);
    return userId != null;
  }

  // ── Helpers ──────────────────────────────────────────────────────────

  /// Look up the user ID from the bearer token on the current [session].
  ///
  /// Returns `null` if no token is present, the session row is missing, or
  /// the session has expired.
  Future<int?> _authenticatedUserId(Session session) async {
    final token = session.authenticationKey;
    if (token == null || token.isEmpty) return null;

    final database = db.DatabaseProvider.instance;
    final row = await (database.select(database.sessions)
          ..where((s) => s.token.equals(token))
          ..where((s) => s.expiresAt.isBiggerThanValue(DateTime.now())))
        .getSingleOrNull();

    return row?.userId;
  }

  /// Generate a 64-character hex token from 32 random bytes.
  String _generateToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}
