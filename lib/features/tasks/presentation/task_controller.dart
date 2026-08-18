import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geofield/features/tasks/domain/field_task.dart';
import 'package:geofield/features/tasks/data/task_repository.dart';

class TaskListController extends AsyncNotifier<List<FieldTask>> {
  @override
  FutureOr<List<FieldTask>> build() async {
    return _fetchTasks();
  }

  Future<List<FieldTask>> _fetchTasks() async {
    final repository = ref.read(taskRepositoryProvider);
    return repository.getTasks();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchTasks());
  }

  Future<void> updateTaskStatus(String id, String status) async {
    // Optimistic UI update could go here
    final repository = ref.read(taskRepositoryProvider);
    await repository.updateTaskStatus(id, status);
    ref.invalidateSelf(); // Refresh the list from the source
  }
}

final taskListControllerProvider = AsyncNotifierProvider<TaskListController, List<FieldTask>>(() {
  return TaskListController();
});
