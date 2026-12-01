import 'package:jewelcase/shared/state/session_controller.dart';
import 'package:jewelcase/shared/theme/color_tokens.dart';
import 'package:jewelcase/shared/theme/motion.dart';
import 'package:jewelcase/shared/theme/radii.dart';
import 'package:jewelcase/shared/theme/shadows.dart';
import 'package:jewelcase/shared/theme/sizes.dart';
import 'package:jewelcase/shared/theme/spacing.dart';
import 'package:jewelcase/shared/theme/theme_context.dart';
import 'package:jewelcase/shared/widgets/brand/disc_logo.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _formWidth = 400.0;
  static const _logoSize = 64.0;
  static const _spinnerSize = 22.0;
  static const _spinnerStroke = 2.5;

  final _form = GlobalKey<FormState>();
  final _url = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<SessionController>().signIn(url: _url.text, username: _user.text.trim(), password: _pass.text);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.6, -0.8),
            radius: 1.4,
            colors: [
              scheme.primary.withValues(alpha: Opacities.strong),
              scheme.surface,
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.xxl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _formWidth),
              child: Form(
                key: _form,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: Shadows.glow(scheme.primary.withValues(alpha: Opacities.glow)),
                          ),
                          child: const DiscLogo(size: _logoSize),
                        ),
                      ),
                      const SizedBox(height: Space.xxl),
                      Text('Welcome to Jewelcase', style: context.text.displaySmall),
                      const SizedBox(height: Space.sm),
                      Text('Connect to your Navidrome server to start listening.', style: context.mutedText.bodyLarge),
                      const SizedBox(height: Space.xxxl),
                      TextFormField(
                        controller: _url,
                        validator: _required,
                        keyboardType: TextInputType.url,
                        autofillHints: const [AutofillHints.url],
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Server address',
                          hintText: 'music.example.com',
                          prefixIcon: Icon(LucideIcons.server),
                        ),
                      ),
                      const SizedBox(height: Space.md),
                      TextFormField(
                        controller: _user,
                        validator: _required,
                        autofillHints: const [AutofillHints.username],
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Username', prefixIcon: Icon(LucideIcons.user)),
                      ),
                      const SizedBox(height: Space.md),
                      TextFormField(
                        controller: _pass,
                        validator: _required,
                        obscureText: _obscure,
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(LucideIcons.lock),
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => _obscure = !_obscure),
                            icon: Icon(_obscure ? LucideIcons.eye : LucideIcons.eyeOff),
                          ),
                        ),
                      ),
                      AnimatedSize(
                        duration: Motion.medium,
                        child: _error == null
                            ? const SizedBox(height: Space.xxl)
                            : Padding(
                                padding: const EdgeInsets.symmetric(vertical: Space.lg),
                                child: Text(_error!, style: TextStyle(color: scheme.error)),
                              ),
                      ),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(Sizes.largeButton),
                          shape: const RoundedRectangleBorder(borderRadius: Radii.md),
                        ),
                        child: _busy
                            ? const SizedBox.square(
                                dimension: _spinnerSize,
                                child: CircularProgressIndicator(strokeWidth: _spinnerStroke),
                              )
                            : const Text('Connect'),
                      ),
                      const SizedBox(height: Space.lg),
                      Text(
                        'Your password is never stored — only a salted token.',
                        textAlign: TextAlign.center,
                        style: context.mutedText.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
