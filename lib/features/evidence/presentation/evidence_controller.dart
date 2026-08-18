import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geofield/features/evidence/domain/evidence.dart';
import 'package:geofield/features/evidence/data/evidence_repository.dart';
import 'package:uuid/uuid.dart';
import 'package:geofield/core/network/connectivity_service.dart';
import 'package:geofield/features/sync/domain/sync_task.dart';
import 'package:geofield/features/sync/presentation/sync_manager.dart';

class EvidenceController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    // Initial state is just empty data since we only use this for submission state
    return null;
  }

  Future<void> submitEvidence({
    required String objectId,
    required String imagePath,
    required double latitude,
    required double longitude,
    required String description,
  }) async {
    state = const AsyncValue.loading();
    
    state = await AsyncValue.guard(() async {
      final isOnline = await ref.read(connectivityServiceProvider).checkInitialConnection();
      
      if (isOnline) {
        final repository = ref.read(evidenceRepositoryProvider);
        
        final evidence = Evidence(
          id: const Uuid().v4(),
          objectId: objectId,
          imagePath: imagePath,
          latitude: latitude,
          longitude: longitude,
          description: description,
          createdAt: DateTime.now(),
        );

        await repository.submitEvidence(evidence);
      } else {
        // Queue it offline
        final task = SyncTask(
          id: const Uuid().v4(),
          objectId: objectId,
          imagePath: imagePath,
          latitude: latitude,
          longitude: longitude,
          description: description,
          createdAt: DateTime.now(),
        );
        
        await ref.read(syncManagerProvider.notifier).queueTask(task);
      }
    });
  }
}

final evidenceControllerProvider = AsyncNotifierProvider<EvidenceController, void>(() {
  return EvidenceController();
});
