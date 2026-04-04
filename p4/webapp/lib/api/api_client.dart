import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:web/web.dart' as web;

/// Low-level HTTP + WebSocket client for the IOX Relay P4 REST API.
///
/// Base URL is derived from window.location so the webapp always talks to
/// the device that served it, on the same host and port (port 80).
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  String? _token;

  void setToken(String? token) => _token = token;
  String? get token => _token;

  String get baseUrl {
    final host = web.window.location.host;       // "192.168.1.50" or "192.168.1.50:80"
    final protocol = web.window.location.protocol; // "http:" or "https:"
    if (host.contains('localhost') || host.contains('127.0.0.1')) {
      // During development, target the device directly
      return 'http://192.168.68.77/';
    }
    return '$protocol//$host/';
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<dynamic> get(String path) => _request('GET', path, null);
  Future<dynamic> post(String path, [Object? body]) => _request('POST', path, body);
  Future<dynamic> put(String path, [Object? body]) => _request('PUT', path, body);
  Future<dynamic> delete(String path) => _request('DELETE', path, null);
  Future<dynamic> patch(String path, [Object? body]) => _request('PATCH', path, body);

  Future<dynamic> _request(String method, String path, Object? body) async {
    final url = '${baseUrl}$path'.replaceAll('//', '/').replaceAll(':/', '://');
    final init = web.RequestInit(
      method: method,
      headers: _headersToJSObject(),
    );
    if (body != null) {
      init.body = jsonEncode(body).toJS;
    }

    final response = await web.window.fetch(url.toJS, init).toDart;
    final text = await response.text().toDart;
    final bodyText = text.toDart;

    if (response.status == 401) throw ApiException(401, 'Unauthorized');
    if (response.status >= 400) {
      String msg = 'HTTP ${response.status}';
      try {
        final err = jsonDecode(bodyText);
        if (err is Map && err['error'] != null) msg = err['error'].toString();
      } catch (_) {}
      throw ApiException(response.status, msg);
    }

    if (bodyText.isEmpty) return null;
    return jsonDecode(bodyText);
  }

  JSObject _headersToJSObject() {
    final obj = JSObject();
    _headers.forEach((k, v) {
      obj.setProperty(k.toJS, v.toJS);
    });
    return obj;
  }

  /// Create a WebSocket connection to the given path.
  /// The auth token is passed as a query parameter because browsers
  /// cannot set custom headers during WebSocket upgrade.
  web.WebSocket ws(String path) {
    var host = web.window.location.host;
    var isHttps = web.window.location.protocol == 'https:';
    if (host.contains('localhost') || host.contains('127.0.0.1')) {
      host = '192.168.68.77';
      isHttps = false;
    }
    final wsScheme = isHttps ? 'wss' : 'ws';
    final tokenParam = _token != null ? '?token=${Uri.encodeQueryComponent(_token!)}' : '';
    final url = '$wsScheme://$host/$path$tokenParam';
    print('[WS] Connecting to: $url');
    final socket = web.WebSocket(url);
    socket.onopen = (web.Event _) {
      print('[WS] Connected to $path');
    }.toJS;
    return socket;
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);
  @override
  String toString() => 'ApiException($statusCode): $message';
}
