import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SessionVault {
  Future<String?> read();
  Future<void> save(String refreshToken);
  Future<void> clear();
  Future<void> clearIf(String refreshToken);
  Future<List<String>> pending();
  Future<void> savePending(List<String> tokens);
}

class SecureSessionVault implements SessionVault {
  final FlutterSecureStorage storage;
  final String _key;
  Future<void> _tail = Future.value();
  SecureSessionVault(Uri server, {this.storage = const FlutterSecureStorage()})
    : _key =
          'nexorder_session_v1_${base64Url.encode(utf8.encode(server.origin))}';

  Future<T> _serial<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  @override
  Future<String?> read() => _serial(() => storage.read(key: _key));
  @override
  Future<void> save(String refreshToken) =>
      _serial(() => storage.write(key: _key, value: refreshToken));
  @override
  Future<void> clear() => _serial(() => storage.delete(key: _key));
  @override
  Future<void> clearIf(String refreshToken) => _serial(() async {
    if (await storage.read(key: _key) == refreshToken) {
      await storage.delete(key: _key);
    }
  });
  @override
  Future<List<String>> pending() => _serial(() async {
    final value = await storage.read(key: '${_key}_logout');
    return value == null ? [] : (jsonDecode(value) as List).cast<String>();
  });
  @override
  Future<void> savePending(List<String> tokens) => _serial(
    () => tokens.isEmpty
        ? storage.delete(key: '${_key}_logout')
        : storage.write(key: '${_key}_logout', value: jsonEncode(tokens)),
  );
}
