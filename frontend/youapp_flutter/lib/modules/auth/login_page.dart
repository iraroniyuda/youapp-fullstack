import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app_routes.dart';
import '../../core/navigation/route_observer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import 'auth_controller.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with RouteAware {
  final c = Get.find<AuthController>();

  final emailCtl = TextEditingController();
  final passCtl  = TextEditingController();

  final _passFocus = FocusNode();

  bool _obscure = true;
  bool _canLogin = false;

  @override
  void initState() {
    super.initState();
    for (final ctl in [emailCtl, passCtl]) {
      ctl.addListener(_recomputeValid);
    }
  }

  void _recomputeValid() {
    final ok = emailCtl.text.trim().isNotEmpty && passCtl.text.isNotEmpty;
    if (ok != _canLogin) setState(() => _canLogin = ok);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void didPopNext() {
    _clearFields();
    super.didPopNext();
  }

  void _clearFields() {
    emailCtl.clear();
    passCtl.clear();
    setState(() {
      _obscure = true;
      _canLogin = false;
    });
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    emailCtl.dispose();
    passCtl.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_canLogin) return;
    final email = emailCtl.text.trim();
    final pass  = passCtl.text;
    c.email.value = email;
    c.password.value = pass;
    c.login();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                children: [
                  const SizedBox(height: 8),
                  if (Navigator.canPop(context))
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: Get.back,
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
                        label: const Text('Back'),
                        style: TextButton.styleFrom(foregroundColor: AppTheme.subtext),
                      ),
                    ),
                  const SizedBox(height: 8),
                  const Text('Login', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 20),

                  AppTextField(
                    key: const Key('emailField'),
                    controller: emailCtl,
                    hint: 'Enter Username/Email',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _passFocus.requestFocus(),
                  ),
                  const SizedBox(height: 14),

                  AppTextField(
                    key: const Key('passwordField'),
                    controller: passCtl,
                    hint: 'Enter Password',
                    obscure: _obscure,
                    focusNode: _passFocus,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    trailing: IconButton(
                      icon: _GoldenEyeIcon(showing: !_obscure),
                      onPressed: () => setState(() => _obscure = !_obscure),
                      tooltip: _obscure ? 'Show password' : 'Hide password',
                    ),
                  ),

                  const SizedBox(height: 18),

                  Obx(() {
                    final loading = c.isLoading.value;
                    final enabled = _canLogin && !loading;
                    return AppButton(
                      key: const Key('loginButton'),
                      text: loading ? 'Signing in...' : 'Login',
                      onPressed: enabled ? _submit : null,
                      loading: loading,
                      gradient: AppTheme.primaryCta,
                    );
                  }),

                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('No account? ', style: TextStyle(color: AppTheme.subtext)),
                      TextButton(
                        onPressed: () => Get.toNamed(AppRoutes.register),
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.golden,
                          padding: EdgeInsets.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ).copyWith(
                          overlayColor: WidgetStateProperty.all(AppTheme.golden.withOpacity(0.08)),
                        ),
                        child: const Text(
                          'Register here',
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                            decorationThickness: 1.5,
                            color: AppTheme.golden,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoldenEyeIcon extends StatelessWidget {
  final bool showing;
  const _GoldenEyeIcon({required this.showing});

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      showing ? Icons.visibility : Icons.visibility_off,
      size: 22,
      color: Colors.white,
    );
    return ShaderMask(
      shaderCallback: (rect) => AppTheme.goldenGradient.createShader(rect),
      blendMode: BlendMode.srcIn,
      child: icon,
    );
  }
}
