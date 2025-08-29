import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import 'auth_controller.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final c = Get.find<AuthController>();

  final emailCtl = TextEditingController();
  final userCtl  = TextEditingController();
  final passCtl  = TextEditingController();
  final pass2Ctl = TextEditingController();

  final _userFocus  = FocusNode();
  final _passFocus  = FocusNode();
  final _pass2Focus = FocusNode();

  bool _showPass  = false;
  bool _showPass2 = false;
  bool _valid     = false;
  bool _mismatch  = false;

  @override
  void initState() {
    super.initState();
    for (final ctl in [emailCtl, userCtl, passCtl, pass2Ctl]) {
      ctl.addListener(_recomputeValid);
    }
  }

  void _recomputeValid() {
    final ok  = emailCtl.text.trim().isNotEmpty &&
                userCtl.text.trim().isNotEmpty &&
                passCtl.text.isNotEmpty &&
                pass2Ctl.text.isNotEmpty;

    final mis = passCtl.text.isNotEmpty &&
                pass2Ctl.text.isNotEmpty &&
                passCtl.text != pass2Ctl.text;

    setState(() {
      _valid = ok && !mis;
      _mismatch = mis;
    });
  }

  @override
  void dispose() {
    emailCtl.dispose();
    userCtl.dispose();
    passCtl.dispose();
    pass2Ctl.dispose();
    _userFocus.dispose();
    _passFocus.dispose();
    _pass2Focus.dispose();
    super.dispose();
  }

  void _goBackToLogin() {
    if (Navigator.canPop(context)) {
      Get.back();
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  void _submit() {
    if (!_valid) return;
    c.email.value = emailCtl.text.trim();
    c.password.value = passCtl.text;
    c.register(userCtl.text.trim());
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
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _goBackToLogin,
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
                      label: const Text('Back'),
                      style: TextButton.styleFrom(foregroundColor: AppTheme.subtext),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Register', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 20),

                  AppTextField(
                    controller: emailCtl,
                    hint: 'Enter Email',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _userFocus.requestFocus(),
                  ),
                  const SizedBox(height: 12),

                  AppTextField(
                    controller: userCtl,
                    hint: 'Create Username',
                    focusNode: _userFocus,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _passFocus.requestFocus(),
                  ),
                  const SizedBox(height: 12),

                  AppTextField(
                    controller: passCtl,
                    hint: 'Create Password',
                    obscure: !_showPass,
                    focusNode: _passFocus,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _pass2Focus.requestFocus(),
                    trailing: IconButton(
                      icon: _GoldenEyeIcon(showing: _showPass), 
                      onPressed: () => setState(() => _showPass = !_showPass),
                    ),
                  ),
                  const SizedBox(height: 12),

                  AppTextField(
                    controller: pass2Ctl,
                    hint: 'Confirm Password',
                    obscure: !_showPass2,
                    focusNode: _pass2Focus,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    trailing: IconButton(
                      icon: _GoldenEyeIcon(showing: _showPass2),
                      onPressed: () => setState(() => _showPass2 = !_showPass2),
                    ),
                  ),

                  if (_mismatch) ...[
                    const SizedBox(height: 6),
                    const Text(
                      'The password and confirmation do not match.',
                      style: TextStyle(color: Colors.redAccent, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 18),

                  Obx(() {
                    final loading = c.isLoading.value;
                    final enabled = _valid && !loading;
                    return AppButton(
                      text: loading ? 'Creating...' : 'Register',
                      onPressed: enabled ? _submit : null,
                      loading: loading,
                      gradient: enabled ? AppTheme.primaryCta : null,
                    );
                  }),

                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Have an account? ', style: TextStyle(color: AppTheme.subtext)),
                      TextButton(
                        onPressed: _goBackToLogin,
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.golden,
                          padding: EdgeInsets.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ).copyWith(
                          overlayColor: WidgetStateProperty.all(AppTheme.golden.withOpacity(0.08)),
                        ),
                        child: const Text(
                          'Login here',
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

