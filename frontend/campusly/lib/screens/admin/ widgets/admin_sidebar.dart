// ?variant="standard" id="62841" title="Campusly Admin Settings Screen"}
import 'package:campusly/config/app_colors.dart';
import 'package:flutter/material.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  bool _eventNotifications = true;
  bool _reportNotifications = true;
  bool _userVerification = true;
  bool _autoApproveEvents = false;
  bool _maintenanceMode = false;
  bool _allowRegistrations = true;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _buildHeader(),

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAdminProfile(),

                  const SizedBox(height: 28),

                  _buildSectionTitle(
                    'Campus Management',
                    'Manage your university information.',
                  ),

                  const SizedBox(height: 13),

                  _buildSettingsGroup([
                    _buildSettingsTile(
                      icon: Icons.school_rounded,
                      title: 'University Information',
                      subtitle: 'Manage campus name and details',
                      onTap: _showUniversityDialog,
                    ),
                    _buildDivider(),
                    _buildSettingsTile(
                      icon: Icons.groups_rounded,
                      title: 'Manage Moderators',
                      subtitle: 'Assign and manage moderators',
                      onTap: () => _showComingSoon('Moderator Management'),
                    ),
                  ]),

                  const SizedBox(height: 25),

                  _buildSectionTitle(
                    'Content & Moderation',
                    'Control how community content is managed.',
                  ),

                  const SizedBox(height: 13),

                  _buildSettingsGroup([
                    _buildSwitchTile(
                      icon: Icons.event_available_rounded,
                      title: 'Auto-approve Events',
                      subtitle: 'Automatically approve submitted events',
                      value: _autoApproveEvents,
                      onChanged: (value) {
                        setState(() => _autoApproveEvents = value);
                      },
                    ),
                    _buildDivider(),
                    _buildSwitchTile(
                      icon: Icons.verified_user_rounded,
                      title: 'Require User Verification',
                      subtitle: 'Require verification before full access',
                      value: _userVerification,
                      onChanged: (value) {
                        setState(() => _userVerification = value);
                      },
                    ),
                  ]),

                  const SizedBox(height: 25),

                  _buildSectionTitle(
                    'Notifications',
                    'Choose which admin alerts you receive.',
                  ),

                  const SizedBox(height: 13),

                  _buildSettingsGroup([
                    _buildSwitchTile(
                      icon: Icons.event_note_rounded,
                      title: 'Event Notifications',
                      subtitle: 'Get alerts for new event submissions',
                      value: _eventNotifications,
                      onChanged: (value) {
                        setState(() => _eventNotifications = value);
                      },
                    ),
                    _buildDivider(),
                    _buildSwitchTile(
                      icon: Icons.flag_rounded,
                      title: 'Report Notifications',
                      subtitle: 'Get alerts when content is reported',
                      value: _reportNotifications,
                      onChanged: (value) {
                        setState(() => _reportNotifications = value);
                      },
                    ),
                  ]),

                  const SizedBox(height: 25),

                  _buildSectionTitle(
                    'Platform Configuration',
                    'Manage access to the Campusly platform.',
                  ),

                  const SizedBox(height: 13),

                  _buildSettingsGroup([
                    _buildSwitchTile(
                      icon: Icons.person_add_alt_1_rounded,
                      title: 'Allow Registrations',
                      subtitle: 'Allow new students to create accounts',
                      value: _allowRegistrations,
                      onChanged: (value) {
                        setState(() => _allowRegistrations = value);
                      },
                    ),
                    _buildDivider(),
                    _buildSwitchTile(
                      icon: Icons.construction_rounded,
                      title: 'Maintenance Mode',
                      subtitle: 'Temporarily restrict platform access',
                      value: _maintenanceMode,
                      onChanged: (value) {
                        setState(() => _maintenanceMode = value);
                      },
                    ),
                  ]),

                  const SizedBox(height: 25),

                  _buildSectionTitle(
                    'Account & Security',
                    'Manage your administrator account.',
                  ),

                  const SizedBox(height: 13),

                  _buildSettingsGroup([
                    _buildSettingsTile(
                      icon: Icons.lock_outline_rounded,
                      title: 'Change Password',
                      subtitle: 'Update your administrator password',
                      onTap: () => _showComingSoon('Change Password'),
                    ),
                    _buildDivider(),
                    _buildSettingsTile(
                      icon: Icons.history_rounded,
                      title: 'Admin Activity Logs',
                      subtitle: 'View administrator actions',
                      onTap: () => _showComingSoon('Activity Logs'),
                    ),
                  ]),

                  const SizedBox(height: 25),

                  _buildSectionTitle(
                    'About',
                    'Campusly application information.',
                  ),

                  const SizedBox(height: 13),

                  _buildSettingsGroup([
                    _buildSettingsTile(
                      icon: Icons.info_outline_rounded,
                      title: 'App Version',
                      subtitle: 'Campusly Admin • Version 1.0.0',
                      showArrow: false,
                    ),
                  ]),

                  const SizedBox(height: 30),

                  Center(
                    child: Column(
                      children: [
                        const Text(
                          'CAMPUSLY',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Connecting campus communities.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Made for students, by students.',
                          style: TextStyle(
                            color: AppColors.textMuted.withValues(alpha: 0.6),
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.settings_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Admin Settings',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Configure your campus platform',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ADMIN PROFILE

  Widget _buildAdminProfile() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary.withValues(alpha: 0.20), AppColors.card],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            height: 55,
            width: 55,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.admin_panel_settings_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Campus Administrator',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Administrator Account',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
                SizedBox(height: 7),
                Row(
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      color: AppColors.success,
                      size: 13,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Verified Admin',
                      style: TextStyle(
                        color: AppColors.success,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }

  // SECTION TITLE

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
        ),
      ],
    );
  }

  // SETTINGS GROUP

  Widget _buildSettingsGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }

  // SETTINGS TILE

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    bool showArrow = true,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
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
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
            if (showArrow)
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  // ICON CONTAINER

  Widget _buildIconContainer(IconData icon) {
    return Container(
      height: 37,
      width: 37,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, color: AppColors.textSecondary, size: 18),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      indent: 63,
      endIndent: 14,
      color: AppColors.border,
    );
  }

  // UNIVERSITY INFORMATION DIALOG

  void _showUniversityDialog() {
    final nameController = TextEditingController(text: 'Machakos University');

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'University Information',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: TextField(
            controller: nameController,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              labelText: 'University Name',
              labelStyle: const TextStyle(color: AppColors.textMuted),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('University settings are currently UI-only.'),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // COMING SOON

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature will be implemented soon.'),
        backgroundColor: AppColors.surface,
      ),
    );
  }
}
