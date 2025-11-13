class Album {
  final int id;
  final int userId;
  final String title;
  final String coverLink;

  const Album({
    required this.id,
    required this.userId,
    required this.title,
    required this.coverLink,
  });

  factory Album.fromJson(Map<String, dynamic> json) {
    return Album(
      id: json['id'] as int,
      userId: json['userId'] as int,
      title: json['title'] as String,
      coverLink: json['coverLink'] as String,
    );
  }
}
