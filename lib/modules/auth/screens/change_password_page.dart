import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();

  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();

  bool _busy = false;
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  String? _error;

  @override
  void dispose() {
    _currentPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  // Password requirements: same as Register Page.
  bool get _hasMinimumLength => _newPassword.text.length >= 8;

  bool get _isNotNumeric =>
      _newPassword.text.isNotEmpty &&
      !RegExp(r'^[0-9]+$').hasMatch(_newPassword.text);

  bool get _passwordsMatch =>
      _confirmPassword.text.isNotEmpty &&
      _newPassword.text == _confirmPassword.text;

  // UX estimate, not Django's password validation result.
  int get _passwordStrength {
    final password = _newPassword.text;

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

  Future<void> _changePassword() async {
    if (_busy) return;

    final currentPassword = _currentPassword.text;
    final newPassword = _newPassword.text;
    final confirmPassword = _confirmPassword.text;

    if (currentPassword.isEmpty ||
        newPassword.isEmpty ||
        confirmPassword.isEmpty) {
      setState(() => _error = 'Please fill in all fields.');
      return;
    }

    if (!_hasMinimumLength) {
      setState(() {
        _error = 'Password must contain at least 8 characters.';
      });
      return;
    }

    if (!_isNotNumeric) {
      setState(() {
        _error = 'Password cannot contain only numbers.';
      });
      return;
    }

    if (newPassword == currentPassword) {
      setState(() {
        _error = 'New password must be different from your current password.';
      });
      return;
    }

    if (newPassword != confirmPassword) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }

    final token = context.read<AuthState>().token;

    if (token == null) {
      setState(() {
        _error = 'Your session has expired. Please log in again.';
      });
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await context.read<ApiClient>().changePassword(
        token: token,
        oldPassword: currentPassword,
        newPassword: newPassword,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password changed successfully.'),
          backgroundColor: GrowMatchColors.primary50,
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
    if (_newPassword.text.isEmpty) {
      return const SizedBox.shrink();
    }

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
                margin: EdgeInsets.only(right: index == 2 ? 0 : 6),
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
        _buildRequirement('At least 8 characters', _hasMinimumLength),
        _buildRequirement('Cannot contain only numbers', _isNotNumeric),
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

  Widget _buildPasswordField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggle,
    Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            color: GrowMatchColors.primaryBase,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              onPressed: onToggle,
              icon: Icon(
                obscureText
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildError() {
    if (_error == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GrowMatchColors.accent10,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: GrowMatchColors.accent80),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GrowMatchColors.paper,
      appBar: AppBar(
        backgroundColor: GrowMatchColors.primaryBase,
        foregroundColor: GrowMatchColors.paper,
        title: const Text('Change Password'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Update your password.',
                    style: TextStyle(
                      fontFamily: GrowMatchTheme.headingFont,
                      color: GrowMatchColors.primaryBase,
                      fontSize: 27,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose a strong password to keep your account secure.',
                    style: TextStyle(
                      fontFamily: GrowMatchTheme.bodyFont,
                      color: GrowMatchColors.primary50,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Current Password
                  _buildPasswordField(
                    label: 'Current Password',
                    hint: 'Enter your current password',
                    controller: _currentPassword,
                    obscureText: _obscureCurrent,
                    onToggle: () {
                      setState(() {
                        _obscureCurrent = !_obscureCurrent;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  // New Password
                  _buildPasswordField(
                    label: 'New Password',
                    hint: 'Create a new password',
                    controller: _newPassword,
                    obscureText: _obscureNew,
                    onToggle: () {
                      setState(() {
                        _obscureNew = !_obscureNew;
                      });
                    },
                    onChanged: _onPasswordChanged,
                  ),

                  _buildPasswordStrength(),

                  const SizedBox(height: 20),

                  // Confirm New Password
                  _buildPasswordField(
                    label: 'Confirm New Password',
                    hint: 'Confirm your new password',
                    controller: _confirmPassword,
                    obscureText: _obscureConfirm,
                    onToggle: () {
                      setState(() {
                        _obscureConfirm = !_obscureConfirm;
                      });
                    },
                    onChanged: _onConfirmPasswordChanged,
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
                    _buildError(),
                  ],

                  const SizedBox(height: 28),

                  SizedBox(
                    height: 54,
                    child: FilledButton(
                      onPressed: _busy ? null : _changePassword,
                      child: _busy
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Update Password'),
                    ),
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
