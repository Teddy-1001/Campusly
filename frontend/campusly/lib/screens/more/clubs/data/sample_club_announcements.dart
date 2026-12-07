import 'package:campusly/models/club_announcement_model.dart';

final Map<int, List<ClubAnnouncement>> sampleClubAnnouncements = {
  1: [
    ClubAnnouncement(
      title: 'Flutter Development Workshop',
      message:
      'Join us this Wednesday for a hands-on Flutter workshop. Bring your laptop and get ready to build your first mobile application.',
      date: 'Today',
      category: 'Workshop',
    ),
    ClubAnnouncement(
      title: 'Weekly Club Meeting',
      message:
      'Our weekly meeting will take place at the Computer Lab. We will discuss upcoming projects and activities.',
      date: 'Yesterday',
      category: 'Meeting',
    ),
    ClubAnnouncement(
      title: 'New Members Welcome',
      message:
      'We welcome all students interested in technology and software development to join our community.',
      date: '20 Nov 2026',
      category: 'General',
    ),
  ],

  2: [
    ClubAnnouncement(
      title: 'Friday Fellowship',
      message:
      'Join us for our weekly fellowship at the Main Auditorium. Everyone is welcome.',
      date: 'Today',
      category: 'Fellowship',
    ),
    ClubAnnouncement(
      title: 'Community Outreach',
      message:
      'We are organizing a community outreach activity. More details will be shared during our next meeting.',
      date: '22 Nov 2026',
      category: 'Activity',
    ),
  ],

  3: [
    ClubAnnouncement(
      title: 'Photography Challenge',
      message:
      'Showcase your creativity in our upcoming campus photography challenge.',
      date: 'Yesterday',
      category: 'Competition',
    ),
  ],
};