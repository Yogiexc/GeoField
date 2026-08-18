class Evidence {
  final String id;
  final String objectId;
  final String imagePath;
  final double latitude;
  final double longitude;
  final String description;
  final DateTime createdAt;

  const Evidence({
    required this.id,
    required this.objectId,
    required this.imagePath,
    required this.latitude,
    required this.longitude,
    required this.description,
    required this.createdAt,
  });
}
