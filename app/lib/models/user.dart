class User {
  final int id;
  final String phone;
  final String uniqueName;

  User({required this.id, required this.phone, required this.uniqueName});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      phone: json['phone'],
      uniqueName: json['unique_name'] ?? '',
    );
  }
}
