String _toBeijingTime(String? utcTime) {
  if (utcTime == null || utcTime.isEmpty) return '';
  try {
    final dt = DateTime.parse(utcTime);
    final bj = dt.add(const Duration(hours: 8));
    return '${bj.year}-${_p(bj.month)}-${_p(bj.day)} '
        '${_p(bj.hour)}:${_p(bj.minute)}:${_p(bj.second)}';
  } catch (_) {
    return utcTime;
  }
}

String _p(int n) => n.toString().padLeft(2, '0');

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
    String? lastLocationAt,
  }) : lastLocationAt = _toBeijingTime(lastLocationAt);

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id'],
      phone: json['phone'],
      uniqueName: json['unique_name'] ?? '',
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
      lastLocationAt: json['last_location_at'] as String?,
    );
  }
}
