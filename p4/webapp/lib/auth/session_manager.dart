import 'package:iox_relay_p4_webapp/api/api_service.dart';
import 'package:iox_relay_p4_webapp/auth/jaspr_auth_key_provider.dart';
import 'package:jaspr/jaspr.dart';

const _prefsKey = 'iox_relay_mini_session';

class SessionManager with ChangeNotifier {
  static SessionManager? _instance;

  late JasprAuthKeyProvider keyProvider;
  final Storage _storage;

  String? _username;
  String? _token;

  SessionManager({
    Storage? storage,
  }) : _storage = storage ?? SharedPreferenceStorage() {
    _instance = this;
    keyProvider = JasprAuthKeyProvider(storage: _storage);
  }

  static SessionManager? get instance => _instance;

  String? get username => _username;
  bool get isSignedIn => _token != null && _token!.isNotEmpty;

  Future<void> registerSignedInUser(String token, String username) async {
    _token = token;
    _username = username;
    await keyProvider.put(token);
    await _storeSession();
    notifyListeners();
  }

  Future<bool> initialize() async {
    print('[SessionManager] initialize() starting');
    await _loadSession();
    print('[SessionManager] _loadSession() done, token: ${_token != null ? "present" : "null"}');
    if (_token != null && _token!.isNotEmpty) {
      print('[SessionManager] token found, refreshing session...');
      return await refreshSession();
    }
    print('[SessionManager] no token, returning false');
    return false;
  }

  Future<bool> refreshSession() async {
    try {
      final valid = await ApiService.validateSession();
      if (!valid) {
        await signOut();
        return false;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> signOut() async {
    try {
      await ApiService.logout();
    } catch (_) {}
    _token = null;
    _username = null;
    await keyProvider.remove();
    await _clearSession();
    notifyListeners();
    return true;
  }

  // Alias for compatibility
  Future<bool> signOutDevice() => signOut();

  Future<void> _loadSession() async {
    print('[SessionManager] _loadSession() starting');
    _token = await _storage.getString('${_prefsKey}_token');
    print('[SessionManager] token read: ${_token != null ? "present" : "null"}');
    _username = await _storage.getString('${_prefsKey}_username');
    print('[SessionManager] username read: ${_username ?? "null"}');
    if (_token != null && _token!.isNotEmpty) {
      await keyProvider.put(_token!);
    }
    print('[SessionManager] _loadSession() done');
  }

  Future<void> _storeSession() async {
    if (_token != null) {
      await _storage.setString('${_prefsKey}_token', _token!);
    }
    if (_username != null) {
      await _storage.setString('${_prefsKey}_username', _username!);
    }
  }

  Future<void> _clearSession() async {
    await _storage.remove('${_prefsKey}_token');
    await _storage.remove('${_prefsKey}_username');
  }
}
