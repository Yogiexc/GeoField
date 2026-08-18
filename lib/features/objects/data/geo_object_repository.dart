import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geofield/features/objects/domain/geo_object.dart';

class GeoObjectRepository {
  final _client = Supabase.instance.client;

  Future<List<GeoObject>> getObjects() async {
    final response = await _client.from('geo_objects').select();
    
    return (response as List).map((map) {
      return GeoObject(
        id: map['id'],
        name: map['name'],
        type: map['type'],
        status: map['status'],
        latitude: map['latitude']?.toDouble() ?? 0.0,
        longitude: map['longitude']?.toDouble() ?? 0.0,
        description: map['description'] ?? '',
        region: map['region'] ?? '',
        updatedAt: DateTime.parse(map['updated_at']),
      );
    }).toList();
  }

  Future<GeoObject?> getObjectById(String id) async {
    try {
      final response = await _client.from('geo_objects').select().eq('id', id).single();
      final map = response;
      return GeoObject(
        id: map['id'],
        name: map['name'],
        type: map['type'],
        status: map['status'],
        latitude: map['latitude']?.toDouble() ?? 0.0,
        longitude: map['longitude']?.toDouble() ?? 0.0,
        description: map['description'] ?? '',
        region: map['region'] ?? '',
        updatedAt: DateTime.parse(map['updated_at']),
      );
    } catch (e) {
      return null;
    }
  }
}

final geoObjectRepositoryProvider = Provider<GeoObjectRepository>((ref) {
  return GeoObjectRepository();
});
