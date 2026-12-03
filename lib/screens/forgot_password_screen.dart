import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';
import '../widgets/bubbles_backdrop.dart';
import '../widgets/common.dart';

/// Forgot password: type your email, Firebase emails a reset link.
class ForgotPasswordScreen extends StatefulWidget {
  final String initialEmail;
  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _email;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.initialEmail.trim());
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  /// Firebase sends the person a link by email; the new password is chosen on
  /// that page, then they log in again.
  Future<void> _send() async {
    if (_busy || !_form.currentState!.validate()) return;
    final email = _email.text.trim();
    setState(() => _busy = true);
    try {
      if (!await Db.emailExists(email)) {
        if (mounted) {
          showToast(context, 'No account was found with this email.');
        }
        return;
      }
      await AuthService.sendPasswordReset(email);
      if (!mounted) return;
      showToast(context,
          'We sent a reset link to $email. Open it, choose a new password, then log in.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showToast(context, AuthService.friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // rebuild when the theme changes
    return Scaffold(
      body: BubblesBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(28)),
                        child: Form(
                          key: _form,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Icon(Icons.lock_reset,
                                  size: 52, color: AppColors.blue),
                              const SizedBox(height: 12),
                              const Text('Forgot password?',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900)),
                              const SizedBox(height: 8),
                              Text(
                                  'Enter the email of your account. We will '
                                  'send a link to it, then you can '
                                  'choose a new password.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: AppColors.muted)),
                              const SizedBox(height: 20),
                              TextFormField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                decoration:
                                    inputDeco('Email', Icons.email_outlined),
                                validator: (v) => (v == null ||
                                        !v.contains('@') ||
                                        !v.contains('.'))
                                    ? 'Enter a valid email'
                                    : null,
                                onFieldSubmitted: (_) => _send(),
                              ),
                              const SizedBox(height: 20),
                              GradientButton(
                                  label: 'Send link',
                                  loading: _busy,
                                  onPressed: _send),
                              const SizedBox(height: 6),
                              TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Back to Log In')),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
