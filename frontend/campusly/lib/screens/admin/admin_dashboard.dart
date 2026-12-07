import 'package:campusly/screens/admin/%20widgets/admin_sidebar.dart';
import 'package:campusly/screens/admin/%20widgets/admin_stat_card.dart';
import 'package:campusly/screens/admin/admin_events_screen.dart';
import 'package:campusly/screens/admin/admin_reports_screen.dart';
import 'package:campusly/screens/admin/admin_users_screen.dart';
import 'package:campusly/services/admin_service.dart';
import 'package:flutter/material.dart';

import '../../config/app_colors.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  int _totalUsers = 0;
  int _totalEvents = 0;
  int _pendingEvents = 0;
  int _pendingUsers = 0;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardStats();
  }

  Future<void> _loadDashboardStats() async {
    try {
      final response = await AdminService.getDashboardStats();
      if (!mounted) return;
      if (response['success'] == true && response['data'] != null) {
        final data = response['data'];
        setState(() {
          _totalUsers = data['total_users'] ?? 0;
          _totalEvents = data['total_events'] ?? 0;
          _pendingEvents = data['pending_events'] ?? 0;
          _pendingUsers = data['pending_users'] ?? 0;
          _isLoadingStats = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingStats = false;
      });
    }
  }

  final List<Map<String, dynamic>> _navigationItems = [
    {
      'label': 'Overview',
      'icon': Icons.dashboard_rounded,
    },
    {
      'label': 'Events',
      'icon': Icons.event_rounded,
    },
    {
      'label': 'Users',
      'icon': Icons.people_alt_rounded,
    },
    {
      'label': 'Reports',
      'icon': Icons.flag_rounded,
    },
    {
      'label': 'Settings',
      'icon': Icons.settings_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _buildOverview(),
            const AdminEventsScreen(),
            const AdminUsersScreen(),
            const AdminReportsScreen(),
            const AdminSettingsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  // OVERVIEW

  Widget _buildOverview() {
    return RefreshIndicator(
      onRefresh: _loadDashboardStats,
      color: AppColors.primary,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildHeader(),

                const SizedBox(height: 28),

                _buildWelcomeSection(),

                const SizedBox(height: 28),

                _buildSectionHeader(
                  'Platform Overview',
                  'View Campusly activity',
                ),

                const SizedBox(height: 16),

                _buildStatistics(),

                const SizedBox(height: 30),

                _buildSectionHeader(
                  'Needs Attention',
                  'Items requiring your review',
                ),

                const SizedBox(height: 16),

                _buildPendingApprovals(),

                const SizedBox(height: 30),

                _buildSectionHeader(
                  'Recent Activity',
                  'Latest platform updates',
                ),

                const SizedBox(height: 16),

                _buildRecentActivity(),

                const SizedBox(height: 20),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          height: 43,
          width: 43,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.admin_panel_settings_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),

        const SizedBox(width: 12),

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CAMPUSLY',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                'ADMINISTRATION',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),

        Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.textPrimary,
            ),
          ),
        ),

        const SizedBox(width: 10),

        CircleAvatar(
          radius: 21,
          backgroundColor: AppColors.primary.withValues(alpha: 0.15),
          child: const Icon(
            Icons.person_rounded,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  // WELCOME

  Widget _buildWelcomeSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFDD2D4A),
            Color(0xFF8F2037),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            bottom: -25,
            child: Icon(
              Icons.admin_panel_settings_rounded,
              size: 125,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'ADMIN CONTROL CENTER',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Welcome back, Admin',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Manage your campus community and keep everything running smoothly.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 12,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  const Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Machakos University',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // SECTION HEADER

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // STATISTICS

  Widget _buildStatistics() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.12,
      children: [
        AdminStatCard(
          title: 'Total Students',
          value: _isLoadingStats ? '...' : '$_totalUsers',
          subtitle: 'Registered accounts',
          icon: Icons.people_alt_rounded,
          color: const Color(0xFF60A5FA),
        ),
        AdminStatCard(
          title: 'Total Events',
          value: _isLoadingStats ? '...' : '$_totalEvents',
          subtitle: 'Across campus',
          icon: Icons.event_rounded,
          color: const Color(0xFFA78BFA),
        ),
        AdminStatCard(
          title: 'Pending Approval',
          value: _isLoadingStats ? '...' : '$_pendingEvents',
          subtitle: 'Requires attention',
          icon: Icons.pending_actions_rounded,
          color: const Color(0xFFF59E0B),
        ),
        const AdminStatCard(
          title: 'Reported Content',
          value: '04',
          subtitle: 'Awaiting review',
          icon: Icons.flag_rounded,
          color: Color(0xFFEF4444),
        ),
      ],
    );
  }

  // PENDING APPROVALS

  Widget _buildPendingApprovals() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildApprovalRow(
            icon: Icons.event_rounded,
            color: AppColors.warning,
            title: 'Event submissions',
            subtitle: _isLoadingStats
                ? 'Loading pending events...'
                : '$_pendingEvents events awaiting approval',
            count: _isLoadingStats ? '...' : '$_pendingEvents',
            onTap: () => _selectTab(1),
          ),

          const Divider(
            color: AppColors.divider,
            height: 25,
          ),

          _buildApprovalRow(
            icon: Icons.flag_rounded,
            color: AppColors.error,
            title: 'Reported content',
            subtitle: '4 reports need attention',
            count: '04',
            onTap: () => _selectTab(3),
          ),

          const Divider(
            color: AppColors.divider,
            height: 25,
          ),

          _buildApprovalRow(
            icon: Icons.person_add_alt_1_rounded,
            color: AppColors.info,
            title: 'User verification',
            subtitle: _isLoadingStats
                ? 'Loading pending users...'
                : '$_pendingUsers accounts awaiting verification',
            count: _isLoadingStats ? '...' : '$_pendingUsers',
            onTap: () => _selectTab(2),
          ),
        ],
      ),
    );
  }

  Widget _buildApprovalRow({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String count,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          Text(
            count,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),

          const SizedBox(width: 8),

          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textMuted,
            size: 20,
          ),
        ],
      ),
    );
  }

  // RECENT ACTIVITY

  Widget _buildRecentActivity() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildActivityRow(
            icon: Icons.check_circle_rounded,
            color: AppColors.success,
            title: 'Event approved',
            subtitle: 'Tech Innovation Summit',
            time: '10 min ago',
          ),

          const Divider(color: AppColors.divider, height: 25),

          _buildActivityRow(
            icon: Icons.person_add_rounded,
            color: AppColors.info,
            title: 'New student registered',
            subtitle: 'A new account was created',
            time: '35 min ago',
          ),

          const Divider(color: AppColors.divider, height: 25),

          _buildActivityRow(
            icon: Icons.flag_rounded,
            color: AppColors.error,
            title: 'New content report',
            subtitle: 'A discussion post was reported',
            time: '1 hour ago',
          ),
        ],
      ),
    );
  }

  Widget _buildActivityRow({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String time,
  }) {
    return Row(
      children: [
        Container(
          height: 38,
          width: 38,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: color,
            size: 17,
          ),
        ),

        const SizedBox(width: 12),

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
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),

        Text(
          time,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 9,
          ),
        ),
      ],
    );
  }

  // PLACEHOLDER PAGES

  Widget _buildPlaceholder(String title, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 55,
            color: AppColors.primary,
          ),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'We will build this section next.',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // NAVIGATION

  void _selectTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border),
        ),
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _selectTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textMuted,
          elevation: 0,
          selectedFontSize: 10,
          unselectedFontSize: 9,
          items: _navigationItems.map((item) {
            return BottomNavigationBarItem(
              icon: Icon(item['icon']),
              activeIcon: Icon(
                item['icon'],
                size: 25,
              ),
              label: item['label'],
            );
          }).toList(),
        ),
      ),
    );
  }
}