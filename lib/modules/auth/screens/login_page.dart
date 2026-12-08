
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _username = TextEditingController();
  final _password = TextEditingController();

  bool _busy = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final username = _username.text.trim();
    final password = _password.text;

    if (_busy) return;

    if (username.isEmpty || password.isEmpty) {
      setState(() => _error = 'Please fill in all fields.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await context.read<AuthState>().login(username, password);

      if (mounted) {
        Navigator.pop(context, true);
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = e.readableMessage);
      }
    } on Exception {
      if (mounted) {
        setState(() {
          _error = 'Could not reach the server. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _openRegister() {
    Navigator.pushNamed(context, '/register');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GrowMatchColors.paper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Compact branding header
                    Container(
                      padding: const EdgeInsets.fromLTRB(
                        28, 16, 28, 18,
                      ),
                      decoration: const BoxDecoration(
                        color: GrowMatchColors.primaryBase,
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(32),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.eco_rounded,
                                color: GrowMatchColors.secondary40,
                                size: 30,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'growmatch.',
                                style: TextStyle(
                                  fontFamily: GrowMatchTheme.headingFont,
                                  color: GrowMatchColors.paper,
                                  fontSize: 24,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Welcome\nback.',
                            style: TextStyle(
                              fontFamily: GrowMatchTheme.headingFont,
                              color: GrowMatchColors.paper,
                              fontSize: 32,
                              height: 1.08,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Find the right plants for your space '
                            'and continue your growing journey.',
                            style: TextStyle(
                              fontFamily: GrowMatchTheme.bodyFont,
                              color: GrowMatchColors.primary20,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '♧  Grow smarter. Live greener.',
                            style: TextStyle(
                              fontFamily: GrowMatchTheme.bodyFont,
                              color: GrowMatchColors.secondary40,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Login form
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        28, 32, 28, 28,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Login to GrowMatch',
                            style: TextStyle(
                              fontFamily: GrowMatchTheme.headingFont,
                              color: GrowMatchColors.primaryBase,
                              fontSize: 28,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Welcome back! Enter your account details below.',
                            style: TextStyle(
                              fontFamily: GrowMatchTheme.bodyFont,
                              color: GrowMatchColors.primary50,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 28),

                          Text(
                            'Username',
                            style: TextStyle(
                              fontFamily: GrowMatchTheme.bodyFont,
                              color: GrowMatchColors.primaryBase,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _username,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              hintText: 'Enter your username',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                          ),

                          const SizedBox(height: 20),

                          Text(
                            'Password',
                            style: TextStyle(
                              fontFamily: GrowMatchTheme.bodyFont,
                              color: GrowMatchColors.primaryBase,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _password,
                            obscureText: _obscurePassword,
                            onSubmitted: (_) => _login(),
                            decoration: InputDecoration(
                              hintText: 'Enter your password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                          ),

                          if (_error != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: GrowMatchColors.accent10,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    color: GrowMatchColors.accent80,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _error!,
                                      style: const TextStyle(
                                        color: GrowMatchColors.accent80,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 28),

                          SizedBox(
                            height: 54,
                            child: FilledButton(
                              onPressed: _busy ? null : _login,
                              child: _busy
                                  ? const SizedBox.square(
                                      dimension: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Login'),
                            ),
                          ),

                          const SizedBox(height: 24),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Don't have an account? ",
                                style: TextStyle(
                                  fontFamily: GrowMatchTheme.bodyFont,
                                  color: GrowMatchColors.primary50,
                                  fontSize: 13,
                                ),
                              ),
                              TextButton(
                                onPressed: _busy ? null : _openRegister,
                                child: const Text('Create account'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
