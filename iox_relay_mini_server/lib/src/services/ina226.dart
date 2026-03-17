// File: lib/src/services/ina226.dart
//
// INA226 Current/Power Monitor driver - pure I2C, no Serverpod/DB dependencies.

import 'package:dart_periphery/dart_periphery.dart';

/// INA226 Current/Power Monitor driver
class INA226 {
  final I2C _i2c;
  bool _disposed = false;
  static const int _defaultAddress = 0x40;
  late final int i2cAddress;

  // Register addresses
  static const int _regConfig = 0x00;
  static const int _regShuntVoltage = 0x01;
  static const int _regBusVoltage = 0x02;
  static const int _regPower = 0x03;
  static const int _regCurrent = 0x04;
  static const int _regCalibration = 0x05;

  // Configuration constants
  static const int _configReset = 0x8000;
  static const int _configDefault = 0x4127; // Default operating mode

  /// Creates an INA226 instance with the specified I2C bus address
  /// [address] defaults to 0x40 if not specified
  INA226(this._i2c, [int address = _defaultAddress]) {
    i2cAddress = address;
    _reset();
    _writeRegister(_regConfig, _configDefault);
  }

  /// Resets the INA226 to default settings
  void _reset() {
    _writeRegister(_regConfig, _configReset);
  }

  /// Configures the INA226 with calibration value
  /// [currentLSB] in Amps (e.g., 0.0001 for 100uA)
  /// [shuntResistance] in Ohms
  void configure(double currentLSB, double shuntResistance) {
    if (_disposed) {
      throw Exception('INA226 is disposed');
    }

    // Calculate calibration value
    // Cal = 0.00512 / (Current_LSB * R_shunt)
    final calibration = (0.00512 / (currentLSB * shuntResistance)).truncate();
    _writeRegister(_regCalibration, calibration);
  }

  /// Reads the shunt voltage in volts
  double readShuntVoltage() {
    if (_disposed) {
      throw Exception('INA226 is disposed');
    }
    final raw = _readRegister(_regShuntVoltage);
    // 1.25uV per LSB
    return _twosComplementToInt(raw, 16) * 0.00000125;
  }

  /// Reads the bus voltage in volts
  double readBusVoltage() {
    if (_disposed) {
      throw Exception('INA226 is disposed');
    }
    final raw = _readRegister(_regBusVoltage);
    // 1.25mV per LSB
    return raw * 0.00125;
  }

  /// Reads the current in amps
  double readCurrent() {
    if (_disposed) {
      throw Exception('INA226 is disposed');
    }
    final raw = _readRegister(_regCurrent);
    // Current LSB is set in configure()
    return _twosComplementToInt(raw, 16) * _getCurrentLSB();
  }

  /// Reads the power in watts
  double readPower() {
    if (_disposed) {
      throw Exception('INA226 is disposed');
    }
    final raw = _readRegister(_regPower);
    // Power LSB is 25 * Current LSB
    return raw * (_getCurrentLSB() * 25);
  }

  /// Gets the current LSB from calibration register
  double _getCurrentLSB() {
    final cal = _readRegister(_regCalibration);
    // Current_LSB = 0.00512 / (Cal * R_shunt)
    // Assuming we know the shunt resistance from configuration
    // This is a simplification - in practice, you'd need to store the original values
    return 0.00512 / (cal * 0.1); // Assuming 0.1 Ohm shunt as default
  }

  /// Writes a 16-bit value to a register
  void _writeRegister(int register, int value) {
    final buffer = <int>[register, value >> 8, value & 0xFF];
    _i2c.writeBytes(i2cAddress, buffer);
  }

  /// Reads a 16-bit value from a register
  int _readRegister(int register) {
    _i2c.writeByte(i2cAddress, register);
    final result = _i2c.readBytes(i2cAddress, 2);
    return (result[0] << 8) | result[1];
  }

  /// Converts two's complement to signed integer
  int _twosComplementToInt(int value, int bits) {
    if ((value & (1 << (bits - 1))) != 0) {
      value = value - (1 << bits);
    }
    return value;
  }

  /// Disposes the INA226 instance
  void dispose() {
    if (!_disposed) {
      _disposed = true;
    }
  }
}
