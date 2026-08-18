class GeoObject {
  final String id;
  final String name;
  final String type;
  final String status;
  final double latitude;
  final double longitude;
  final String description;
  final String region;
  final DateTime updatedAt;

  const GeoObject({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.description,
    required this.region,
    required this.updatedAt,
  });
}
