class LocationPoint {
  final double latitude;
  final double longitude;
  final String? recordedAt;

  LocationPoint({required this.latitude, required this.longitude, this.recordedAt});

  factory LocationPoint.fromJson(Map<String, dynamic> json) {
    return LocationPoint(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      recordedAt: json['recorded_at'],
    );
  }
}
