import 'package:campusly/models/discussion_model.dart';
import 'package:flutter/material.dart';
import '../../../../config/app_colors.dart';


class CreatePostSheet extends StatefulWidget {
  final ValueChanged<DiscussionModel> onPostCreated;

  const CreatePostSheet({
    super.key,
    required this.onPostCreated,
  });

  @override
  State<CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<CreatePostSheet> {
  DiscussionType _type = DiscussionType.discussion;

  final _titleController = TextEditingController();
  final _messageController = TextEditingController();

  final _pollOptionControllers = <TextEditingController>[
    TextEditingController(),
    TextEditingController(),
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();

    for (final controller in _pollOptionControllers) {
      controller.dispose();
    }

    super.dispose();
  }

  String _getTypeName(DiscussionType type) {
    switch (type) {
      case DiscussionType.discussion:
        return 'Discussion';

      case DiscussionType.poll:
        return 'Poll';

      case DiscussionType.reminder:
        return 'Reminder';

      case DiscussionType.classDiscussion:
        return 'Class Discussion';

      case DiscussionType.groupDiscussion:
        return 'Group Discussion';
    }
  }

  IconData _getTypeIcon(DiscussionType type) {
    switch (type) {
      case DiscussionType.discussion:
        return Icons.forum_rounded;

      case DiscussionType.poll:
        return Icons.poll_rounded;

      case DiscussionType.reminder:
        return Icons.notifications_active_rounded;

      case DiscussionType.classDiscussion:
        return Icons.school_rounded;

      case DiscussionType.groupDiscussion:
        return Icons.groups_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 15,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Create a post',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Share something with your campus community.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),

            const SizedBox(height: 20),

            // POST TYPE
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 5,
                separatorBuilder: (_, __) =>
                const SizedBox(width: 10),
                itemBuilder: (_, index) {
                  final type = DiscussionType.values[index];
                  final selected = type == _type;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _type = type;
                      });
                    },
                    child: Container(
                      width: 100,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary.withValues(alpha: 0.12)
                            : AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        children: [
                          Icon(
                            _getTypeIcon(type),
                            color: selected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            size: 22,
                          ),
                          const SizedBox(height: 7),
                          Text(
                            _getTypeName(type),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            _field(
              controller: _titleController,
              label: _type == DiscussionType.poll
                  ? 'Question'
                  : 'Title',
              hint: _type == DiscussionType.poll
                  ? 'Ask your question'
                  : 'Give your post a title',
            ),

            const SizedBox(height: 14),

            if (_type != DiscussionType.poll)
              _field(
                controller: _messageController,
                label: 'Message',
                hint: 'Write something...',
                maxLines: 4,
              ),

            if (_type == DiscussionType.poll)
              _buildPollFields(),

            if (_type == DiscussionType.reminder)
              _buildReminderFields(),

            const SizedBox(height: 20),

            _buildAudienceSelector(),

            const SizedBox(height: 22),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _createPost,
                icon: const Icon(
                  Icons.send_rounded,
                  size: 18,
                ),
                label: const Text(
                  'Publish Post',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPollFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),

        const Text(
          'Poll options',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 10),

        ...List.generate(
          _pollOptionControllers.length,
              (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextField(
                controller: _pollOptionControllers[index],
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 11,
                ),
                decoration: InputDecoration(
                  hintText: 'Option ${index + 1}',
                  hintStyle: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                  prefixIcon: const Icon(
                    Icons.radio_button_off_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  suffixIcon: index >= 2
                      ? IconButton(
                    onPressed: () {
                      setState(() {
                        _pollOptionControllers[index]
                            .dispose();

                        _pollOptionControllers.removeAt(
                          index,
                        );
                      });
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: AppColors.textSecondary,
                    ),
                  )
                      : null,
                  filled: true,
                  fillColor: AppColors.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(
                      color: AppColors.border,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(
                      color: AppColors.border,
                    ),
                  ),
                ),
              ),
            );
          },
        ),

        if (_pollOptionControllers.length < 6)
          TextButton.icon(
            onPressed: () {
              setState(() {
                _pollOptionControllers.add(
                  TextEditingController(),
                );
              });
            },
            icon: const Icon(
              Icons.add_rounded,
              size: 17,
            ),
            label: const Text(
              'Add option',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
            ),
          ),
      ],
    );
  }

  Widget _buildReminderFields() {
    return Column(
      children: [
        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: _field(
                controller: TextEditingController(
                  text: '26 Nov 2026',
                ),
                label: 'Date',
                hint: 'Reminder date',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _field(
                controller: TextEditingController(
                  text: '10:00 AM',
                ),
                label: 'Time',
                hint: 'Reminder time',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAudienceSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Who can see this?',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 8),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
          ),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: 'Everyone',
              isExpanded: true,
              dropdownColor: AppColors.card,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
              items: [
                DropdownMenuItem(
                  value: 'Everyone',
                  child: Text('Everyone'),
                ),
                DropdownMenuItem(
                  value: 'My University',
                  child: Text('My University'),
                ),
                DropdownMenuItem(
                  value: 'My Class',
                  child: Text('My Class'),
                ),
                DropdownMenuItem(
                  value: 'My Course',
                  child: Text('My Course'),
                ),
                DropdownMenuItem(
                  value: 'My Group',
                  child: Text('My Group'),
                ),
              ],
              onChanged: null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 8),

        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 11,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
            filled: true,
            fillColor: AppColors.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _createPost() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a title.'),
        ),
      );
      return;
    }

    if (_type != DiscussionType.poll &&
        _messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a message.'),
        ),
      );
      return;
    }

    List<PollOption> options = [];

    if (_type == DiscussionType.poll) {
      options = _pollOptionControllers
          .where((controller) => controller.text.trim().isNotEmpty)
          .map(
            (controller) => PollOption(
          text: controller.text.trim(),
        ),
      )
          .toList();

      if (options.length < 2) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('A poll needs at least 2 options.'),
          ),
        );
        return;
      }
    }

    final post = DiscussionModel(
      id: DateTime.now().millisecondsSinceEpoch,
      type: _type,
      title: _titleController.text.trim(),
      message: _type == DiscussionType.poll
          ? 'Vote and share your opinion.'
          : _messageController.text.trim(),
      author: 'You',
      authorInitials: 'YO',
      timeAgo: 'Just now',
      audience: DiscussionAudience.everyone,
      pollOptions: options,
      replies: 0,
    );

    widget.onPostCreated(post);

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Your post has been published.'),
      ),
    );
  }
}