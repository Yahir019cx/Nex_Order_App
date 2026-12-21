import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

http.Client createAuthHttpClient(Uri baseUrl) {
  final context = SecurityContext(withTrustedRoots: true);
  const configuredCa = String.fromEnvironment('NEXORDER_CA_FILE');
  String? certificate = configuredCa.isEmpty ? null : configuredCa;
  // Explicit trust in the public certificate installed by local NexOrder setup.
  // No badCertificateCallback or global certificate validation bypass.
  if (certificate == null &&
      Platform.isWindows &&
      baseUrl.host == 'localhost') {
    final appData = Platform.environment['LOCALAPPDATA'];
    if (appData != null) {
      final local = File('$appData/SENVIA/NexOrderWS/tls.cer');
      if (local.existsSync()) certificate = local.path;
    }
  }
  if (certificate != null) {
    final bytes = File(certificate).readAsBytesSync();
    final isPem = ascii
        .decode(bytes.take(27).toList(), allowInvalid: true)
        .startsWith('-----BEGIN CERTIFICATE-----');
    context.setTrustedCertificatesBytes(
      isPem
          ? bytes
          : utf8.encode(
              '-----BEGIN CERTIFICATE-----\n${base64.encode(bytes)}\n-----END CERTIFICATE-----\n',
            ),
    );
  }
  return IOClient(HttpClient(context: context));
}
