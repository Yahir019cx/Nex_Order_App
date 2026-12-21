import 'dart:async';
import 'package:flutter/foundation.dart';
import 'auth_api.dart';
import 'session_vault.dart';

class AuthController extends ChangeNotifier {
  final AuthApi api;
  final SessionVault vault;
  final DateTime Function() _now;
  AuthTokens? _tokens;
  AuthUser? get user => _tokens?.user;
  bool get authenticated => _tokens != null;
  bool restoring = true;
  bool busy = false;
  bool disconnected = false;
  String? error;
  int _generation = 0;
  Future<void>? _refreshing;
  bool _checking = false;
  bool _activityInFlight = false;
  bool _disposed = false;
  DateTime? _lastInput;
  DateTime? _lastActivitySent;
  Timer? _monitor;

  AuthController({
    required this.api,
    required this.vault,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  Future<void> initialize() async {
    try {
      await _flushLogouts();
      final refresh = await vault.read();
      if (refresh != null) {
        final generation = _generation;
        try {
          await _adopt(await api.refresh(refresh), generation);
        } catch (_) {
          await _revokeOrQueue(refresh);
          await vault.clear();
          error =
              'Inicia sesión para continuar; no se pudo restaurar la sesión.';
        }
      }
    } catch (_) {
      error = 'No se pudo acceder al almacenamiento protegido de la sesión.';
    } finally {
      restoring = false;
      _notify();
    }
  }

  Future<bool> signIn(String username, String password) async {
    if (busy) return false;
    busy = true;
    error = null;
    _notify();
    final generation = ++_generation;
    try {
      await _adopt(await api.login(username, password), generation);
      return authenticated;
    } on AuthFailure catch (failure) {
      error = failure.message;
      return false;
    } catch (_) {
      error = 'No fue posible guardar la sesión de forma segura.';
      return false;
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> _adopt(
    AuthTokens tokens,
    int generation, {
    bool renewal = false,
  }) async {
    try {
      if (generation != _generation || _disposed) {
        await _revokeOrQueue(tokens.refreshToken);
        return;
      }
      if (tokens.user.role != 'Admin') {
        throw const AuthFailure(
          403,
          'Esta cuenta no tiene acceso de administrador.',
        );
      }
      await api.adminAccess(
        tokens.accessToken,
      ); // Server policy, not only a role in Flutter.
      await vault.save(tokens.refreshToken);
      if (generation != _generation || _disposed) {
        await _revokeOrQueue(tokens.refreshToken);
        await vault.clearIf(tokens.refreshToken);
        return;
      }
      _tokens = tokens;
      disconnected = false;
      if (!renewal) _lastInput = _now();
      _monitor ??= Timer.periodic(
        const Duration(minutes: 1),
        (_) => unawaited(checkSession()),
      );
      _notify();
    } catch (_) {
      await _revokeOrQueue(tokens.refreshToken);
      rethrow;
    }
  }

  Future<void> _renew() {
    if (_refreshing != null) return _refreshing!;
    final old = _tokens;
    if (old == null) return Future.value();
    final generation = _generation;
    final work = () async {
      try {
        final replacement = await api.refresh(old.refreshToken);
        // Refresh does not count as human activity; keep the idle deadline.
        await _adopt(replacement, generation, renewal: true);
      } catch (_) {
        // An ambiguous refresh response is never retried with the old token.
        if (generation == _generation) {
          await logout(
            message: 'No se confirmó la renovación. Inicia sesión nuevamente.',
          );
        }
        rethrow;
      }
    }();
    _refreshing = work;
    return work.whenComplete(() {
      if (identical(_refreshing, work)) _refreshing = null;
    });
  }

  Future<void> checkSession() async {
    if (_checking || !authenticated || busy) return;
    _checking = true;
    final generation = _generation;
    try {
      if (!_tokens!.sessionExpiresAt.isAfter(_now()) ||
          _lastInput != null &&
              _now().difference(_lastInput!) >= const Duration(minutes: 10)) {
        await logout(message: 'La sesión terminó por tiempo o inactividad.');
        return;
      }
      if (_tokens!.accessExpiresAt.difference(_now()) <=
          const Duration(seconds: 45)) {
        await _renew();
      }
      if (!authenticated || generation != _generation) return;
      await api.adminAccess(_tokens!.accessToken);
      disconnected = false;
    } on AuthFailure catch (failure) {
      if (generation != _generation) return;
      if (failure.status == 401 || failure.status == 403) {
        await logout(
          message: 'Tu sesión ya no está autorizada. Inicia sesión nuevamente.',
        );
      } else {
        disconnected = authenticated;
      }
    } catch (_) {
      if (generation == _generation) disconnected = authenticated;
    } finally {
      _checking = false;
      _notify();
    }
  }

  void activity() {
    if (!authenticated || busy || disconnected) return;
    _lastInput = _now();
    if (_activityInFlight ||
        _lastActivitySent != null &&
            _now().difference(_lastActivitySent!) <
                const Duration(minutes: 1)) {
      return;
    }
    _activityInFlight = true;
    unawaited(() async {
      final generation = _generation;
      try {
        if (_tokens!.accessExpiresAt.difference(_now()) <=
            const Duration(seconds: 45)) {
          await _renew();
        }
        if (!authenticated || generation != _generation) return;
        await api.activity(_tokens!.accessToken);
        _lastActivitySent = _now();
      } catch (_) {
        /* checkSession owns user-visible connectivity/auth handling. */
      } finally {
        _activityInFlight = false;
      }
    }());
  }

  Future<void> logout({String? message}) async {
    final refresh = _tokens?.refreshToken;
    ++_generation;
    _tokens = null;
    disconnected = false;
    _monitor?.cancel();
    _monitor = null;
    error = message;
    busy = true;
    _notify();
    try {
      try {
        await vault.clear();
      } catch (_) {
        error = 'No se confirmó el borrado de la sesión protegida.';
      }
      // A storage failure must not prevent server-side revocation.
      if (refresh != null) await _revokeOrQueue(refresh);
    } catch (_) {
      error =
          'No se confirmó el cierre seguro. Revisa el almacenamiento del equipo.';
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> _revokeOrQueue(String refresh) async {
    try {
      await api.logout(refresh);
    } catch (_) {
      final pending = await vault.pending();
      if (!pending.contains(refresh)) pending.add(refresh);
      await vault.savePending(pending.take(16).toList());
    }
  }

  Future<void> _flushLogouts() async {
    final remaining = <String>[];
    for (final refresh in await vault.pending()) {
      try {
        await api.logout(refresh);
      } catch (_) {
        remaining.add(refresh);
      }
    }
    await vault.savePending(remaining);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    ++_generation;
    _monitor?.cancel();
    api.close();
    super.dispose();
  }
}
