import 'package:campusly/models/discussion_model.dart';
import 'package:flutter/material.dart';

import '../../../../config/app_colors.dart';

class DiscussionCard extends StatefulWidget {
  final DiscussionModel discussion;

  const DiscussionCard({
    super.key,
    required this.discussion,
  });

  @override
  State<DiscussionCard> createState() => _DiscussionCardState();
}

class _DiscussionCardState extends State<DiscussionCard> {
  bool _voted = false;

  IconData _getIcon() {
    switch (widget.discussion.type) {
      case DiscussionType.poll:
        return Icons.poll_rounded;

      case DiscussionType.reminder:
        return Icons.notifications_active_rounded;

      case DiscussionType.classDiscussion:
        return Icons.school_rounded;

      case DiscussionType.groupDiscussion:
        return Icons.groups_rounded;

      case DiscussionType.discussion:
        return Icons.forum_rounded;
    }
  }

  Color _getIconColor() {
    switch (widget.discussion.type) {
      case DiscussionType.poll:
        return AppColors.secondary;

      case DiscussionType.reminder:
        return Colors.orangeAccent;

      case DiscussionType.classDiscussion:
        return Colors.blueAccent;

      case DiscussionType.groupDiscussion:
        return Colors.purpleAccent;

      case DiscussionType.discussion:
        return AppColors.primary;
    }
  }

  String _getTypeLabel() {
    switch (widget.discussion.type) {
      case DiscussionType.poll:
        return 'POLL';

      case DiscussionType.reminder:
        return 'REMINDER';

      case DiscussionType.classDiscussion:
        return 'CLASS';

      case DiscussionType.groupDiscussion:
        return 'GROUP';

      case DiscussionType.discussion:
        return 'DISCUSSION';
    }
  }

  @override
  Widget build(BuildContext context) {
    final discussion = widget.discussion;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AUTHOR
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  discussion.authorInitials,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      discussion.author,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      discussion.timeAgo,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _getIconColor().withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      _getIcon(),
                      size: 12,
                      color: _getIconColor(),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _getTypeLabel(),
                      style: TextStyle(
                        color: _getIconColor(),
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          // TITLE
          Text(
            discussion.title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w900,
              height: 1.3,
            ),
          ),

          const SizedBox(height: 7),

          // MESSAGE
          Text(
            discussion.message,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              height: 1.5,
            ),
          ),

          // GROUP
          if (discussion.groupName != null) ...[
            const SizedBox(height: 12),
            _infoChip(
              Icons.groups_rounded,
              discussion.groupName!,
            ),
          ],

          // REMINDER
          if (discussion.type == DiscussionType.reminder) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orangeAccent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.orangeAccent.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.event_rounded,
                    color: Colors.orangeAccent,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${discussion.reminderDate} • ${discussion.reminderTime}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // POLL
          if (discussion.type == DiscussionType.poll) ...[
            const SizedBox(height: 16),

            ...discussion.pollOptions.map(
                  (option) => _buildPollOption(option),
            ),
          ],

          const SizedBox(height: 15),

          // BOTTOM ACTIONS
          Row(
            children: [
              const Icon(
                Icons.chat_bubble_outline_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),

              const SizedBox(width: 6),

              Text(
                '${discussion.replies} replies',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const Spacer(),

              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Replies will be available soon.'),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 19,
                  color: AppColors.textSecondary,
                ),
              ),

              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Post saved locally.'),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.bookmark_border_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPollOption(PollOption option) {
    final totalVotes = widget.discussion.pollOptions.fold<int>(
      0,
          (sum, item) => sum + item.votes,
    );

    final percentage = totalVotes == 0
        ? 0
        : ((option.votes / totalVotes) * 100).round();

    return GestureDetector(
      onTap: () {
        if (_voted) return;

        setState(() {
          option.votes++;
          _voted = true;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _voted
              ? AppColors.primary.withValues(alpha: 0.08)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: _voted
                ? AppColors.primary.withValues(alpha: 0.35)
                : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                option.text,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '$percentage%',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: AppColors.secondary,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}