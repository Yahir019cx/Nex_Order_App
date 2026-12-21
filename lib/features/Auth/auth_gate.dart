import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/auth/auth_scope.dart';
import '../../core/theme/design_system.dart';
import '../dashboard/app_shell.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(AuthScope.of(context).checkSession());
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    if (auth.restoring) {
      return Scaffold(
        backgroundColor: context.colors.background,
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (!auth.authenticated) return const LoginScreen();
    return Listener(
      onPointerDown: (_) => auth.activity(),
      onPointerSignal: (_) => auth.activity(),
      child: Focus(
        onKeyEvent: (_, _) {
          auth.activity();
          return KeyEventResult.ignored;
        },
        child: Stack(
          children: [
            const AppShell(),
            if (auth.disconnected)
              Positioned.fill(
                child: Material(
                  color: context.colors.background,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'No hay conexión segura con el servidor del POS.',
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => unawaited(auth.checkSession()),
                          child: const Text('Reconectar'),
                        ),
                        TextButton(
                          onPressed: () => unawaited(auth.logout()),
                          child: const Text('Cerrar sesión'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
