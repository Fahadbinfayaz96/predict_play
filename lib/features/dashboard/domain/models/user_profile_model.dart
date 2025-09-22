// lib/features/profile/domain/models/user_profile.dart
class UserProfile {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final double walletBalance;
  final List<String> following;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.walletBalance,
    required this.following,
  });

  factory UserProfile.fromMap(Map<String, dynamic> data, String docId) {
    return UserProfile(
      id: docId,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      avatarUrl: data['avatarUrl'] ?? '',
      walletBalance: (data['walletBalance'] ?? 0).toDouble(),
      following: List<String>.from(data['following'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'avatarUrl': avatarUrl,
      'walletBalance': walletBalance,
      'following': following,
    };
  }
}
