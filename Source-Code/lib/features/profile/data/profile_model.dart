class ProfileModel {
  const ProfileModel({
    required this.name,
    required this.email,
    this.phone,
  });

  final String name;
  final String email;
  final String? phone;
}
