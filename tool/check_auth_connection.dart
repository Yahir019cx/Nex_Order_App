import 'package:nex_order_app/core/auth/auth_api.dart';
import 'package:nex_order_app/core/auth/platform_client.dart';
import 'dart:io';

Future<void> main() async {
  final server = AuthApi.defaultBaseUrl;
  final client = createAuthHttpClient(server);
  try {
    final health = await client
        .get(server.resolve('/health'))
        .timeout(const Duration(seconds: 8));
    final protected = await client
        .get(server.resolve('/api/admin/access'))
        .timeout(const Duration(seconds: 8));
    if (health.statusCode != 200 || protected.statusCode != 401) {
      throw StateError('El servidor no respondió con el contrato esperado.');
    }
    stdout.writeln(
      'HTTPS verificado: health=200, acceso sin sesión=401. No se enviaron credenciales.',
    );
  } finally {
    client.close();
  }
}
