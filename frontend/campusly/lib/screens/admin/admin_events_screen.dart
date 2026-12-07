import 'package:campusly/services/admin_service.dart';
import 'package:flutter/material.dart';

import '../../config/app_colors.dart';

class AdminEventsScreen extends StatefulWidget {
  const AdminEventsScreen({super.key});

  @override
  State<AdminEventsScreen> createState() => _AdminEventsScreenState();
}

class _AdminEventsScreenState extends State<AdminEventsScreen> {
  String _selectedFilter = 'Pending';
  String _searchQuery = '';

  final List<Map<String, dynamic>> _events = [];


  bool _isLoading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> get _filteredEvents {
    return _events.where((event) {
      final matchesFilter =
          _selectedFilter == 'All' || event['status'] == _selectedFilter;

      final matchesSearch =
          event['title'].toString().toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          event['organizer'].toString().toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );

      return matchesFilter && matchesSearch;
    }).toList();
  }

  int _countEvents(String status) {
    if (status == 'All') return _events.length;

    return _events.where((event) => event['status'] == status).length;
  }

  Future<void> _loadEvents() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await AdminService.getEvents();

      final rawEvents = response['events'] ?? response['data'] ?? [];
      final events = List<Map<String, dynamic>>.from(rawEvents);

      final mappedEvents = events.map((event) {
        final status = event['status']?.toString() ?? 'pending';
        return {
          'id': event['id'],

          'title': event['title']?.toString() ?? 'Untitled Event',

          'organizer': event['organizer_name']?.toString() ??
              event['creator_name']?.toString() ??
              'Unknown Organizer',

          'category': event['category']?.toString() ?? 'General',

          'date': _formatDate(event['event_date']),

          'time': _formatTime(event['event_date']),

          'location': event['venue']?.toString() ?? 'Venue not specified',

          'description':
              event['description']?.toString() ?? 'No description provided.',

          'status': _formatStatus(status),

          'icon': _getEventIcon(event['category']?.toString()),

          'color': _getEventColor(event['category']?.toString()),
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        _events
          ..clear()
          ..addAll(mappedEvents);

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

  String _formatStatus(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return 'Approved';

      case 'rejected':
        return 'Rejected';

      default:
        return 'Pending';
    }
  }

  String _formatDate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return 'Date not specified';
    }

    try {
      final date = DateTime.parse(value.toString());

      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];

      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  String _formatTime(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return 'Time not specified';
    }

    try {
      final date = DateTime.parse(value.toString());

      final hour = date.hour;
      final minute = date.minute;

      final period = hour >= 12 ? 'PM' : 'AM';

      final displayHour = hour % 12 == 0 ? 12 : hour % 12;

      return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
    } catch (_) {
      return '';
    }
  }

  IconData _getEventIcon(String? category) {
    switch (category?.toLowerCase()) {
      case 'technology':
        return Icons.computer_rounded;

      case 'entertainment':
        return Icons.music_note_rounded;

      case 'sports':
        return Icons.sports_soccer_rounded;

      case 'health':
        return Icons.favorite_rounded;

      case 'academic':
        return Icons.school_rounded;

      case 'business':
        return Icons.business_center_rounded;

      default:
        return Icons.event_rounded;
    }
  }

  Color _getEventColor(String? category) {
    switch (category?.toLowerCase()) {
      case 'technology':
        return AppColors.info;

      case 'entertainment':
        return const Color(0xFFA78BFA);

      case 'sports':
        return AppColors.success;

      case 'health':
        return const Color(0xFFFB7185);

      case 'academic':
        return AppColors.warning;

      default:
        return AppColors.primary;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadEvents,
              color: AppColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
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

                    _buildEventList(),
                  ],
                ),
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
            child: const Icon(
              Icons.event_note_rounded,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Event Management',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Review and manage campus events',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 10),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: _loadEvents,
            tooltip: 'Refresh events',
            icon: const Icon(
              Icons.refresh_rounded,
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
            title: 'Pending',
            count: _countEvents('Pending').toString(),
            icon: Icons.pending_actions_rounded,
            color: AppColors.warning,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _buildStatCard(
            title: 'Approved',
            count: _countEvents('Approved').toString(),
            icon: Icons.check_circle_outline_rounded,
            color: AppColors.success,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _buildStatCard(
            title: 'Rejected',
            count: _countEvents('Rejected').toString(),
            icon: Icons.cancel_outlined,
            color: AppColors.error,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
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
          'Submitted Events',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),

        SizedBox(height: 5),

        Text(
          'Review submissions from your campus community.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 11),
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
            _searchQuery = value;
          });
        },
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
        decoration: const InputDecoration(
          hintText: 'Search events or organizers...',
          hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 12),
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
    final filters = ['All', 'Pending', 'Approved', 'Rejected'];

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
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.card,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Text(
                  '$filter (${_countEvents(filter)})',
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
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

  // EVENT LIST

  Widget _buildEventList() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 45),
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
                'Failed to load events',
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
                onPressed: _loadEvents,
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

    final events = _filteredEvents;

    if (events.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 45),
        child: const Column(
          children: [
            Icon(
              Icons.event_busy_rounded,
              size: 45,
              color: AppColors.textMuted,
            ),
            SizedBox(height: 12),
            Text(
              'No events found',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Try changing your search or filter.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ),
      );
    }

    return Column(
      children: events.map((event) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _buildEventCard(event),
        );
      }).toList(),
    );
  }

  // EVENT CARD

  Widget _buildEventCard(Map<String, dynamic> event) {
    final status = event['status'] as String;

    final statusColor = status == 'Approved'
        ? AppColors.success
        : status == 'Rejected'
        ? AppColors.error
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: (event['color'] as Color).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  event['icon'] as IconData,
                  color: event['color'] as Color,
                  size: 23,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event['title'],
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      event['organizer'],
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

          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: AppColors.textMuted,
                size: 14,
              ),

              const SizedBox(width: 6),

              Text(
                event['date'],
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),

              const SizedBox(width: 15),

              const Icon(
                Icons.access_time_rounded,
                color: AppColors.textMuted,
                size: 14,
              ),

              const SizedBox(width: 6),

              Text(
                event['time'],
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.textMuted,
                size: 14,
              ),

              const SizedBox(width: 6),

              Expanded(
                child: Text(
                  event['location'],
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          const Divider(color: AppColors.divider, height: 1),

          const SizedBox(height: 13),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showEventDetails(event),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'View Details',
                    style: TextStyle(fontSize: 10),
                  ),
                ),
              ),

              if (status == 'Pending') ...[
                const SizedBox(width: 9),

                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _approveEvent(event),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Approve',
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

          if (status == 'Pending') ...[
            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => _rejectEvent(event),
                child: const Text(
                  'Reject Submission',
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // STATUS BADGE

  Widget _buildStatusBadge(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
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

  // APPROVE EVENT

  Future<void> _approveEvent(Map<String, dynamic> event) async {
    try {
      final eventId = int.parse(event['id'].toString());

      await AdminService.approveEvent(eventId);

      if (!mounted) return;

      setState(() {
        event['status'] = 'Approved';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${event['title']} approved successfully.'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  // REJECT EVENT

  void _rejectEvent(Map<String, dynamic> event) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'Reject Event?',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: Text(
            'Are you sure you want to reject "${event['title']}"?',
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
              onPressed: () async {
                final navigator = Navigator.of(dialogContext);
                final messenger = ScaffoldMessenger.of(context);
                navigator.pop();
                try {
                  final eventId = int.parse(event['id'].toString());
                  await AdminService.rejectEvent(eventId);
                  if (!mounted) return;

                  setState(() {
                    event['status'] = 'Rejected';
                  });

                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Event rejected successfully.'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                } catch (error) {
                  if (!mounted) return;

                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        error.toString().replaceFirst('Exception: ', ''),
                      ),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
              child: const Text(
                'Reject',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }

  // EVENT DETAILS

  void _showEventDetails(Map<String, dynamic> event) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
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

                  Text(
                    event['title'],
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Organized by ${event['organizer']}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 22),

                  _buildDetailRow(
                    Icons.category_rounded,
                    'Category',
                    event['category'],
                  ),

                  _buildDetailRow(
                    Icons.calendar_month_rounded,
                    'Date',
                    event['date'],
                  ),

                  _buildDetailRow(
                    Icons.access_time_rounded,
                    'Time',
                    event['time'],
                  ),

                  _buildDetailRow(
                    Icons.location_on_rounded,
                    'Location',
                    event['location'],
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Event Description',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 9),

                  Text(
                    event['description'],
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.7,
                    ),
                  ),

                  const SizedBox(height: 25),

                  if (event['status'] == 'Pending')
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _rejectEvent(event);
                            },
                            child: const Text(
                              'Reject',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _approveEvent(event);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.success,
                            ),
                            child: const Text(
                              'Approve',
                              style: TextStyle(color: Colors.white),
                            ),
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

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 18),

          const SizedBox(width: 12),

          Text(
            '$label: ',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),

          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
