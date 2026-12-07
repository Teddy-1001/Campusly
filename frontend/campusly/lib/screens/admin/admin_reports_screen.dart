import 'package:flutter/material.dart';

import '../../config/app_colors.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  String _selectedFilter = 'Pending';
  String _selectedType = 'All';

  final List<Map<String, dynamic>> _reports = [
    {
      'id': 'RPT-001',
      'type': 'Post',
      'title': 'Inappropriate discussion post',
      'description':
      'This post contains offensive language directed at other students.',
      'reportedContent': 'Some students here are completely useless...',
      'reportedBy': 'Brian Mwangi',
      'reportedUser': 'John Kamau',
      'reason': 'Harassment',
      'date': 'Today, 10:30 AM',
      'status': 'Pending',
      'icon': Icons.article_rounded,
      'color': const Color(0xFF60A5FA),
    },
    {
      'id': 'RPT-002',
      'type': 'Comment',
      'title': 'Offensive comment',
      'description':
      'A comment was reported for containing insulting language.',
      'reportedContent': 'You clearly do not know anything.',
      'reportedBy': 'Faith Njeri',
      'reportedUser': 'Kevin Mutua',
      'reason': 'Abusive language',
      'date': 'Today, 09:15 AM',
      'status': 'Pending',
      'icon': Icons.comment_rounded,
      'color': const Color(0xFFA78BFA),
    },
    {
      'id': 'RPT-003',
      'type': 'Event',
      'title': 'Suspicious event submission',
      'description':
      'A student reported an event that may contain misleading information.',
      'reportedContent': 'Exclusive Scholarship Opportunity',
      'reportedBy': 'Grace Wanjiku',
      'reportedUser': 'Peter Mwangi',
      'reason': 'Misleading information',
      'date': 'Yesterday, 04:20 PM',
      'status': 'Reviewed',
      'icon': Icons.event_rounded,
      'color': const Color(0xFFF59E0B),
    },
    {
      'id': 'RPT-004',
      'type': 'User',
      'title': 'Suspicious student account',
      'description':
      'This account may be impersonating another student.',
      'reportedContent': 'Account profile',
      'reportedBy': 'Samuel Kimani',
      'reportedUser': 'Unknown User',
      'reason': 'Impersonation',
      'date': 'Yesterday, 01:45 PM',
      'status': 'Resolved',
      'icon': Icons.person_rounded,
      'color': const Color(0xFFFB7185),
    },
  ];

  List<Map<String, dynamic>> get _filteredReports {
    return _reports.where((report) {
      final matchesStatus = _selectedFilter == 'All' ||
          report['status'] == _selectedFilter;

      final matchesType =
          _selectedType == 'All' || report['type'] == _selectedType;

      return matchesStatus && matchesType;
    }).toList();
  }

  int _countStatus(String status) {
    if (status == 'All') return _reports.length;

    return _reports
        .where((report) => report['status'] == status)
        .length;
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

                  const SizedBox(height: 18),

                  _buildFilters(),

                  const SizedBox(height: 20),

                  _buildTypeFilters(),

                  const SizedBox(height: 20),

                  _buildReportList(),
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
              color: AppColors.error.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.flag_rounded,
              color: AppColors.error,
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Content Reports',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Review and moderate reported content',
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
            'Pending',
            _countStatus('Pending').toString(),
            Icons.pending_actions_rounded,
            AppColors.warning,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _buildStatCard(
            'Reviewed',
            _countStatus('Reviewed').toString(),
            Icons.visibility_rounded,
            AppColors.info,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _buildStatCard(
            'Resolved',
            _countStatus('Resolved').toString(),
            Icons.check_circle_rounded,
            AppColors.success,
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
          'Moderation Centre',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),

        SizedBox(height: 5),

        Text(
          'Review reports submitted by campus members.',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // STATUS FILTERS

  Widget _buildFilters() {
    final filters = ['All', 'Pending', 'Reviewed', 'Resolved'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final selected = _selectedFilter == filter;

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
                  color: selected
                      ? AppColors.primary
                      : AppColors.card,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: selected
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
                child: Text(
                  '$filter (${_countStatus(filter)})',
                  style: TextStyle(
                    color: selected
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

  // REPORT TYPE FILTERS

  Widget _buildTypeFilters() {
    const types = ['All', 'Post', 'Comment', 'Event', 'User'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Report Category',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 12),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: types.map((type) {
            final selected = _selectedType == type;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedType = type;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primary.withValues(alpha: 0.12)
                      : AppColors.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
                child: Text(
                  type,
                  style: TextStyle(
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // REPORT LIST

  Widget _buildReportList() {
    final reports = _filteredReports;

    if (reports.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 45),
        child: const Column(
          children: [
            Icon(
              Icons.inbox_rounded,
              color: AppColors.textMuted,
              size: 45,
            ),
            SizedBox(height: 12),
            Text(
              'No reports found',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'There are no reports matching your filters.',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      children: reports.map((report) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _buildReportCard(report),
        );
      }).toList(),
    );
  }

  // REPORT CARD

  Widget _buildReportCard(Map<String, dynamic> report) {
    final status = report['status'] as String;

    final statusColor = status == 'Resolved'
        ? AppColors.success
        : status == 'Reviewed'
        ? AppColors.info
        : AppColors.warning;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: (report['color'] as Color)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  report['icon'] as IconData,
                  color: report['color'] as Color,
                  size: 20,
                ),
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report['title'],
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '${report['id']} • ${report['type']}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),

              _buildStatusBadge(status, statusColor),
            ],
          ),

          const SizedBox(height: 16),

          _buildInfoRow(
            Icons.person_outline_rounded,
            'Reported user',
            report['reportedUser'],
          ),

          const SizedBox(height: 9),

          _buildInfoRow(
            Icons.flag_outlined,
            'Reason',
            report['reason'],
          ),

          const SizedBox(height: 9),

          _buildInfoRow(
            Icons.schedule_rounded,
            'Submitted',
            report['date'],
          ),

          const SizedBox(height: 15),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'REPORTED CONTENT',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  report['reportedContent'],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showReportDetails(report),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Review Report',
                    style: TextStyle(fontSize: 10),
                  ),
                ),
              ),

              if (status != 'Resolved') ...[
                const SizedBox(width: 9),

                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _resolveReport(report),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Resolve',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // STATUS BADGE

  Widget _buildStatusBadge(String status, Color color) {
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
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  // INFORMATION ROW

  Widget _buildInfoRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 15,
          color: AppColors.textMuted,
        ),

        const SizedBox(width: 8),

        Text(
          '$title: ',
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 10,
          ),
        ),

        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // REVIEW REPORT

  void _showReportDetails(Map<String, dynamic> report) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (sheetContext) {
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

                  const Text(
                    'Report Details',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 20),

                  _buildInfoRow(
                    Icons.confirmation_number_outlined,
                    'Report ID',
                    report['id'],
                  ),

                  const SizedBox(height: 15),

                  _buildInfoRow(
                    Icons.category_outlined,
                    'Category',
                    report['type'],
                  ),

                  const SizedBox(height: 15),

                  _buildInfoRow(
                    Icons.person_outline_rounded,
                    'Reported user',
                    report['reportedUser'],
                  ),

                  const SizedBox(height: 15),

                  _buildInfoRow(
                    Icons.person_search_rounded,
                    'Reported by',
                    report['reportedBy'],
                  ),

                  const SizedBox(height: 15),

                  _buildInfoRow(
                    Icons.flag_outlined,
                    'Report reason',
                    report['reason'],
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Reported Content',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      report['reportedContent'],
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.6,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    report['description'],
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 25),

                  if (report['status'] != 'Resolved')
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              _dismissReport(report);
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textSecondary,
                            ),
                            child: const Text('Dismiss'),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              _resolveReport(report);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.success,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Resolve'),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // RESOLVE REPORT

  void _resolveReport(Map<String, dynamic> report) {
    setState(() {
      report['status'] = 'Resolved';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Report marked as resolved.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  // DISMISS REPORT

  void _dismissReport(Map<String, dynamic> report) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'Dismiss Report?',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: const Text(
            'This will mark the report as reviewed without taking action against the reported content.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.5,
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
                  report['status'] = 'Reviewed';
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Report dismissed.'),
                    backgroundColor: AppColors.info,
                  ),
                );
              },
              child: const Text(
                'Dismiss',
                style: TextStyle(color: AppColors.info),
              ),
            ),
          ],
        );
      },
    );
  }
}