import 'package:campusly/models/discussion_model.dart';

final List<DiscussionModel> sampleDiscussions = [
  DiscussionModel(
    id: 1,
    type: DiscussionType.discussion,
    title: 'What do you think about the new semester timetable?',
    message:
    'Has everyone checked the new timetable? Some of the classes seem to overlap.',
    author: 'Brian Mutua',
    authorInitials: 'BM',
    timeAgo: '12 min ago',
    audience: DiscussionAudience.everyone,
    replies: 8,
  ),

  DiscussionModel(
    id: 2,
    type: DiscussionType.poll,
    title: 'Where should we have our next class meetup?',
    message: 'Vote for your preferred location.',
    author: 'Faith Njeri',
    authorInitials: 'FN',
    timeAgo: '35 min ago',
    audience: DiscussionAudience.classGroup,
    pollOptions: [
      PollOption(text: 'Student Centre', votes: 12),
      PollOption(text: 'Library', votes: 8),
      PollOption(text: 'Main Auditorium', votes: 5),
      PollOption(text: 'Cafeteria', votes: 7),
    ],
    replies: 4,
  ),

  DiscussionModel(
    id: 3,
    type: DiscussionType.reminder,
    title: 'Assignment submission reminder',
    message:
    'Remember to submit the Data Structures assignment before the deadline.',
    author: 'Class Representative',
    authorInitials: 'CR',
    timeAgo: '1 hr ago',
    audience: DiscussionAudience.classGroup,
    reminderDate: '26 Nov 2026',
    reminderTime: '11:59 PM',
    replies: 3,
  ),

  DiscussionModel(
    id: 4,
    type: DiscussionType.classDiscussion,
    title: 'Data Structures revision',
    message:
    'Anyone interested in forming a small revision group before the CAT?',
    author: 'Alex Mwangi',
    authorInitials: 'AM',
    timeAgo: '2 hrs ago',
    audience: DiscussionAudience.course,
    replies: 14,
  ),

  DiscussionModel(
    id: 5,
    type: DiscussionType.groupDiscussion,
    title: 'Flutter project ideas',
    message:
    'Let us share ideas for our mobile application project.',
    author: 'Mary Wanjiku',
    authorInitials: 'MW',
    timeAgo: '3 hrs ago',
    audience: DiscussionAudience.group,
    groupName: 'Flutter Developers',
    replies: 21,
  ),
];