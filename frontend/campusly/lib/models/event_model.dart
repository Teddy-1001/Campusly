class EventModel {
  final int id;
  final String title;
  final String description;
  final String category;
  final String? posterUrl;
  final DateTime eventDate;
  final String venue;
  final String organizerName;
  final String? organizerContact;
  final String? registrationLink;
  final double entryFee;
  final String university;
  final String status;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.posterUrl,
    required this.eventDate,
    required this.venue,
    required this.organizerName,
    this.organizerContact,
    this.registrationLink,
    required this.entryFee,
    required this.university,
    required this.status,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      category: json['category'],
      posterUrl: json['poster_url'],
      eventDate: DateTime.parse(json['event_date']),
      venue: json['venue'],
      organizerName: json['organizer_name'],
      organizerContact: json['organizer_contact'],
      registrationLink: json['registration_link'],
      entryFee: double.tryParse(json['entry_fee'].toString()) ?? 0,
      university: json['university'],
      status: json['status'],
    );
  }
}
