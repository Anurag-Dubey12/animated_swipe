import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../../core/widgets/glow_om.dart';
import '../cubit/auth_cubit.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = true;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<AuthCubit>();
    final ok = _signUp ? await cubit.signUp(_name.text, _email.text, _password.text) : await cubit.signIn(_email.text, _password.text);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Welcome! Your sadhana now syncs to the cloud 🙏')));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (a, b) => b.error != null || b.info != null,
      listener: (context, s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.error ?? s.info!))),
      builder: (context, s) => Scaffold(
        appBar: AppBar(),
        body: DivineBackground(
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              children: [
                const Center(child: GlowOm(size: 120)),
                const SizedBox(height: 12),
                Text(_signUp ? 'Create your account' : 'Welcome back', textAlign: TextAlign.center, style: AppTypography.display(size: 28, color: context.colors.onSurface)),
                const SizedBox(height: 6),
                Text('Your jaap count, puja streaks and favourites stay safe across devices.',
                    textAlign: TextAlign.center, style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant)),
                const SizedBox(height: 24),
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  child: _signUp
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextFormField(
                            controller: _name,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(labelText: 'Name', prefixIcon: Icon(Icons.person_outline_rounded)),
                            validator: (v) => (v ?? '').trim().isEmpty ? 'Please enter your name' : null,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline_rounded)),
                  validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim()) ? null : 'Enter a valid email',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(onPressed: () => setState(() => _obscure = !_obscure), icon: Icon(_obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded)),
                  ),
                  validator: (v) => (v ?? '').length < 6 ? 'At least 6 characters' : null,
                ),
                if (!_signUp)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _email.text.trim().isEmpty
                          ? ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your email first')))
                          : context.read<AuthCubit>().resetPassword(_email.text),
                      child: const Text('Forgot password?'),
                    ),
                  ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: s.busy ? null : _submit,
                  child: s.busy ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5)) : Text(_signUp ? 'Create account' : 'Sign in'),
                ),
                TextButton(
                  onPressed: () => setState(() => _signUp = !_signUp),
                  child: Text(_signUp ? 'Already have an account? Sign in' : 'New here? Create an account'),
                ),
              ].animate(interval: 40.ms).fadeIn(duration: 300.ms).slideY(begin: 0.08),
            ),
          ),
        ),
      ),
    );
  }
}
