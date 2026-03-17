import 'dart:async';

import 'package:dart_periphery/dart_periphery.dart';
import 'package:iox_relay_mini_server/src/database/database.dart';
import 'package:iox_relay_mini_server/src/generated/protocol.dart';
import 'package:iox_relay_mini_server/src/services/ina226.dart';
import 'package:iox_relay_mini_server/src/services/voltage_monitoring_service.dart';
import 'package:serverpod/serverpod.dart';

/// Reads bus voltage from the INA226 I2C power monitor and publishes it
/// via WebSocket. Also feeds VoltageMonitoringService for threshold alerts.
/// Records voltage to SQLite every 15 minutes for trend history.
class PowerMonitorService {
  static final PowerMonitorService instance = PowerMonitorService._();

  PowerMonitorService._();

  INA226? _ina226;
  // ignore: unused_field
  Timer? _timer;
  // ignore: unused_field
  Timer? _recordTimer;
  double? _lastBusVoltage;

  void init() {
    try {
      _ina226 = INA226(I2C(2));
      _timer =
          Timer.periodic(Duration(seconds: 1), (_) => _sendPowerReading());

      // Record voltage to SQLite every 15 minutes
      _recordTimer = Timer.periodic(
          Duration(minutes: 15), (_) => _recordVoltageReading());
    } catch (e) {
      print('Error initializing INA226: $e');
    }
  }

  Future<void> _sendPowerReading() async {
    if (_ina226 == null) return;

    try {
      var busVoltage = _ina226!.readBusVoltage();
      _lastBusVoltage = busVoltage;

      // Publish via WebSocket
      final session = await Serverpod.instance.createSession();
      session.messages
          .postMessage('voltage', ValueHolder(value: busVoltage));
      await session.close();

      // Monitor voltage thresholds for email alerts
      VoltageMonitoringService.instance.monitorVoltage(busVoltage);
    } catch (e) {
      print('Error reading power: $e');
    }
  }

  Future<void> _recordVoltageReading() async {
    final voltage = _lastBusVoltage;
    if (voltage == null) return;

    try {
      final db = DatabaseProvider.instance;
      await db.into(db.voltageReadings).insert(
            VoltageReadingsCompanion.insert(
              timestamp: DateTime.now(),
              voltage: voltage,
            ),
          );
    } catch (e) {
      print('Error recording voltage reading: $e');
    }
  }
}
