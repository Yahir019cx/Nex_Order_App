import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nex_order_app/core/auth/auth_api.dart';
import 'package:nex_order_app/core/auth/auth_controller.dart';
import 'package:nex_order_app/core/auth/session_vault.dart';

class MemoryVault implements SessionVault {
  String? token;
  List<String> queued = [];
  bool failSave = false;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> save(String refreshToken) async {
    if (failSave) throw StateError('storage unavailable');
    token = refreshToken;
  }

  @override
  Future<void> clear() async {
    token = null;
  }

  @override
  Future<void> clearIf(String refreshToken) async {
    if (token == refreshToken) token = null;
  }

  @override
  Future<List<String>> pending() async => List.of(queued);
  @override
  Future<void> savePending(List<String> tokens) async {
    queued = List.of(tokens);
  }
}

void main() {
  late DateTime now;
  late MemoryVault vault;
  late AuthController controller;
  late Future<http.Response> Function(http.Request) handler;
  late List<http.Request> requests;
  String role = 'Admin';

  Map<String, dynamic> user() => {
    'id': 'test-id',
    'username': 'test.admin',
    'name': 'Administrador de prueba',
    'role': role,
  };
  http.Response tokens(String suffix) => http.Response(
    jsonEncode({
      'accessToken': 'test-access-$suffix',
      'refreshToken': 'test-refresh-$suffix',
      'accessExpiresAt': now.add(const Duration(minutes: 10)).toIso8601String(),
      'sessionExpiresAt': now.add(const Duration(hours: 16)).toIso8601String(),
      'user': user(),
    }),
    200,
  );

  setUp(() {
    now = DateTime.utc(2026, 12, 9, 12);
    role = 'Admin';
    vault = MemoryVault();
    requests = [];
    handler = (request) async => switch (request.url.path) {
      '/api/auth/login' => tokens('login'),
      '/api/auth/refresh' => tokens('renewed'),
      '/api/admin/access' => http.Response(jsonEncode(user()), 200),
      '/api/auth/logout' || '/api/auth/activity' => http.Response('', 204),
      _ => http.Response('', 404),
    };
    controller = AuthController(
      api: AuthApi(
        client: MockClient((request) async {
          requests.add(request);
          return handler(request);
        }),
      ),
      vault: vault,
      now: () => now,
    );
  });
  tearDown(() => controller.dispose());

  test('no saved session cannot authorize a dashboard', () async {
    await controller.initialize();
    expect(controller.authenticated, isFalse);
    expect(controller.restoring, isFalse);
    expect(requests, isEmpty);
  });

  test('invalid credentials never persist tokens or authorize', () async {
    handler = (_) async => http.Response('{}', 401);
    await controller.initialize();
    expect(
      await controller.signIn('test.admin', 'only a test password'),
      isFalse,
    );
    expect(controller.authenticated, isFalse);
    expect(vault.token, isNull);
    expect(controller.error, contains('credenciales'));
  });

  test(
    'server admin check precedes admission and logout clears saved refresh',
    () async {
      await controller.initialize();
      expect(
        await controller.signIn('test.admin', 'only a test password'),
        isTrue,
      );
      expect(vault.token, 'test-refresh-login');
      expect(controller.user?.name, 'Administrador de prueba');
      expect(
        requests.any(
          (r) =>
              r.url.path == '/api/admin/access' &&
              r.headers['Authorization'] == 'Bearer test-access-login',
        ),
        isTrue,
      );
      await controller.logout();
      expect(vault.token, isNull);
      expect(controller.authenticated, isFalse);
      expect(requests.last.url.path, '/api/auth/logout');
    },
  );

  test(
    'cashier cannot enter the admin application and issued session is revoked',
    () async {
      role = 'Cajero';
      await controller.initialize();
      expect(
        await controller.signIn('test.cashier', 'only a test password'),
        isFalse,
      );
      expect(controller.authenticated, isFalse);
      expect(vault.token, isNull);
      expect(requests.last.url.path, '/api/auth/logout');
    },
  );

  test(
    'failed protected storage revokes new session instead of admitting it',
    () async {
      vault.failSave = true;
      await controller.initialize();
      expect(
        await controller.signIn('test.admin', 'only a test password'),
        isFalse,
      );
      expect(controller.authenticated, isFalse);
      expect(requests.last.url.path, '/api/auth/logout');
    },
  );

  test(
    'restoration rotates saved refresh without storing or resending a password',
    () async {
      vault.token = 'previous-refresh';
      await controller.initialize();
      expect(controller.authenticated, isTrue);
      expect(vault.token, 'test-refresh-renewed');
      expect(requests.any((r) => r.url.path == '/api/auth/login'), isFalse);
      expect(requests.first.body, isNot(contains('password')));
    },
  );

  test('concurrent activity and validation share one refresh', () async {
    await controller.initialize();
    await controller.signIn('test.admin', 'only a test password');
    now = now.add(const Duration(minutes: 9, seconds: 40));
    final gate = Completer<http.Response>();
    final original = handler;
    handler = (r) =>
        r.url.path == '/api/auth/refresh' ? gate.future : original(r);
    controller.activity();
    final checking = controller.checkSession();
    await Future<void>.delayed(Duration.zero);
    expect(requests.where((r) => r.url.path == '/api/auth/refresh').length, 1);
    gate.complete(tokens('rotated'));
    await checking;
    await Future<void>.delayed(Duration.zero);
    expect(controller.authenticated, isTrue);
    expect(vault.token, 'test-refresh-rotated');
  });

  test('logout during refresh cannot resurrect the session', () async {
    await controller.initialize();
    await controller.signIn('test.admin', 'only a test password');
    now = now.add(const Duration(minutes: 9, seconds: 40));
    final gate = Completer<http.Response>();
    final original = handler;
    handler = (r) =>
        r.url.path == '/api/auth/refresh' ? gate.future : original(r);
    final checking = controller.checkSession();
    await Future<void>.delayed(Duration.zero);
    await controller.logout();
    gate.complete(tokens('late'));
    await checking;
    expect(controller.authenticated, isFalse);
    expect(vault.token, isNull);
  });

  test(
    'revoked server session immediately removes local admission on validation',
    () async {
      await controller.initialize();
      await controller.signIn('test.admin', 'only a test password');
      final original = handler;
      handler = (r) => r.url.path == '/api/admin/access'
          ? Future.value(http.Response('{}', 401))
          : original(r);
      await controller.checkSession();
      expect(controller.authenticated, isFalse);
      expect(vault.token, isNull);
    },
  );

  test(
    'offline logout clears admission and queues revocation in protected storage',
    () async {
      await controller.initialize();
      await controller.signIn('test.admin', 'only a test password');
      final original = handler;
      handler = (r) => r.url.path == '/api/auth/logout'
          ? Future.error(StateError('offline'))
          : original(r);
      await controller.logout();
      expect(controller.authenticated, isFalse);
      expect(vault.token, isNull);
      expect(vault.queued, ['test-refresh-login']);
    },
  );
}
