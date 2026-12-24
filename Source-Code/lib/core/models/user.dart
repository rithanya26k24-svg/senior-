class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.role = UserRole.seniorCitizen,
  });

  final String id;
  final String name;
  final String email;
  final String? phone;
  final UserRole role;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role.name,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      role: UserRole.values.firstWhere(
        (UserRole value) => value.name == json['role'],
        orElse: () => UserRole.seniorCitizen,
      ),
    );
  }
}

enum UserRole {
  seniorCitizen,
  organizer,
}
