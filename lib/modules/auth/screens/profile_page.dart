import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import 'edit_profile_page.dart';
import 'change_password_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<Map<String, dynamic>>? _profileFuture;
  String? _loadedToken;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final token = context.watch<AuthState>().token;

    if (token != _loadedToken) {
      _loadedToken = token;
      _profileFuture = token == null
          ? null
          : context.read<ApiClient>().getProfile(token: token);
    }
  }

  Future<void> _refreshProfile() async {
    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() {
      _profileFuture = context.read<ApiClient>().getProfile(token: token);
    });

    try {
      await _profileFuture;
    } catch (_) {
      // Error is displayed by FutureBuilder.
    }
  }

  Future<void> _openEditProfile(Map<String, dynamic> profile) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditProfilePage(profile: profile)),
    );

    if (updated == true && mounted) {
      await _refreshProfile();
    }
  }

  Future<void> _openChangePassword() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
    );
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text(
          'Are you sure you want to log out of your account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: GrowMatchColors.accent80,
              foregroundColor: Colors.white,
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await context.read<AuthState>().logout();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('You have been logged out successfully.')),
    );
  }

  String _getInitials(String username) {
    if (username.isEmpty) return '?';
    return username.substring(0, 1).toUpperCase();
  }

  Widget _buildProfileInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: GrowMatchColors.primary10,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: GrowMatchColors.primaryBase, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 12,
                    color: GrowMatchColors.primary40,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? 'Not provided' : value,
                  style: TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 14,
                    color: GrowMatchColors.primaryBase,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileContent(Map<String, dynamic> profile) {
    final username = profile['username']?.toString() ?? 'User';
    final email = profile['email']?.toString() ?? '';
    final location = profile['location']?.toString() ?? '';
    final bio = profile['bio']?.toString() ?? '';

    return RefreshIndicator(
      onRefresh: _refreshProfile,
      color: GrowMatchColors.primaryBase,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 12),

            // Profile Avatar
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: GrowMatchColors.primaryBase,
                border: Border.all(color: GrowMatchColors.primary20, width: 5),
              ),
              alignment: Alignment.center,
              child: Text(
                _getInitials(username),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Profile Label
            Text(
              'MY PROFILE',
              style: TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 12,
                letterSpacing: 2,
                fontWeight: FontWeight.w700,
                color: GrowMatchColors.primary50,
              ),
            ),

            const SizedBox(height: 8),

            // Username
            Text(
              username,
              style: TextStyle(
                fontFamily: GrowMatchTheme.headingFont,
                fontSize: 28,
                color: GrowMatchColors.primaryBase,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            // Personal Information
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: GrowMatchColors.paper,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: GrowMatchColors.primary20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Personal Information',
                    style: TextStyle(
                      fontFamily: GrowMatchTheme.subheadingFont,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: GrowMatchColors.primaryBase,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _buildProfileInfo(
                    icon: Icons.person_outline,
                    label: 'Username',
                    value: username,
                  ),

                  const Divider(color: GrowMatchColors.primary20),

                  _buildProfileInfo(
                    icon: Icons.email_outlined,
                    label: 'Email Address',
                    value: email,
                  ),

                  const Divider(color: GrowMatchColors.primary20),

                  _buildProfileInfo(
                    icon: Icons.location_on_outlined,
                    label: 'Location',
                    value: location,
                  ),

                  const Divider(color: GrowMatchColors.primary20),

                  _buildProfileInfo(
                    icon: Icons.info_outline,
                    label: 'Bio',
                    value: bio,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Edit Profile Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: () => _openEditProfile(profile),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit Profile'),
                style: FilledButton.styleFrom(
                  backgroundColor: GrowMatchColors.primaryBase,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Change Password Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _openChangePassword,
                icon: const Icon(Icons.lock_outline, size: 18),
                label: const Text('Change Password'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: GrowMatchColors.primaryBase,
                  side: const BorderSide(color: GrowMatchColors.primaryBase),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Logout Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('Log Out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: GrowMatchColors.accent80,
                  side: const BorderSide(color: GrowMatchColors.accent80),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Footer
            Text(
              'Your growing journey starts here.',
              style: TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 13,
                color: GrowMatchColors.primary40,
                fontStyle: FontStyle.italic,
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // Login prompt when user is not authenticated
  Widget _buildLoginPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_outline_rounded,
              size: 64,
              color: GrowMatchColors.primary40,
            ),
            const SizedBox(height: 20),
            Text(
              'You are not logged in. Please log in to view your profile.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 15,
                color: GrowMatchColors.primaryBase,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 180,
              height: 48,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },
                icon: const Icon(Icons.login_rounded),
                label: const Text('Log In'),
                style: FilledButton.styleFrom(
                  backgroundColor: GrowMatchColors.primaryBase,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthState>();

    if (!authState.isLoggedIn) {
      return _buildLoginPrompt();
    }

    return FutureBuilder<Map<String, dynamic>>(
      future: _profileFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: GrowMatchColors.primaryBase,
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 52,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Unable to load profile',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Please check your connection and try again.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _refreshProfile,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(child: Text('No profile data available.'));
        }

        return _buildProfileContent(snapshot.data!);
      },
    );
  }
}
