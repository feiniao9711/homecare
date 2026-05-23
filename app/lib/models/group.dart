class Group {
  final String id;
  final String name;
  final String? createdAt;
  final String? joinedAt;

  Group({required this.id, required this.name, this.createdAt, this.joinedAt});

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'],
      name: json['name'],
      createdAt: json['created_at'],
      joinedAt: json['joined_at'],
    );
  }
}
