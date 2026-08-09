// Model class for User data
class User {
  final String id;
  final String name;
  final String email;
  final String? token; // JWT token for authentication

  User({
    required this.id,
    required this.name,
    required this.email,
    this.token,
  });

  // Factory constructor: Creates User from JSON (API response)
  // Example JSON: {"id": "123", "name": "Hamza", "email": "hamza@email.com"}
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      token: json['token'],
    );
  }

  // Convert User to JSON (for sending to API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'token': token,
    };
  }
}