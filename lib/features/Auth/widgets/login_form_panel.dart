import 'package:flutter/material.dart';
import 'package:nex_order_app/core/auth/auth_scope.dart';
import 'package:nex_order_app/core/theme/app_text_styles.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../login_visuals.dart';
import 'login_input_field.dart';

class LoginFormPanel extends StatefulWidget {
  const LoginFormPanel({super.key});
  @override
  State<LoginFormPanel> createState() => _LoginFormPanelState();
}

class _LoginFormPanelState extends State<LoginFormPanel> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  String? _validation;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = AuthScope.of(context);
    if (auth.busy) return;
    if (_username.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _validation = 'Ingresa tu usuario y contraseña.');
      return;
    }
    setState(() => _validation = null);
    final password = _password.text;
    _password.clear();
    await auth.signIn(_username.text.trim(), password);
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final error = _validation ?? auth.error;
    final v = LoginVisuals.of(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 76,
            height: 5,
            decoration: BoxDecoration(
              color: v.gold,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 15),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'BIENVENIDO DE NUEVO',
              style: AppTextStyles.manropeBody(
                size: 44,
                weight: FontWeight.w700,
                color: v.foreground,
              ).copyWith(height: 1.25),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Inicia sesión para continuar.',
            style: AppTextStyles.manropeBody(size: 24, color: v.muted),
          ),
          const SizedBox(height: 49),
          Text(
            'Usuario',
            style: AppTextStyles.manropeLabel(size: 22, color: v.foreground),
          ),
          const SizedBox(height: 8),
          LoginInputField(
            hint: 'Ingresa tu usuario',
            controller: _username,
            enabled: !auth.busy,
          ),
          const SizedBox(height: 26),
          Text(
            'Contraseña',
            style: AppTextStyles.manropeLabel(size: 22, color: v.foreground),
          ),
          const SizedBox(height: 8),
          LoginInputField(
            hint: 'Ingresa tu contraseña',
            isPassword: true,
            controller: _password,
            enabled: !auth.busy,
            onSubmitted: (_) => _submit(),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                error,
                key: const Key('login-error'),
                style: AppTextStyles.manropeBody(size: 17, color: v.error),
              ),
            ),
          const SizedBox(height: 46),
          SizedBox(
            width: double.infinity,
            height: 72,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: v.button,
                ),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0x50FFE3BD)),
                boxShadow: [
                  BoxShadow(
                    color: v.gold.withValues(alpha: .08),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: auth.busy ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: const Color(0xFF17120E),
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: auth.busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF17120E),
                        ),
                      )
                    : Stack(
                        alignment: Alignment.center,
                        children: [
                          Center(
                            child: Text(
                              'Iniciar sesión',
                              style: AppTextStyles.manropeButton(
                                size: 24,
                                weight: FontWeight.w800,
                                color: const Color(0xFF17120E),
                              ),
                            ),
                          ),
                          const Align(
                            alignment: Alignment.centerRight,
                            child: Icon(LucideIcons.arrowRight, size: 32),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 68),
          Row(
            children: [
              Expanded(child: Divider(color: v.gold.withValues(alpha: .65))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'POWERED BY SENVIA',
                  style: AppTextStyles.manropeBody(
                    size: 12,
                    color: v.muted,
                  ).copyWith(letterSpacing: 2.8),
                ),
              ),
              Expanded(child: Divider(color: v.gold.withValues(alpha: .65))),
            ],
          ),
        ],
      ),
    );
  }
}
