import 'package:campusly/services/api_service.dart';
import 'package:flutter/material.dart';

import '../../config/app_colors.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';

  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;
  String? _errorMessage;

  // final List<Map<String, dynamic>> _users = [
  //   {
  //     'name': 'Brian Mwangi',
  //     'email': 'brian.mwangi@student.mksu.ac.ke',
  //     'admission': 'BSCS/2025/001',
  //     'course': 'Computer Science',
  //     'year': 'Year 2',
  //     'role': 'Student',
  //     'verified': true,
  //     'suspended': false,
  //     'initials': 'BM',
  //     'color': const Color(0xFF60A5FA),
  //   },
  //   {
  //     'name': 'Grace Wanjiku',
  //     'email': 'grace.wanjiku@student.mksu.ac.ke',
  //     'admission': 'BSC/2024/045',
  //     'course': 'Business Administration',
  //     'year': 'Year 3',
  //     'role': 'Club Leader',
  //     'verified': true,
  //     'suspended': false,
  //     'initials': 'GW',
  //     'color': const Color(0xFFA78BFA),
  //   },
  //   {
  //     'name': 'Kevin Mutua',
  //     'email': 'kevin.mutua@student.mksu.ac.ke',
  //     'admission': 'BSCS/2026/023',
  //     'course': 'Computer Science',
  //     'year': 'Year 1',
  //     'role': 'Student',
  //     'verified': false,
  //     'suspended': false,
  //     'initials': 'KM',
  //     'color': const Color(0xFFF59E0B),
  //   },
  //   {
  //     'name': 'Faith Njeri',
  //     'email': 'faith.njeri@student.mksu.ac.ke',
  //     'admission': 'BSC/2025/078',
  //     'course': 'Information Technology',
  //     'year': 'Year 2',
  //     'role': 'Student',
  //     'verified': false,
  //     'suspended': false,
  //     'initials': 'FN',
  //     'color': const Color(0xFF22C55E),
  //   },
  //   {
  //     'name': 'Samuel Kimani',
  //     'email': 'samuel.kimani@student.mksu.ac.ke',
  //     'admission': 'BSC/2024/102',
  //     'course': 'Education',
  //     'year': 'Year 3',
  //     'role': 'Student',
  //     'verified': true,
  //     'suspended': true,
  //     'initials': 'SK',
  //     'color': const Color(0xFFFB7185),
  //   },
  // ];

  List<Map<String, dynamic>> get _filteredUsers {
    return _users.where((user) {
      final name = user['name'].toString().toLowerCase();
      final email = user['email'].toString().toLowerCase();
      final admission = user['admission'].toString().toLowerCase();

      final matchesSearch = name.contains(_searchQuery) ||
          email.contains(_searchQuery) ||
          admission.contains(_searchQuery);

      bool matchesFilter = true;

      switch (_selectedFilter) {
        case 'Students':
          matchesFilter = user['role'] == 'Student';
          break;

        case 'Club Leaders':
          matchesFilter = user['role'] == 'Club Leader';
          break;

        case 'Pending':
          matchesFilter =
              user['verified'] == false && user['suspended'] == false;
          break;

        case 'Suspended':
          matchesFilter = user['suspended'] == true;
          break;
      }

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int get _totalUsers => _users.length;

  int get _verifiedUsers =>
      _users.where((user) => user['verified'] == true).length;

  int get _pendingUsers => _users
      .where((user) =>
  user['verified'] == false && user['suspended'] == false)
      .length;

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.getAdminUsers();
      final users = List<Map<String, dynamic>>.from(
          response['data'] ?? [],
      );
      final mappedUsers = users.map((user) {
        final name = user['full_name']?.toString() ?? 'Unknown User';

        return {

          'id': user['id'],
          'name': name,
          'email': user['email']?.toString() ?? '',
          'admission': user['admission_number']?.toString() ??
              'Not provided',
          'course': user['course']?.toString() ?? 'Not provided',
          'year': user['year_of_study']?.toString() ?? 'Not provided',
          'role': _formatRole(user['role']?.toString()),
          'verified': user['is_verified'] == true,

          // Your current database/admin API does not provide
          // a suspended field, so keep this false for now.
          'suspended': false,

          'initials': _getInitials(name),
          'color': _getUserColor(user['id']),
        };

      }).toList();

      if(!mounted) return;

      setState(() {
        _users = mappedUsers;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.toString();
      });
    }
  }

  String _formatRole(String? role) {
    switch (role) {
      case 'club_leader':
        return 'Club Leader';

      case 'admin':
        return 'Admin';

      case 'moderator':
        return 'Moderator';

      case 'super_admin':
        return 'Super Admin';

      default:
        return 'Student';
    }
  }

  String _getInitials(String name) {
    final parts = name
        .trim()
        .split(' ')
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }

    if (name.isNotEmpty) {
      return name.substring(0, 1).toUpperCase();
    }

    return '?';
  }

  Color _getUserColor(dynamic id) {
    const colors = [
      AppColors.info,
      Color(0xFFA78BFA),
      AppColors.warning,
      AppColors.success,
      Color(0xFFFB7185),
    ];

    final index = (int.tryParse(id.toString()) ?? 0) % colors.length;

    return colors[index];
  }



  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadUsers();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _buildHeader(),

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatistics(),

                  const SizedBox(height: 28),

                  _buildSectionHeader(),

                  const SizedBox(height: 16),

                  _buildSearchField(),

                  const SizedBox(height: 18),

                  _buildFilters(),

                  const SizedBox(height: 20),

                  _buildUserList(),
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
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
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
            child: const Icon(
              Icons.people_alt_rounded,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'User Management',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Manage your campus community',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.more_vert_rounded,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // STATISTICS

  Widget _buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Users',
            _totalUsers.toString(),
            Icons.people_alt_rounded,
            AppColors.info,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _buildStatCard(
            'Verified',
            _verifiedUsers.toString(),
            Icons.verified_rounded,
            AppColors.success,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _buildStatCard(
            'Pending',
            _pendingUsers.toString(),
            Icons.pending_actions_rounded,
            AppColors.warning,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String title,
      String count,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 19),

          const SizedBox(height: 12),

          Text(
            count,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // SECTION HEADER

  Widget _buildSectionHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Campus Members',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),

        SizedBox(height: 5),

        Text(
          'View and manage registered student accounts.',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // SEARCH

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        onChanged: (value) {
          setState(() {
            _searchQuery = value.toLowerCase().trim();
          });
        },
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 12,
        ),
        decoration: const InputDecoration(
          hintText: 'Search name, email or admission number...',
          hintStyle: TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: AppColors.textMuted,
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  // FILTERS

  Widget _buildFilters() {
    final filters = [
      'All',
      'Students',
      'Club Leaders',
      'Pending',
      'Suspended',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 9),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.card,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
                child: Text(
                  filter,
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : AppColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // USER LIST

  Widget _buildUserList() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 45,
                color: AppColors.error,
              ),
              const SizedBox(height: 12),

              const Text(
                'Failed to load users',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                ),
              ),

              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: _loadUsers,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final users = _filteredUsers;

    if (users.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 45),
        child: Column(
          children: [
            Icon(
              Icons.person_search_rounded,
              size: 45,
              color: AppColors.textMuted,
            ),
            SizedBox(height: 12),
            Text(
              'No users found',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Try another search or filter.',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: users.map((user) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child: _buildUserCard(user),
        );
      }).toList(),
    );
  }

  // USER CARD

  Widget _buildUserCard(Map<String, dynamic> user) {
    final bool isSuspended = user['suspended'];
    final bool isVerified = user['verified'];

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor:
                (user['color'] as Color).withValues(alpha: 0.15),
                child: Text(
                  user['initials'],
                  style: TextStyle(
                    color: user['color'],
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user['name'],
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      user['email'],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuButton<String>(
                color: AppColors.surface,
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.textSecondary,
                ),
                onSelected: (value) {
                  if (value == 'details') {
                    _showUserDetails(user);
                  } else if (value == 'suspend') {
                    _toggleSuspension(user);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'details',
                    child: Text(
                      'View profile',
                      style: TextStyle(color: AppColors.textPrimary),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'suspend',
                    child: Text(
                      isSuspended ? 'Reactivate account' : 'Suspend account',
                      style: TextStyle(
                        color: isSuspended
                            ? AppColors.success
                            : AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 15),

          const Divider(color: AppColors.divider, height: 1),

          const SizedBox(height: 13),

          Row(
            children: [
              _buildRoleBadge(user['role']),

              const SizedBox(width: 7),

              _buildVerificationBadge(
                isSuspended
                    ? 'Suspended'
                    : isVerified
                    ? 'Verified'
                    : 'Pending',
              ),

              const Spacer(),

              TextButton(
                onPressed: () => _showUserDetails(user),
                child: const Text(
                  'View Profile',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          if (!isVerified && !isSuspended) ...[
            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _verifyUser(user),
                icon: const Icon(
                  Icons.verified_rounded,
                  size: 16,
                ),
                label: const Text(
                  'Verify Account',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ROLE BADGE

  Widget _buildRoleBadge(String role) {
    final isLeader = role == 'Club Leader';

    final color = isLeader
        ? const Color(0xFFA78BFA)
        : AppColors.info;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        role,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // VERIFICATION BADGE

  Widget _buildVerificationBadge(String status) {
    final color = status == 'Verified'
        ? AppColors.success
        : status == 'Suspended'
        ? AppColors.error
        : AppColors.warning;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // VERIFY USER

  void _verifyUser(Map<String, dynamic> user) {
    setState(() {
      user['verified'] = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${user['name']} has been verified.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  // SUSPEND OR REACTIVATE

  void _toggleSuspension(Map<String, dynamic> user) {
    final isSuspended = user['suspended'] as bool;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(
            isSuspended ? 'Reactivate Account?' : 'Suspend Account?',
            style: const TextStyle(
              color: AppColors.textPrimary,
            ),
          ),
          content: Text(
            isSuspended
                ? 'Allow ${user['name']} to access Campusly again?'
                : 'Are you sure you want to suspend ${user['name']}?',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                setState(() {
                  user['suspended'] = !isSuspended;
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isSuspended
                          ? 'Account reactivated.'
                          : 'Account suspended.',
                    ),
                    backgroundColor: isSuspended
                        ? AppColors.success
                        : AppColors.error,
                  ),
                );
              },
              child: Text(
                isSuspended ? 'Reactivate' : 'Suspend',
                style: TextStyle(
                  color: isSuspended
                      ? AppColors.success
                      : AppColors.error,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // USER DETAILS

  void _showUserDetails(Map<String, dynamic> user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      height: 4,
                      width: 40,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  Center(
                    child: CircleAvatar(
                      radius: 36,
                      backgroundColor: (user['color'] as Color)
                          .withValues(alpha: 0.15),
                      child: Text(
                        user['initials'],
                        style: TextStyle(
                          color: user['color'],
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Center(
                    child: Text(
                      user['name'],
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  Center(
                    child: Text(
                      user['email'],
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 25),

                  _buildDetailRow(
                    Icons.badge_outlined,
                    'Admission Number',
                    user['admission'],
                  ),

                  _buildDetailRow(
                    Icons.school_outlined,
                    'Course',
                    user['course'],
                  ),

                  _buildDetailRow(
                    Icons.calendar_today_rounded,
                    'Study Year',
                    user['year'],
                  ),

                  _buildDetailRow(
                    Icons.admin_panel_settings_outlined,
                    'Account Role',
                    user['role'],
                  ),

                  _buildDetailRow(
                    Icons.verified_outlined,
                    'Verification',
                    user['verified'] ? 'Verified' : 'Not verified',
                  ),

                  _buildDetailRow(
                    Icons.lock_outline_rounded,
                    'Account Status',
                    user['suspended'] ? 'Suspended' : 'Active',
                  ),

                  const SizedBox(height: 20),

                  if (!user['verified'] && !user['suspended'])
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _verifyUser(user);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Verify Student'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 19,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
              ),
            ),
          ),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}