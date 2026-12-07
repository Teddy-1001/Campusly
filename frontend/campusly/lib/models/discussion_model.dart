enum DiscussionType {
  discussion,
  poll,
  reminder,
  classDiscussion,
  groupDiscussion,
}

enum DiscussionAudience {
  everyone,
  university,
  classGroup,
  course,
  group,
}

class PollOption {
  final String text;
  int votes;

  PollOption({
    required this.text,
    this.votes = 0,
});
}

class DiscussionModel {
  final int id;
  final DiscussionType type;

  final String title;
  final String message;

  final String author;
  final String authorInitials;

  final String timeAgo;

  final DiscussionAudience audience;

  final String? reminderDate;
  final String? reminderTime;

  final String? groupName;

  final List<PollOption> pollOptions;

  int replies;

  DiscussionModel({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.author,
    required this.authorInitials,
    required this.timeAgo,
    required this.audience,
    this.reminderDate,
    this.reminderTime,
    this.groupName,
    this.pollOptions = const [],
    this.replies = 0,
  });
}
