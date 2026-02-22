import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/section_title.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _auth = AuthService();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();

  bool _loading = false;
  bool _hide1 = true;
  bool _hide2 = true;

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _signup() async {
    final email = _email.text.trim();
    final pass = _pass.text;
    final pass2 = _pass2.text;

    if (!email.contains('@')) {
      _snack('Enter a valid email');
      return;
    }
    if (pass.length < 6) {
      _snack('Password must be at least 6 characters');
      return;
    }
    if (pass != pass2) {
      _snack('Passwords do not match');
      return;
    }

    setState(() => _loading = true);
    try {
      await _auth.signUp(email: email, password: pass);
      if (!mounted) return;
      _snack('Account created. Check email if confirmation is enabled.');
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
    } catch (e) {
      _snack('Signup failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 42,
                    color: scheme.primary,
                  ),
                  const SizedBox(height: 14),
                  const SectionTitle(
                    title: 'Create Account',
                    subtitle:
                        'Start organizing tasks with priorities and due dates.',
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: _email,
                    label: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(Icons.mail_outline_rounded),
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _pass,
                    label: 'Password',
                    obscure: _hide1,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _hide1 = !_hide1),
                      icon: Icon(
                        _hide1
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _pass2,
                    label: 'Confirm Password',
                    obscure: _hide2,
                    prefixIcon: const Icon(Icons.lock_reset_rounded),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _hide2 = !_hide2),
                      icon: Icon(
                        _hide2
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Sign Up',
                    icon: Icons.person_add_alt_1_rounded,
                    loading: _loading,
                    onPressed: _signup,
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
