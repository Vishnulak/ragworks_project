class User {
  final String userId;
  final String name;
  final String email;
  final String role; // 'homeowner' or 'contractor'
  final String? token;

  User({
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['user_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'email': email,
      'role': role,
      'token': token,
    };
  }

  bool get isHomeowner => role == 'homeowner';
  bool get isContractor => role == 'contractor';
}
