import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'platform_client.dart';

class AuthFailure implements Exception {
  final int status;
  final String message;
  const AuthFailure(this.status, this.message);
}

class AuthUser {
  final String id;
  final String username;
  final String name;
  final String role;
  const AuthUser({
    required this.id,
    required this.username,
    required this.name,
    required this.role,
  });
  factory AuthUser.fromJson(Map<String, dynamic> value) => AuthUser(
    id: value['id'] as String,
    username: value['username'] as String,
    name: value['name'] as String,
    role: value['role'] as String,
  );
}

class AuthTokens {
  final String accessToken;
  final String refreshToken;
  final DateTime accessExpiresAt;
  final DateTime sessionExpiresAt;
  final AuthUser user;
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.accessExpiresAt,
    required this.sessionExpiresAt,
    required this.user,
  });
  factory AuthTokens.fromJson(Map<String, dynamic> value) => AuthTokens(
    accessToken: value['accessToken'] as String,
    refreshToken: value['refreshToken'] as String,
    accessExpiresAt: DateTime.parse(value['accessExpiresAt'] as String),
    sessionExpiresAt: DateTime.parse(value['sessionExpiresAt'] as String),
    user: AuthUser.fromJson(value['user'] as Map<String, dynamic>),
  );
}

class AuthApi {
  static final defaultBaseUrl = Uri.parse(
    const String.fromEnvironment(
      'NEXORDER_API_URL',
      defaultValue: 'https://localhost:7243',
    ),
  );
  final Uri baseUrl;
  final http.Client _client;

  AuthApi({Uri? baseUrl, http.Client? client})
    : baseUrl = baseUrl ?? defaultBaseUrl,
      _client = client ?? createAuthHttpClient(baseUrl ?? defaultBaseUrl) {
    if (this.baseUrl.scheme != 'https' ||
        this.baseUrl.userInfo.isNotEmpty ||
        this.baseUrl.hasQuery ||
        this.baseUrl.hasFragment) {
      throw ArgumentError('Configura una URL HTTPS válida para NexOrder.');
    }
  }

  Future<AuthTokens> login(String username, String password) async =>
      AuthTokens.fromJson(
        await _request(
          'POST',
          '/api/auth/login',
          body: {'username': username, 'password': password},
        ),
      );
  Future<AuthTokens> refresh(String token) async => AuthTokens.fromJson(
    await _request('POST', '/api/auth/refresh', body: {'refreshToken': token}),
  );
  Future<void> logout(String token) async =>
      _request('POST', '/api/auth/logout', body: {'refreshToken': token});
  Future<AuthUser> adminAccess(String token) async => AuthUser.fromJson(
    await _request('GET', '/api/admin/access', token: token),
  );
  Future<void> activity(String token) async =>
      _request('POST', '/api/auth/activity', token: token);

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) async {
    try {
      final request = http.Request(method, baseUrl.resolve(path));
      request.followRedirects =
          false; // Credentials never follow an unexpected redirect.
      request.headers['Accept'] = 'application/json';
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      final response = await http.Response.fromStream(
        await _client.send(request).timeout(const Duration(seconds: 8)),
      ).timeout(const Duration(seconds: 8));
      if (response.statusCode == 401) {
        throw const AuthFailure(
          401,
          'No fue posible iniciar sesión. Revisa tus credenciales o espera unos minutos.',
        );
      }
      if (response.statusCode == 403) {
        throw const AuthFailure(
          403,
          'Esta cuenta no tiene acceso de administrador.',
        );
      }
      if (response.statusCode == 429) {
        throw const AuthFailure(429, 'Demasiados intentos. Espera un minuto.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AuthFailure(
          response.statusCode,
          'El servidor no está disponible. Intenta de nuevo.',
        );
      }
      if (response.body.isEmpty) return {};
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on AuthFailure {
      rethrow;
    } on TimeoutException {
      throw const AuthFailure(0, 'El servidor tardó demasiado en responder.');
    } on Object {
      // Never expose TLS internals, tokens, server bodies or connection details in UI.
      throw const AuthFailure(
        0,
        'No se pudo conectar de forma segura al servidor del POS.',
      );
    }
  }

  void close() => _client.close();
}
