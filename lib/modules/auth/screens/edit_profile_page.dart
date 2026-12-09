import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({required this.profile, super.key});

  final Map<String, dynamic> profile;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _emailController;
  late final TextEditingController _locationController;
  late final TextEditingController _bioController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _emailController = TextEditingController(
      text: widget.profile['email']?.toString() ?? '',
    );

    _locationController = TextEditingController(
      text: widget.profile['location']?.toString() ?? '',
    );

    _bioController = TextEditingController(
      text: widget.profile['bio']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final token = context.read<AuthState>().token;

    if (token == null) return;

    setState(() => _isSaving = true);

    try {
      await context.read<ApiClient>().updateProfile(
        token: token,
        email: _emailController.text.trim(),
        location: _locationController.text.trim(),
        bio: _bioController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: GrowMatchColors.primaryBase,
        ),
      );

      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.readableMessage),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: GrowMatchColors.primary50),
      filled: true,
      fillColor: GrowMatchColors.paper,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: GrowMatchColors.primary20),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: GrowMatchColors.primary20),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: GrowMatchColors.primaryBase,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: GrowMatchTheme.subheadingFont,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: GrowMatchColors.primaryBase,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final username = widget.profile['username']?.toString() ?? 'User';

    return Scaffold(
      backgroundColor: GrowMatchColors.secondary10,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: GrowMatchColors.secondary10,
        foregroundColor: GrowMatchColors.primaryBase,
        elevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: GrowMatchColors.primaryBase,
                      child: Text(
                        username.isEmpty ? '?' : username[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      username,
                      style: TextStyle(
                        fontFamily: GrowMatchTheme.headingFont,
                        fontSize: 23,
                        color: GrowMatchColors.primaryBase,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Update your personal information',
                      style: TextStyle(
                        fontFamily: GrowMatchTheme.bodyFont,
                        fontSize: 13,
                        color: GrowMatchColors.primary40,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: GrowMatchColors.paper,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: GrowMatchColors.primary20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Email Address'),

                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration(
                        label: 'Email',
                        icon: Icons.email_outlined,
                        hint: 'Enter your email address',
                      ),
                      validator: (value) {
                        final email = value?.trim() ?? '';

                        if (email.isEmpty) return null;

                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(email)) {
                          return 'Enter a valid email address';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 24),

                    _buildSectionTitle('Location'),

                    TextFormField(
                      controller: _locationController,
                      maxLength: 100,
                      decoration: _inputDecoration(
                        label: 'Location',
                        icon: Icons.location_on_outlined,
                        hint: 'Where are you from?',
                      ),
                    ),

                    const SizedBox(height: 12),

                    _buildSectionTitle('About You'),

                    TextFormField(
                      controller: _bioController,
                      maxLength: 200,
                      maxLines: 4,
                      minLines: 3,
                      decoration: _inputDecoration(
                        label: 'Bio',
                        icon: Icons.info_outline,
                        hint: 'Tell us something about yourself...',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: FilledButton.styleFrom(
                    backgroundColor: GrowMatchColors.primaryBase,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Save Changes',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 12),

              Center(
                child: TextButton(
                  onPressed: _isSaving ? null : () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: GrowMatchColors.primary50),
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
