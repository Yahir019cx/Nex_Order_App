import 'package:flutter/material.dart';
import 'core/theme/design_system.dart';
import 'core/theme/theme_scope.dart';
import 'core/auth/auth_api.dart';
import 'core/auth/auth_controller.dart';
import 'core/auth/auth_scope.dart';
import 'core/auth/session_vault.dart';
import 'features/Auth/auth_gate.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NexOrderApp());
}

class NexOrderApp extends StatefulWidget {
  final AuthController? auth;
  const NexOrderApp({super.key, this.auth});
  @override
  State<NexOrderApp> createState() => _NexOrderAppState();
}

class _NexOrderAppState extends State<NexOrderApp> {
  late final AuthController _auth;
  ThemeMode _themeMode = ThemeMode.system;
  void _toggleTheme() {
    final dark =
        _themeMode == ThemeMode.dark ||
        (_themeMode == ThemeMode.system &&
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark);
    setState(() => _themeMode = dark ? ThemeMode.light : ThemeMode.dark);
  }

  @override
  void initState() {
    super.initState();
    final api = widget.auth == null ? AuthApi() : null;
    _auth =
        widget.auth ??
        AuthController(api: api!, vault: SecureSessionVault(api.baseUrl));
    _auth.initialize();
  }

  @override
  void dispose() {
    if (widget.auth == null) _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      mode: _themeMode,
      onToggle: _toggleTheme,
      child: AuthScope(
        controller: _auth,
        child: MaterialApp(
          title: 'NexOrder Pro',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(Brightness.light),
          darkTheme: AppTheme.build(Brightness.dark),
          themeMode: _themeMode,
          home: const AuthGate(),
          routes: {'/dashboard': (_) => const AuthGate()},
        ),
      ),
    );
  }
}
