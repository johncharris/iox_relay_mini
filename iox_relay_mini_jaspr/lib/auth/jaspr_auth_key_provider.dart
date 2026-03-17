import 'package:serverpod_client/serverpod_client.dart';
import 'package:web/web.dart' as html;

const _prefsKey = 'serverpod_authentication_key';

class JasprAuthKeyProvider implements ClientAuthKeyProvider {
  bool _initialized = false;
  String? _authenticationKey;

  final String runMode;
  final Storage _storage;

  JasprAuthKeyProvider({
    this.runMode = 'production',
    Storage? storage,
  }) : _storage = storage ?? SharedPreferenceStorage();

  @override
  Future<String?> get authHeaderValue async {
    if (!_initialized) {
      _authenticationKey = await _storage.getString('${_prefsKey}_$runMode');
      _initialized = true;
    }
    if (_authenticationKey != null) {
      return 'Bearer $_authenticationKey';
    }
    return null;
  }

  Future<void> put(String key) async {
    _authenticationKey = key;
    await _storage.setString('${_prefsKey}_$runMode', key);
  }

  Future<void> remove() async {
    _authenticationKey = null;
    await _storage.remove('${_prefsKey}_$runMode');
  }
}

abstract class Storage {
  Future<void> setString(String key, String value);
  Future<String?> getString(String key);
  Future<void> remove(String key);
  Future<void> setInt(String key, int value);
  Future<int?> getInt(String key);
}

class SharedPreferenceStorage implements Storage {
  @override
  Future<String?> getString(String key) async {
    final value = html.window.localStorage.getItem(key);
    return value;
  }

  @override
  Future<void> setString(String key, String value) async {
    html.window.localStorage.setItem(key, value);
  }

  @override
  Future<void> remove(String key) async {
    html.window.localStorage.removeItem(key);
  }

  @override
  Future<int?> getInt(String key) async {
    final value = html.window.localStorage.getItem(key);
    return value != null ? int.tryParse(value) : null;
  }

  @override
  Future<void> setInt(String key, int value) async {
    html.window.localStorage.setItem(key, value.toString());
  }
}
