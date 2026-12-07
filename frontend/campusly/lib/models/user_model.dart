class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String university;
  final String course;
  final String yearOfStudy;
  final String role;
  final bool isVerified;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.university,
    required this.course,
    required this.yearOfStudy,
    required this.role,
    required this.isVerified,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      fullName: json['full_name'],
      email: json['email'],
      university: json['university'],
      course: json['course'],
      yearOfStudy: json['year_of_study'],
      role: json['role'],
      isVerified: json['is_verified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'university': university,
      'course': course,
      'year_of_study': yearOfStudy,
      'role': role,
      'is_verified': isVerified,
    };
  }
}