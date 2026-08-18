import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geofield/features/tasks/domain/field_task.dart';

class TaskRepository {
  final _client = Supabase.instance.client;

  Future<List<FieldTask>> getTasks() async {
    final response = await _client.from('field_tasks').select();
    
    return (response as List).map((map) {
      return FieldTask(
        id: map['id'],
        title: map['title'],
        description: map['description'] ?? '',
        status: map['status'],
        objectId: map['object_id'],
        scheduledAt: DateTime.parse(map['scheduled_at']),
      );
    }).toList();
  }

  Future<void> updateTaskStatus(String id, String status) async {
    await _client.from('field_tasks').update({'status': status}).eq('id', id);
  }
}

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository();
});
