import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geofield/features/evidence/domain/evidence.dart';

class EvidenceRepository {
  final _client = Supabase.instance.client;

  Future<void> submitEvidence(Evidence evidence) async {
    await _client.from('evidence').insert({
      'id': evidence.id,
      'object_id': evidence.objectId,
      'image_path': evidence.imagePath,
      'latitude': evidence.latitude,
      'longitude': evidence.longitude,
      'description': evidence.description,
      'created_at': evidence.createdAt.toIso8601String(),
    });
  }

  Future<List<Evidence>> getEvidenceForObject(String objectId) async {
    final response = await _client.from('evidence').select().eq('object_id', objectId);
    return (response as List).map((map) => Evidence(
      id: map['id'],
      objectId: map['object_id'],
      imagePath: map['image_path'],
      latitude: map['latitude']?.toDouble() ?? 0.0,
      longitude: map['longitude']?.toDouble() ?? 0.0,
      description: map['description'] ?? '',
      createdAt: DateTime.parse(map['created_at']),
    )).toList();
  }
}

final evidenceRepositoryProvider = Provider<EvidenceRepository>((ref) {
  return EvidenceRepository();
});
