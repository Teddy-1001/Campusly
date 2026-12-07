import 'package:campusly/providers/auth_provider.dart';
import 'package:campusly/screens/more/settings/account_security_screen.dart';
import 'package:campusly/screens/more/settings/change_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Notification preferences
  bool eventNotifications = true;
  bool discussionNotifications = true;
  bool clubNotifications = true;
  bool marketplaceNotifications = false;

  // Privacy preferences
  bool showOnlineStatus = true;
  bool publicProfile = true;

  // Local theme preference
  String selectedTheme = 'Dark';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeader(),

                  const SizedBox(height: 30),

                  // APPEARANCE
                  _buildSectionHeading('APPEARANCE'),

                  _buildSettingsCard([
                    _buildSettingsTile(
                      icon: Icons.palette_outlined,
                      title: 'Theme',
                      subtitle: 'Choose your preferred appearance',
                      trailing: Text(
                        selectedTheme,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onTap: _showThemeSelector,
                    ),
                  ]),

                  const SizedBox(height: 25),

                  // NOTIFICATIONS
                  _buildSectionHeading('NOTIFICATIONS'),

                  _buildSettingsCard([
                    _buildSwitchTile(
                      icon: Icons.event_available_rounded,
                      title: 'Events',
                      subtitle: 'Updates about campus events',
                      value: eventNotifications,
                      onChanged: (value) {
                        setState(() => eventNotifications = value);
                      },
                    ),

                    _buildDivider(),

                    _buildSwitchTile(
                      icon: Icons.forum_outlined,
                      title: 'Discussions',
                      subtitle: 'Replies and new conversations',
                      value: discussionNotifications,
                      onChanged: (value) {
                        setState(() => discussionNotifications = value);
                      },
                    ),

                    _buildDivider(),

                    _buildSwitchTile(
                      icon: Icons.groups_outlined,
                      title: 'Clubs & Societies',
                      subtitle: 'Club announcements and updates',
                      value: clubNotifications,
                      onChanged: (value) {
                        setState(() => clubNotifications = value);
                      },
                    ),

                    _buildDivider(),

                    _buildSwitchTile(
                      icon: Icons.storefront_outlined,
                      title: 'Marketplace',
                      subtitle: 'Updates about marketplace activity',
                      value: marketplaceNotifications,
                      onChanged: (value) {
                        setState(() => marketplaceNotifications = value);
                      },
                    ),
                  ]),

                  const SizedBox(height: 25),

                  // PRIVACY
                  _buildSectionHeading('PRIVACY'),

                  _buildSettingsCard([
                    _buildSwitchTile(
                      icon: Icons.visibility_outlined,
                      title: 'Public Profile',
                      subtitle: 'Allow other students to view your profile',
                      value: publicProfile,
                      onChanged: (value) {
                        setState(() => publicProfile = value);
                      },
                    ),

                    _buildDivider(),

                    _buildSwitchTile(
                      icon: Icons.circle_outlined,
                      title: 'Online Status',
                      subtitle: 'Show when you are active on Campusly',
                      value: showOnlineStatus,
                      onChanged: (value) {
                        setState(() => showOnlineStatus = value);
                      },
                    ),
                  ]),

                  const SizedBox(height: 25),

                  // SECURITY
                  // SECURITY
                  _buildSectionHeading('SECURITY'),

                  _buildSettingsCard([
                    _buildSettingsTile(
                      icon: Icons.lock_outline_rounded,
                      title: 'Change Password',
                      subtitle: 'Update your account password',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ChangePasswordScreen(),
                          ),
                        );
                      },
                    ),

                    _buildDivider(),

                    _buildSettingsTile(
                      icon: Icons.security_rounded,
                      title: 'Account Security',
                      subtitle: 'Manage your account protection',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AccountSecurityScreen(),
                          ),
                        );
                      },
                    ),

                    _buildDivider(),

                    Consumer<AuthProvider>(
                      builder: (context, auth, child) {
                        return _buildSettingsTile(
                          icon: Icons.fingerprint_rounded,
                          title: 'Biometric Login',
                          subtitle: auth.canUseBiometrics
                              ? auth.biometricEnabled
                              ? 'Fingerprint or Face ID is enabled'
                              : 'Use biometrics to quickly unlock Campusly'
                              : 'Biometric authentication is not available',
                          trailing: auth.canUseBiometrics
                              ? Switch.adaptive(
                            value: auth.biometricEnabled,
                            onChanged: (value) async {
                              if (value) {
                                final success =
                                await auth.enableBiometricLogin();

                                if (!context.mounted) return;

                                if (!success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Biometric authentication failed.',
                                      ),
                                    ),
                                  );
                                }
                              } else {
                                await auth.disableBiometricLogin();
                              }
                            },
                            activeTrackColor: AppColors.primary,
                            inactiveTrackColor: AppColors.border,
                          )
                              : null,
                          onTap: () {},
                        );
                      },
                    ),
                  ]),

                  _buildDivider(),

                  const SizedBox(height: 25),

                  // ABOUT
                  _buildSectionHeading('ABOUT CAMPUSLY'),

                  _buildSettingsCard([
                    _buildSettingsTile(
                      icon: Icons.info_outline_rounded,
                      title: 'About Campusly',
                      subtitle: 'Learn more about our community',
                      onTap: () {
                        _showInfoDialog(
                          'About Campusly',
                          'Campusly is a student community platform '
                              'that connects university students through '
                              'events, discussions, clubs, notes and more.',
                        );
                      },
                    ),

                    _buildDivider(),

                    _buildSettingsTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Policy',
                      subtitle: 'How we handle your information',
                      onTap: () {
                        _showInfoDialog(
                          'Privacy Policy',
                          'Our privacy policy will be available here.',
                        );
                      },
                    ),

                    _buildDivider(),

                    _buildSettingsTile(
                      icon: Icons.description_outlined,
                      title: 'Terms of Service',
                      subtitle: 'Read our terms and conditions',
                      onTap: () {
                        _showInfoDialog(
                          'Terms of Service',
                          'Our terms of service will be available here.',
                        );
                      },
                    ),
                  ]),

                  const SizedBox(height: 35),

                  // VERSION
                  const Center(
                    child: Column(
                      children: [
                        Text(
                          'CAMPUSLY',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3,
                          ),
                        ),

                        SizedBox(height: 7),

                        Text(
                          'Version 1.0.0',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: 5),

                        Text(
                          'Made for students, by students.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: 17,
            ),
          ),
        ),

        const SizedBox(width: 16),

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),

              SizedBox(height: 4),

              Text(
                'Customize your experience.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // SECTION HEADING
  Widget _buildSectionHeading(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 3),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  // SETTINGS CARD
  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }

  // NORMAL SETTINGS TILE
  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        child: Row(
          children: [
            _buildIconContainer(icon),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),

            if (trailing != null) ...[
              trailing,
              const SizedBox(width: 8),
            ] else
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  // SWITCH TILE
  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
      child: Row(
        children: [
          _buildIconContainer(icon),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.border,
          ),
        ],
      ),
    );
  }

  // ICON CONTAINER
  Widget _buildIconContainer(IconData icon) {
    return Container(
      height: 39,
      width: 39,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: AppColors.primary, size: 19),
    );
  }

  // DIVIDER
  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Divider(height: 1, thickness: 0.5, color: AppColors.border),
    );
  }

  // THEME SELECTOR
  void _showThemeSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Choose Theme',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 7),

                  const Text(
                    'Select how Campusly should look.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 20),

                  ...['Dark', 'Light', 'System'].map((theme) {
                    final isSelected = selectedTheme == theme;

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        theme == 'Dark'
                            ? Icons.dark_mode_rounded
                            : theme == 'Light'
                            ? Icons.light_mode_rounded
                            : Icons.settings_brightness_rounded,
                        color: AppColors.primary,
                      ),
                      title: Text(
                        theme,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primary,
                            )
                          : const Icon(
                              Icons.circle_outlined,
                              color: AppColors.textSecondary,
                            ),
                      onTap: () {
                        setState(() => selectedTheme = theme);
                        setSheetState(() {});
                        Navigator.pop(context);

                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text('$theme theme selected.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    );
                  }),

                  const SizedBox(height: 15),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // INFORMATION DIALOG
  void _showInfoDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: Text(
            message,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.6,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Close',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
