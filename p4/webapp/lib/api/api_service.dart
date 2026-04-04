import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'api_client.dart';
import 'models.dart';

/// Typed API methods replacing all `podClient.*` call sites.
/// All methods are static and delegate to [ApiClient.instance].
class ApiService {
  ApiService._();
  static final _c = ApiClient.instance;

  // ── Auth ──────────────────────────────────────────────────────────────────

  static Future<AuthResponse> login(String username, String password) async {
    final j = await _c.post('api/auth/login', {'username': username, 'password': password});
    return AuthResponse.fromJson(j as Map<String, dynamic>);
  }

  static Future<bool> logout() async {
    try { await _c.post('api/auth/logout'); } catch (_) {}
    return true;
  }

  static Future<bool> validateSession() async {
    try {
      final j = await _c.get('api/auth/validate');
      return j == true || j == 'true';
    } catch (_) { return false; }
  }

  static Future<bool> changePassword(String currentPassword, String newPassword) async {
    final j = await _c.post('api/auth/change-password', {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
    return (j as Map<String, dynamic>?)?['success'] == true;
  }

  // ── Relays ────────────────────────────────────────────────────────────────

  static Future<List<Relay>> getRelays() async {
    final j = await _c.get('api/relays') as List<dynamic>;
    return j.map((e) => Relay.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<Relay?> getRelayByNumber(int number) async {
    final j = await _c.get('api/relays/by-number/$number');
    if (j == null) return null;
    return Relay.fromJson(j as Map<String, dynamic>);
  }

  static Future<Relay> updateRelay(Relay relay) async {
    final j = await _c.put('api/relays/${relay.id}', relay.toJson());
    return Relay.fromJson(j as Map<String, dynamic>);
  }

  static Future<void> setRelayEnergizedState(int relayId, bool energized, [String? reason]) async {
    await _c.post('api/relays/$relayId/state', {
      'energized': energized,
      if (reason != null) 'reason': reason,
    });
  }

  static Future<void> cycleRelay(int relayId, [String? reason]) async {
    await _c.post('api/relays/$relayId/cycle', {
      if (reason != null) 'reason': reason,
    });
  }

  /// WebSocket stream of relay updates.
  static Stream<Relay> relayStream() {
    final socket = _c.ws('ws/relays');
    final controller = StreamController<Relay>.broadcast();

    socket.onmessage = (web.MessageEvent event) {
      try {
        final data = jsonDecode(event.data.toString()) as Map<String, dynamic>;
        controller.add(Relay.fromJson(data));
      } catch (e) {
        print('[WS] relays parse error: $e');
      }
    }.toJS;

    socket.onclose = (web.CloseEvent e) {
      print('[WS] relays closed: code=${e.code} reason=${e.reason}');
      controller.close();
    }.toJS;

    socket.onerror = (web.Event e) {
      print('[WS] relays error: ${e.type}');
      controller.close();
    }.toJS;

    return controller.stream;
  }

  // ── Relay Rules ───────────────────────────────────────────────────────────

  static Future<List<RelayRule>> getRelayRules() async {
    final j = await _c.get('api/relay-rules') as List<dynamic>;
    return j.map((e) => RelayRule.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<RelayRule> addRelayRule(RelayRule rule) async {
    final j = await _c.post('api/relay-rules', rule.toJson());
    return RelayRule.fromJson(j as Map<String, dynamic>);
  }

  static Future<RelayRule> updateRelayRule(RelayRule rule) async {
    final j = await _c.put('api/relay-rules/${rule.id}', rule.toJson());
    return RelayRule.fromJson(j as Map<String, dynamic>);
  }

  static Future<void> deleteRelayRule(int ruleId) async {
    await _c.delete('api/relay-rules/$ruleId');
  }

  // ── Relay Events ──────────────────────────────────────────────────────────

  static Future<List<RelayEvent>> getAllRelayEvents({
    List<int>? relayIds,
    DateTime? startTime,
    DateTime? endTime,
  }) async {
    final params = <String>[];
    if (relayIds != null && relayIds.isNotEmpty) params.add('relayIds=${relayIds.join(',')}');
    if (startTime != null) params.add('startTime=${Uri.encodeQueryComponent(startTime.toIso8601String())}');
    if (endTime != null)   params.add('endTime=${Uri.encodeQueryComponent(endTime.toIso8601String())}');
    final query = params.isNotEmpty ? '?${params.join('&')}' : '';
    final j = await _c.get('api/relay-events$query') as List<dynamic>;
    return j.map((e) => RelayEvent.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<void> clearAllEvents([List<int>? relayIds]) async {
    final query = relayIds != null ? '?relayIds=${relayIds.join(',')}' : '';
    await _c.delete('api/relay-events$query');
  }

  // ── Settings ──────────────────────────────────────────────────────────────

  static Future<Settings> getSettings() async {
    final j = await _c.get('api/settings');
    return Settings.fromJson(j as Map<String, dynamic>);
  }

  static Future<void> setGeneralSettings({
    required String name,
    required String description,
    required String location,
    required String maintainerContactInfo,
  }) async {
    await _c.put('api/settings/general', {
      'name': name,
      'description': description,
      'location': location,
      'maintainerContactInfo': maintainerContactInfo,
    });
  }

  static Future<void> setSmtpSettings(Map<String, dynamic> settings) async {
    await _c.put('api/settings/smtp', settings);
  }

  static Future<Map<String, dynamic>> testSmtpConnection(Map<String, dynamic> params) async {
    final j = await _c.post('api/settings/test-smtp', params);
    return j as Map<String, dynamic>;
  }

  static Future<bool> setIoxNetSettings({required bool ioxNetEnabled}) async {
    await _c.put('api/settings/general', {'ioxNetEnabled': ioxNetEnabled});
    return true;
  }

  // ── Device ────────────────────────────────────────────────────────────────

  static Future<int?> getUptimeSeconds() async {
    try {
      final j = await _c.get('api/device/uptime');
      return j as int?;
    } catch (_) { return null; }
  }

  static Future<ProductInfo> getProductInfo() async {
    final j = await _c.get('api/device/product-info');
    return ProductInfo.fromJson(j as Map<String, dynamic>);
  }

  static Future<bool> rebootDevice() async {
    final j = await _c.post('api/device/reboot');
    return (j as Map<String, dynamic>?)?['success'] == true;
  }

  static Future<void> factoryReset() async {
    await _c.post('api/device/reset');
  }

  // ── IOX Net ───────────────────────────────────────────────────────────────

  static Future<IoxNetStatus> getIoxNetStatus() async {
    final j = await _c.get('api/iox-net/status');
    return IoxNetStatus.fromJson(j as Map<String, dynamic>);
  }

  // ── Port Forwarding ───────────────────────────────────────────────────────

  static Future<List<PortForward>> getPortForwards() async {
    final j = await _c.get('api/port-forwarding') as List<dynamic>;
    return j.map((e) => PortForward.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<PortForward> createPortForward(PortForward pf) async {
    final j = await _c.post('api/port-forwarding', pf.toJson());
    return PortForward.fromJson(j as Map<String, dynamic>);
  }

  static Future<PortForward> updatePortForward(PortForward pf) async {
    final j = await _c.put('api/port-forwarding/${pf.id}', pf.toJson());
    return PortForward.fromJson(j as Map<String, dynamic>);
  }

  static Future<void> deletePortForward(int id) async {
    await _c.delete('api/port-forwarding/$id');
  }

  static Future<PortForward> togglePortForward(int id, bool enabled) async {
    final j = await _c.patch('api/port-forwarding/$id/toggle', {'enabled': enabled});
    return PortForward.fromJson(j as Map<String, dynamic>);
  }

  // ── Ping Watch ────────────────────────────────────────────────────────────

  static Future<List<PingMessage>> getRecentPingMessages([int limit = 50]) async {
    final j = await _c.get('api/ping-watch/recent?limit=$limit') as List<dynamic>;
    return j.map((e) => PingMessage.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Stream<PingMessage> watchPingMessages() {
    final socket = _c.ws('ws/ping-watch');
    final controller = StreamController<PingMessage>.broadcast();
    socket.onmessage = (web.MessageEvent event) {
      try {
        controller.add(PingMessage.fromJson(
            jsonDecode(event.data.toString()) as Map<String, dynamic>));
      } catch (_) {}
    }.toJS;
    socket.onclose = (web.CloseEvent _) { controller.close(); }.toJS;
    socket.onerror = (web.Event _) { controller.close(); }.toJS;
    return controller.stream;
  }

  // ── Device Metric (Voltage WebSocket) ────────────────────────────────────

  static Stream<double> watchVoltage() {
    final socket = _c.ws('ws/device-metric');
    final controller = StreamController<double>.broadcast();
    socket.onmessage = (web.MessageEvent event) {
      try {
        final v = double.tryParse(event.data.toString());
        if (v != null) controller.add(v);
      } catch (_) {}
    }.toJS;
    socket.onclose = (web.CloseEvent _) { controller.close(); }.toJS;
    socket.onerror = (web.Event _) { controller.close(); }.toJS;
    return controller.stream;
  }

  // ── Voltage History ───────────────────────────────────────────────────────

  static Future<List<VoltageReading>> getVoltageReadings() async {
    final j = await _c.get('api/voltage-history') as List<dynamic>;
    return j.map((e) => VoltageReading.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<String> exportVoltageReadingsCsv() async {
    final j = await _c.get('api/voltage-history/csv');
    return j.toString();
  }

  // ── Time ──────────────────────────────────────────────────────────────────

  static Future<TimeInfo> getTime() async {
    final j = await _c.get('api/time');
    return TimeInfo.fromJson(j as Map<String, dynamic>);
  }

  static Future<void> setTimezone(String tz) async {
    await _c.put('api/time/timezone', {'timezone': tz});
  }

  static Future<void> setTimeClock(DateTime dt) async {
    await _c.put('api/time/clock', {'dateTime': dt.toIso8601String()});
  }
}
