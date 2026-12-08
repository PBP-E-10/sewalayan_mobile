class Profile {
  const Profile({
    required this.id,
    required this.username,
    this.bio = '',
    this.location = '',
    this.phoneNumber,
    this.profilePicture,
    this.createdAt,
  });

  final String id;
  final String username;
  final String bio;
  final String location;
  final String? phoneNumber;
  final String? profilePicture;
  final DateTime? createdAt;

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: (json['id'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      bio: (json['bio'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      phoneNumber: json['phone_number']?.toString(),
      profilePicture: json['profile_picture']?.toString(),
      createdAt: DateTime.tryParse('${json['created_at'] ?? ''}'),
    );
  }

    String get initial =>
      username.isNotEmpty ? username[0].toUpperCase() : '?';

    bool get hasProfilePicture =>
      profilePicture != null && profilePicture!.trim().isNotEmpty;
}