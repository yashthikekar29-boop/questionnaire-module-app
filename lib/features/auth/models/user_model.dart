/// User model for authentication.
/// Represents the logged-in user data stored in session.
class UserModel {
  final String id;
  final String email;
  final String? token; // Optional token

  const UserModel({required this.id, required this.email, this.token});

  /// Create UserModel from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      email: json['email'] as String? ?? '',
      token: json['token'] as String?, // optional token
    );
  }

  /// Convert UserModel to JSON
  Map<String, dynamic> toJson() {
    return {'id': id, 'email': email, 'token': token};
  }
}
