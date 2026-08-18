import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geofield/features/sync/domain/sync_task.dart';

class SyncRepository {
  static const String _syncQueueKey = 'sync_queue';

  Future<void> savePendingTask(SyncTask task) async {
    final prefs = await SharedPreferences.getInstance();
    final tasks = await getPendingTasks();
    tasks.add(task);
    
    final List<String> encodedTasks = tasks.map((t) => t.toJson()).toList();
    await prefs.setStringList(_syncQueueKey, encodedTasks);
  }

  Future<List<SyncTask>> getPendingTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? encodedTasks = prefs.getStringList(_syncQueueKey);
    
    if (encodedTasks == null) {
      return [];
    }
    
    return encodedTasks.map((e) => SyncTask.fromJson(e)).toList();
  }

  Future<void> removeTask(String taskId) async {
    final prefs = await SharedPreferences.getInstance();
    final tasks = await getPendingTasks();
    tasks.removeWhere((t) => t.id == taskId);
    
    final List<String> encodedTasks = tasks.map((t) => t.toJson()).toList();
    await prefs.setStringList(_syncQueueKey, encodedTasks);
  }
}

final syncRepositoryProvider = Provider<SyncRepository>((ref) {
  return SyncRepository();
});
