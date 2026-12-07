import 'package:campusly/screens/more/clubs/data/sample_club_announcements.dart';
import 'package:flutter/material.dart';

import 'package:campusly/config/app_colors.dart';

import 'package:campusly/models/club_model.dart';

class ClubDetailsScreen extends StatefulWidget {
  final ClubModel club;
  final bool initiallyJoined;
  final ValueChanged<bool>? onMembershipChanged;

  const ClubDetailsScreen({
    super.key,
    required this.club,
    this.initiallyJoined = false,
    this.onMembershipChanged,
  });

  @override
  State<ClubDetailsScreen> createState() => _ClubDetailsScreenState();
}

class _ClubDetailsScreenState extends State<ClubDetailsScreen> {
  late bool _isJoined;

  @override
  void initState() {
    super.initState();
    _isJoined = widget.initiallyJoined;
  }

  void _toggleMembership() {
    setState(() {
      _isJoined = !_isJoined;
    });

    widget.onMembershipChanged?.call(_isJoined);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isJoined
              ? 'You joined ${widget.club.name}!'
              : 'You left ${widget.club.name}.',
        ),
        backgroundColor: AppColors.surface,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final club = widget.club;

    final memberCount = club.members + (_isJoined ? 1 : 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
            pinned: true,
            title: const Text(
              'Club Details',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // CLUB HEADER
                _buildClubHeader(club),

                const SizedBox(height: 25),

                // MEMBERSHIP STATISTICS
                _buildStatistics(memberCount),

                const SizedBox(height: 30),

                // ABOUT
                _buildSectionTitle('About this club'),

                const SizedBox(height: 12),

                Text(
                  club.fullDescription,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.8,
                  ),
                ),

                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionTitle('Latest announcements'),
                    Text(
                      '${(sampleClubAnnouncements[widget.club.id] ?? []).length} updates',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                _buildAnnouncements(),

                const SizedBox(height: 30),

                // CLUB OBJECTIVES
                _buildSectionTitle('What you can expect'),

                const SizedBox(height: 15),

                _buildObjective(
                  Icons.people_alt_rounded,
                  'Meet new people',
                  'Connect with students who share your interests.',
                ),

                _buildObjective(
                  Icons.lightbulb_rounded,
                  'Develop new skills',
                  'Learn through activities, workshops and projects.',
                ),

                _buildObjective(
                  Icons.emoji_events_rounded,
                  'Explore opportunities',
                  'Participate in events and campus activities.',
                ),

                const SizedBox(height: 30),

                // CLUB INFORMATION
                _buildSectionTitle('Club information'),

                const SizedBox(height: 15),

                _buildInfoTile(
                  Icons.person_outline_rounded,
                  'Club President',
                  club.president,
                ),

                _buildInfoTile(
                  Icons.calendar_month_rounded,
                  'Meeting Schedule',
                  club.meetingDay,
                ),

                _buildInfoTile(
                  Icons.location_on_outlined,
                  'Meeting Venue',
                  club.meetingVenue,
                ),

                _buildInfoTile(
                  Icons.email_outlined,
                  'Contact Email',
                  club.email,
                ),

                const SizedBox(height: 30),

                // MEMBERSHIP BUTTON
                SizedBox(
                  height: 55,
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _toggleMembership,
                    icon: Icon(
                      _isJoined
                          ? Icons.check_circle_rounded
                          : Icons.group_add_rounded,
                    ),
                    label: Text(
                      _isJoined ? 'Joined Club' : 'Join Club',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isJoined
                          ? AppColors.surface
                          : AppColors.primary,
                      foregroundColor: _isJoined
                          ? AppColors.secondary
                          : Colors.white,
                      elevation: 0,
                      side: _isJoined
                          ? const BorderSide(color: AppColors.primary)
                          : BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 13),

                Center(
                  child: Text(
                    _isJoined
                        ? 'You are a member of this community.'
                        : 'Join this community and connect with its members.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // CLUB HEADER
  Widget _buildClubHeader(ClubModel club) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            height: 85,
            width: 85,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Center(
              child: Text(
                club.initials,
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),

          const SizedBox(height: 17),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  club.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),

              if (club.isVerified) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.verified_rounded,
                  color: AppColors.primary,
                  size: 19,
                ),
              ],
            ],
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              club.category,
              style: const TextStyle(
                color: AppColors.secondary,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          const SizedBox(height: 13),

          Text(
            club.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // STATISTICS
  Widget _buildStatistics(int members) {
    return Row(
      children: [
        Expanded(child: _statCard(Icons.groups_rounded, '$members', 'Members')),

        const SizedBox(width: 12),

        Expanded(
          child: _statCard(
            Icons.verified_rounded,
            widget.club.isVerified ? 'Verified' : 'Community',
            'Status',
          ),
        ),
      ],
    );
  }

  Widget _statCard(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 17),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 21),

          const SizedBox(height: 9),

          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // SECTION TITLE
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 17,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  // OBJECTIVE
  Widget _buildObjective(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: AppColors.secondary, size: 20),
          ),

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
                  description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // INFORMATION TILE
  Widget _buildInfoTile(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getAnnouncementIcon(String category) {
    switch (category.toLowerCase()) {
      case 'workshop':
        return Icons.code_rounded;
      case 'meeting':
        return Icons.groups_rounded;
      case 'competition':
        return Icons.emoji_events_rounded;
      case 'fellowship':
        return Icons.favorite_rounded;
      case 'activity':
        return Icons.event_rounded;
      default:
        return Icons.campaign_rounded;
    }
  }

  Widget _buildAnnouncements() {
    final announcements = sampleClubAnnouncements[widget.club.id] ?? [];
    if (announcements.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.campaign_outlined,
              color: AppColors.textSecondary,
              size: 30,
            ),
            SizedBox(height: 10),
            Text(
              'No announcements yet',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Club updates will appear here.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ],
        ),
      );
    }

    return Column(
      children: announcements.map((announcement) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 36,
                    width: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      // Icons.campaign_rounded,
                      _getAnnouncementIcon(announcement.category),
                      color: AppColors.secondary,
                      size: 19,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      announcement.title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      announcement.category,
                      style: const TextStyle(
                        color: AppColors.secondary,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 13),

              Text(
                announcement.message,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  height: 1.7,
                ),
              ),

              const SizedBox(height: 13),

              Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    color: AppColors.textSecondary,
                    size: 13,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    announcement.date,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
