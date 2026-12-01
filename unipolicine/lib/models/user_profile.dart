class UserProfile {
  final String fullName;
  final int points;

  const UserProfile({this.fullName = '', this.points = 0});

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        fullName: (j['full_name'] ?? '') as String,
        points: (j['points'] ?? 0) as int,
      );
}
