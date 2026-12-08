import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/melon_art.dart';
import 'sign_up_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  String? _localError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _localError = null);
    final app = context.read<AppState>();
    try {
      await app.signIn(_email.text.trim(), _password.text);
    } catch (e) {
      setState(() => _localError = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _forgot() async {
    final emailCtrl = TextEditingController(text: _email.text.trim());
    final codeCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    var sent = false;
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            return Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + MediaQuery.viewInsetsOf(ctx).bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Reset password', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  if (sent) ...[
                    const SizedBox(height: 10),
                    TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Code')),
                    const SizedBox(height: 10),
                    TextField(
                      controller: passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'New password'),
                    ),
                  ],
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () async {
                      final app = context.read<AppState>();
                      try {
                        if (!sent) {
                          await app.auth.forgotPassword(emailCtrl.text.trim());
                          setSheet(() => sent = true);
                        } else {
                          await app.auth.confirmForgotPassword(
                            emailCtrl.text.trim(),
                            codeCtrl.text.trim(),
                            passCtrl.text,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        }
                      } catch (e) {
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('$e')));
                        }
                      }
                    },
                    child: Text(sent ? 'Set new password' : 'Send code'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    emailCtrl.dispose();
    codeCtrl.dispose();
    passCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final tablet = AppTheme.isTablet(context);

    final form = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        children: [
          const RocketMark(size: 148),
          Text(
            'mElon',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: MelonColors.brand,
                  height: 1,
                ),
          ),
          Text(
            'Basic Education',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: MelonColors.brandDark,
                ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(child: Divider(color: Color(0xFFF6C453), thickness: 2)),
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: const BoxDecoration(color: Color(0xFFF59E0B), shape: BoxShape.circle),
              ),
              const Expanded(child: Divider(color: Color(0xFFF6C453), thickness: 2)),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Learning is fun.',
            style: TextStyle(color: MelonColors.muted, fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'Email address',
              prefixIcon: Icon(Icons.mail_outline_rounded, color: MelonColors.brand),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: _obscure,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded, color: MelonColors.brand),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              ),
            ),
          ),
          if (_localError != null) ...[
            const SizedBox(height: 10),
            Text(_localError!, style: const TextStyle(color: MelonColors.danger, fontWeight: FontWeight.w700)),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: app.busy ? null : _submit,
              child: app.busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Sign In', style: TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(child: Divider()),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text('or', style: TextStyle(color: MelonColors.muted, fontWeight: FontWeight.w700)),
              ),
              Expanded(child: Divider()),
            ],
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignUpScreen()));
            },
            icon: const Icon(Icons.person_outline_rounded),
            label: const Text('Create account', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          TextButton.icon(
            onPressed: _forgot,
            icon: const Icon(Icons.help_outline_rounded),
            label: const Text('Forgot password', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: tablet ? 48 : 24, vertical: 16),
            child: form,
          ),
        ),
      ),
    );
  }
}
