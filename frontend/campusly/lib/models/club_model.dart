class ClubModel {
  final int id;
  final String name;
  final String category;
  final String description;
  final String fullDescription;
  final String initials;
  final String president;
  final int members;
  final String meetingDay;
  final String meetingVenue;
  final String email;
  final bool isVerified;

  ClubModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.fullDescription,
    required this.initials,
    required this.president,
    required this.members,
    required this.meetingDay,
    required this.meetingVenue,
    required this.email,
    this.isVerified = false,
});
}