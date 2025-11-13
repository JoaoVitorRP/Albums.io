class User {
  final int id;
  final String name;
  final String pfpLink;

  const User({required this.id, required this.name, required this.pfpLink});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      pfpLink: json['pfpLink'] as String,
    );
  }
}
