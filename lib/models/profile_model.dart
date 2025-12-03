class ProfileModel {
  final int id;
  final String name;
  final String email;
  final String? profilePic;

  ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    this.profilePic,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      profilePic: json['profilePic'],
    );
  }
}
