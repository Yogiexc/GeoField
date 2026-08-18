import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geofield/core/network/connectivity_service.dart';
import 'package:geofield/features/sync/data/sync_repository.dart';
import 'package:geofield/features/evidence/data/evidence_repository.dart';
import 'package:geofield/features/evidence/domain/evidence.dart';
import 'package:geofield/features/sync/domain/sync_task.dart';

class SyncManager extends AsyncNotifier<int> {
  @override
  FutureOr<int> build() async {
    // Listen to network changes
    ref.listen<AsyncValue<bool>>(isOnlineProvider, (previous, next) {
      if (next.value == true) {
        _processQueue();
      }
    });

    return _getPendingCount();
  }

  Future<int> _getPendingCount() async {
    final tasks = await ref.read(syncRepositoryProvider).getPendingTasks();
    return tasks.length;
  }

  Future<void> queueTask(SyncTask task) async {
    await ref.read(syncRepositoryProvider).savePendingTask(task);
    state = AsyncValue.data(await _getPendingCount());
    
    // Try to process immediately if online
    final isOnline = await ref.read(connectivityServiceProvider).checkInitialConnection();
    if (isOnline) {
      _processQueue();
    }
  }

  Future<void> _processQueue() async {
    // Prevent concurrent syncs
    if (state.isLoading) return;
    
    final tasks = await ref.read(syncRepositoryProvider).getPendingTasks();
    if (tasks.isEmpty) return;

    state = const AsyncValue.loading();

    int successCount = 0;
    for (final task in tasks) {
      try {
        // Convert SyncTask back to Evidence to simulate upload
        final evidence = Evidence(
          id: task.id,
          objectId: task.objectId,
          imagePath: task.imagePath,
          latitude: task.latitude,
          longitude: task.longitude,
          description: task.description,
          createdAt: task.createdAt,
        );

        await ref.read(evidenceRepositoryProvider).submitEvidence(evidence);
        
        // Remove from queue upon success
        await ref.read(syncRepositoryProvider).removeTask(task.id);
        successCount++;
      } catch (e) {
        // If one fails, we might want to stop or continue depending on logic
        // For now, continue to next
      }
    }

    final remaining = tasks.length - successCount;
    state = AsyncValue.data(remaining);
  }
}

final syncManagerProvider = AsyncNotifierProvider<SyncManager, int>(() {
  return SyncManager();
});
