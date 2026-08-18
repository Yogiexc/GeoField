import 'dart:convert';

class SyncTask {
  final String id;
  final String objectId;
  final String imagePath;
  final double latitude;
  final double longitude;
  final String description;
  final DateTime createdAt;

  const SyncTask({
    required this.id,
    required this.objectId,
    required this.imagePath,
    required this.latitude,
    required this.longitude,
    required this.description,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'objectId': objectId,
      'imagePath': imagePath,
      'latitude': latitude,
      'longitude': longitude,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SyncTask.fromMap(Map<String, dynamic> map) {
    return SyncTask(
      id: map['id'],
      objectId: map['objectId'],
      imagePath: map['imagePath'],
      latitude: map['latitude']?.toDouble() ?? 0.0,
      longitude: map['longitude']?.toDouble() ?? 0.0,
      description: map['description'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  String toJson() => json.encode(toMap());

  factory SyncTask.fromJson(String source) => SyncTask.fromMap(json.decode(source));
}
