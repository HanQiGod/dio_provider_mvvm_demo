class User {
  const User({required this.id, required this.name, required this.avatar});

  final String id;
  final String name;
  final String avatar;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      avatar: json['avatar'] as String? ?? '',
    );
  }
}
