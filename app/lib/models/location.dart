String _toBeijingTime(String? utcTime) {
  if (utcTime == null || utcTime.isEmpty) return '';
  try {
    final dt = DateTime.parse(utcTime);
    final beijing = dt.add(const Duration(hours: 8));
    return '${beijing.year}-${_pad(beijing.month)}-${_pad(beijing.day)} '
        '${_pad(beijing.hour)}:${_pad(beijing.minute)}:${_pad(beijing.second)}';
  } catch (_) {
    return utcTime;
  }
}

String _pad(int n) => n.toString().padLeft(2, '0');

class LocationPoint {
  final double latitude;
  final double longitude;
  final String? recordedAt;

  LocationPoint({required this.latitude, required this.longitude, String? recordedAt})
      : recordedAt = _toBeijingTime(recordedAt);

  factory LocationPoint.fromJson(Map<String, dynamic> json) {
    return LocationPoint(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      recordedAt: json['recorded_at'] as String?,
    );
  }
}
