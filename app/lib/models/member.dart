class Member {
  final int id;
  final String phone;
  final String uniqueName;
  final double? latitude;
  final double? longitude;
  final String? lastLocationAt;

  Member({
    required this.id,
    required this.phone,
    required this.uniqueName,
    this.latitude,
    this.longitude,
    this.lastLocationAt,
  });

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id'],
      phone: json['phone'],
      uniqueName: json['unique_name'] ?? '',
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
      lastLocationAt: json['last_location_at'],
    );
  }
}
