class UserModel {
  final String id;
  final String email;
  final String? displayName;
  final String? password; 

  const UserModel({
    required this.id,
    required this.email,
    this.displayName,
    this.password,
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String id) {
    return UserModel(
      id: id,
      email: data['email'] ?? '',
      displayName: data['displayName'],
      password: null,
    );
  }

  Map<String, dynamic> toMap() {
    return {'email': email, 'displayName': displayName};
  }
}
