
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  bool _busy = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  bool get _hasMinimumLength => _password.text.length >= 8;

  bool get _isNotNumeric =>
      _password.text.isNotEmpty &&
      !RegExp(r'^[0-9]+$').hasMatch(_password.text);

  bool get _passwordsMatch =>
      _confirmPassword.text.isNotEmpty &&
      _password.text == _confirmPassword.text;

  bool get _passwordsDoNotMatch =>
      _confirmPassword.text.isNotEmpty &&
      _password.text != _confirmPassword.text;

  // This is a UX estimate, not Django's password validation result.
  int get _passwordStrength {
    final password = _password.text;

    if (password.isEmpty) return 0;

    int score = 0;

    if (password.length >= 8) score++;
    if (password.length >= 12) score++;

    final hasLower = RegExp(r'[a-z]').hasMatch(password);
    final hasUpper = RegExp(r'[A-Z]').hasMatch(password);
    final hasNumber = RegExp(r'[0-9]').hasMatch(password);
    final hasSpecial = RegExp(r'[^a-zA-Z0-9]').hasMatch(password);

    final characterTypes = [
      hasLower,
      hasUpper,
      hasNumber,
      hasSpecial,
    ].where((value) => value).length;

    if (characterTypes >= 2) score++;
    if (characterTypes >= 3) score++;

    if (score <= 1) return 1;
    if (score <= 2) return 2;
    return 3;
  }

  String get _strengthLabel {
    switch (_passwordStrength) {
      case 1:
        return 'Weak';
      case 2:
        return 'Medium';
      case 3:
        return 'Strong';
      default:
        return '';
    }
  }

  Color get _strengthColor {
    switch (_passwordStrength) {
      case 1:
        return const Color(0xFFD65B5B);
      case 2:
        return const Color(0xFFD69A36);
      case 3:
        return GrowMatchColors.secondaryBase;
      default:
        return GrowMatchColors.line;
    }
  }

  void _onPasswordChanged(String value) {
    setState(() {
      _error = null;
    });
  }

  void _onConfirmPasswordChanged(String value) {
    setState(() {
      _error = null;
    });
  }

  Future<void> _register() async {
    final username = _username.text.trim();
    final password = _password.text;
    final confirmPassword = _confirmPassword.text;

    if (_busy) return;

    if (username.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      setState(() => _error = 'Please fill in all fields.');
      return;
    }

    if (!_hasMinimumLength) {
      setState(() => _error = 'Password must contain at least 8 characters.');
      return;
    }

    if (!_isNotNumeric) {
      setState(() => _error = 'Password cannot contain only numbers.');
      return;
    }

    if (password != confirmPassword) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await context.read<AuthState>().register(
            username,
            password,
            confirmPassword,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Account created successfully. Please log in.',
          ),
        ),
      );

      Navigator.pop(context);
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

  void _openLogin() {
    Navigator.pop(context);
  }

  Widget _buildRequirement(String label, bool fulfilled) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(
            fulfilled ? Icons.check_circle : Icons.circle_outlined,
            size: 16,
            color: fulfilled
                ? GrowMatchColors.secondaryBase
                : GrowMatchColors.primary30,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 12,
                color: fulfilled
                    ? GrowMatchColors.secondaryBase
                    : GrowMatchColors.primary50,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordStrength() {
    if (_password.text.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Password strength',
              style: TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 12,
                color: GrowMatchColors.primary50,
              ),
            ),
            Text(
              _strengthLabel,
              style: TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _strengthColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(3, (index) {
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(
                  right: index == 2 ? 0 : 6,
                ),
                height: 5,
                decoration: BoxDecoration(
                  color: _passwordStrength >= index + 1
                      ? _strengthColor
                      : GrowMatchColors.primary20,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 14),
        Text(
          'Password requirements',
          style: TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: GrowMatchColors.primaryBase,
          ),
        ),
        const SizedBox(height: 8),
        _buildRequirement(
          'At least 8 characters',
          _hasMinimumLength,
        ),
        _buildRequirement(
          'Cannot contain only numbers',
          _isNotNumeric,
        ),
        const SizedBox(height: 4),
        Text(
          'Avoid common passwords and passwords that are '
          'too similar to your username.',
          style: TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 11,
            height: 1.5,
            color: GrowMatchColors.primary50,
          ),
        ),
      ],
    );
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
                    // Branding header
                    Container(
                      padding: const EdgeInsets.fromLTRB(
                        28, 16, 28, 22,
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
                            'Create your\naccount.',
                            style: TextStyle(
                              fontFamily: GrowMatchTheme.headingFont,
                              color: GrowMatchColors.paper,
                              fontSize: 32,
                              height: 1.08,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Start your growing journey with GrowMatch.',
                            style: TextStyle(
                              fontFamily: GrowMatchTheme.bodyFont,
                              color: GrowMatchColors.primary20,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Register form
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        28, 28, 28, 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Create your account',
                            style: TextStyle(
                              fontFamily: GrowMatchTheme.headingFont,
                              color: GrowMatchColors.primaryBase,
                              fontSize: 27,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Fill in the details below to get started.',
                            style: TextStyle(
                              fontFamily: GrowMatchTheme.bodyFont,
                              color: GrowMatchColors.primary50,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Username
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
                              hintText: 'Choose a username',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Password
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
                            textInputAction: TextInputAction.next,
                            onChanged: _onPasswordChanged,
                            decoration: InputDecoration(
                              hintText: 'Create a password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword =
                                        !_obscurePassword;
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

                          _buildPasswordStrength(),

                          const SizedBox(height: 18),

                          // Confirm password
                          Text(
                            'Confirm Password',
                            style: TextStyle(
                              fontFamily: GrowMatchTheme.bodyFont,
                              color: GrowMatchColors.primaryBase,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _confirmPassword,
                            obscureText: _obscureConfirmPassword,
                            textInputAction: TextInputAction.done,
                            onChanged: _onConfirmPasswordChanged,
                            onSubmitted: (_) => _register(),
                            decoration: InputDecoration(
                              hintText: 'Confirm your password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                          ),

                          if (_confirmPassword.text.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  _passwordsMatch
                                      ? Icons.check_circle
                                      : Icons.error_outline,
                                  size: 16,
                                  color: _passwordsMatch
                                      ? GrowMatchColors.secondaryBase
                                      : GrowMatchColors.accent80,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _passwordsMatch
                                      ? 'Passwords match'
                                      : 'Passwords do not match',
                                  style: TextStyle(
                                    fontFamily: GrowMatchTheme.bodyFont,
                                    fontSize: 12,
                                    color: _passwordsMatch
                                        ? GrowMatchColors.secondaryBase
                                        : GrowMatchColors.accent80,
                                  ),
                                ),
                              ],
                            ),
                          ],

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

                          const SizedBox(height: 24),

                          SizedBox(
                            height: 54,
                            child: FilledButton(
                              onPressed: _busy ? null : _register,
                              child: _busy
                                  ? const SizedBox.square(
                                      dimension: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Create Account'),
                            ),
                          ),

                          const SizedBox(height: 20),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Already have an account? ',
                                style: TextStyle(
                                  fontFamily: GrowMatchTheme.bodyFont,
                                  color: GrowMatchColors.primary50,
                                  fontSize: 13,
                                ),
                              ),
                              TextButton(
                                onPressed: _busy ? null : _openLogin,
                                child: const Text('Login'),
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
