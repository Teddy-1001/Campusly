import 'package:campusly/models/club_model.dart';

final List<ClubModel> sampleClubs = [
  ClubModel(
    id: 1,
    name: 'Google Developer Groups',
    category: 'Technology',
    description: 'Learn, build and connect with fellow developers.',
    fullDescription:
        'A community for students passionate about technology, '
        'software development, innovation and building solutions. '
        'Members participate in workshops, coding sessions and tech events.',
    initials: 'GDG',
    president: 'Alex Mwangi',
    members: 125,
    meetingDay: 'Every Wednesday',
    meetingVenue: 'Computer Lab',
    email: 'gdg@example.com',
    isVerified: true,
  ),

  ClubModel(
    id: 2,
    name: 'Christian Union',
    category: 'Religious',
    description: 'Faith, fellowship and spiritual growth.',
    fullDescription:
        'A student community focused on fellowship, worship, '
        'Bible study and supporting one another throughout campus life.',
    initials: 'CU',
    president: 'Brian Mutua',
    members: 210,
    meetingDay: 'Every Friday',
    meetingVenue: 'Main Auditorium',
    email: 'cu@example.com',
    isVerified: true,
  ),

  ClubModel(
    id: 3,
    name: 'Photography Club',
    category: 'Arts',
    description: 'Capture moments and develop creative skills.',
    fullDescription:
        'A community for photography enthusiasts interested in '
        'visual storytelling, photo walks, editing and creative projects.',
    initials: 'PC',
    president: 'Mary Wanjiku',
    members: 68,
    meetingDay: 'Every Saturday',
    meetingVenue: 'Student Centre',
    email: 'photography@example.com',
  ),

  ClubModel(
    id: 4,
    name: 'Environmental Club',
    category: 'Environment',
    description: 'Creating a cleaner and greener campus.',
    fullDescription:
        'Students working together to promote environmental awareness, '
        'tree planting, recycling and sustainable campus practices.',
    initials: 'EC',
    president: 'David Kimani',
    members: 94,
    meetingDay: 'Every Thursday',
    meetingVenue: 'Science Block',
    email: 'environment@example.com',
  ),

  ClubModel(
    id: 5,
    name: 'Debate Society',
    category: 'Academic',
    description: 'Speak confidently, think critically and lead.',
    fullDescription:
        'A platform for students to develop public speaking, '
        'critical thinking, research and debating skills.',
    initials: 'DS',
    president: 'Faith Njeri',
    members: 82,
    meetingDay: 'Every Tuesday',
    meetingVenue: 'Lecture Hall 2',
    email: 'debate@example.com',
  ),

  ClubModel(
    id: 6,
    name: 'Music and Drama Club',
    category: 'Arts',
    description: 'Express yourself through music and performance.',
    fullDescription:
        'A creative community for musicians, actors, dancers and '
        'students interested in performing arts.',
    initials: 'MDC',
    president: 'Peter Otieno',
    members: 73,
    meetingDay: 'Every Monday',
    meetingVenue: 'Arts Centre',
    email: 'music@example.com',
  ),
];
