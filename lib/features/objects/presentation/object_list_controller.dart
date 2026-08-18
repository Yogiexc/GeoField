import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geofield/features/objects/domain/geo_object.dart';
import 'package:geofield/features/objects/data/geo_object_repository.dart';

class ObjectListController extends AsyncNotifier<List<GeoObject>> {
  @override
  FutureOr<List<GeoObject>> build() async {
    return _fetchObjects();
  }

  Future<List<GeoObject>> _fetchObjects() async {
    final repository = ref.read(geoObjectRepositoryProvider);
    return repository.getObjects();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchObjects());
  }

  // Simple client-side filtering example
  void filterByStatus(String status) async {
    state = const AsyncValue.loading();
    try {
      final allObjects = await _fetchObjects();
      if (status.isEmpty || status == 'All') {
        state = AsyncValue.data(allObjects);
      } else {
        final filtered = allObjects.where((obj) => obj.status == status).toList();
        state = AsyncValue.data(filtered);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final objectListControllerProvider = AsyncNotifierProvider<ObjectListController, List<GeoObject>>(() {
  return ObjectListController();
});

class SelectedObjectIdController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) {
    state = id;
  }
}

final selectedObjectIdProvider = NotifierProvider<SelectedObjectIdController, String?>(() {
  return SelectedObjectIdController();
});
