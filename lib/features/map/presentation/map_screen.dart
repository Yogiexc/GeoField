import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geofield/core/theme/app_theme.dart';
import 'package:geofield/features/map/presentation/map_controller.dart';
import 'package:geofield/features/map/data/location_service.dart';
import 'package:geofield/features/objects/presentation/object_list_controller.dart';
import 'package:geofield/features/objects/presentation/widgets/object_summary_card.dart';
import 'package:geofield/features/sync/presentation/widgets/sync_indicator.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _handleMyLocation() async {
    final notifier = ref.read(mapControllerProvider.notifier);
    notifier.setLoadingLocation(true);

    try {
      final locationService = ref.read(locationServiceProvider);
      final position = await locationService.getCurrentLocation();
      if (position != null) {
        final newLatLng = LatLng(position.latitude, position.longitude);
        notifier.updateLocation(newLatLng);
        _mapController.move(newLatLng, 15.0);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppTheme.errorColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      notifier.setLoadingLocation(false);
    }
  }

  void _zoomIn() {
    final currentZoom = _mapController.camera.zoom;
    _mapController.move(_mapController.camera.center, currentZoom + 1);
  }

  void _zoomOut() {
    final currentZoom = _mapController.camera.zoom;
    _mapController.move(_mapController.camera.center, currentZoom - 1);
  }

  void _showObjectSummary(BuildContext context, WidgetRef ref, String objectId) {
    ref.read(selectedObjectIdProvider.notifier).select(objectId);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final objectsAsync = ref.watch(objectListControllerProvider);
            return objectsAsync.when(
              data: (objects) {
                final selectedId = ref.watch(selectedObjectIdProvider);
                if (selectedId == null) return const SizedBox.shrink();
                
                final obj = objects.firstWhere((e) => e.id == selectedId);
                return ObjectSummaryCard(
                  geoObject: obj,
                  onClose: () {
                    Navigator.of(context).pop();
                    ref.read(selectedObjectIdProvider.notifier).select(null);
                  },
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (e, st) => const SizedBox.shrink(),
            );
          },
        );
      },
    ).whenComplete(() {
      ref.read(selectedObjectIdProvider.notifier).select(null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final mapState = ref.watch(mapControllerProvider);
    final objectsAsync = ref.watch(objectListControllerProvider);
    final selectedObjectId = ref.watch(selectedObjectIdProvider);

    return Scaffold(
      body: Stack(
        children: [
          // The actual Map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: mapState.currentCenter,
              initialZoom: mapState.zoom,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.geofield',
              ),
              
              // GeoObjects Markers
              if (objectsAsync.hasValue)
                MarkerLayer(
                  markers: objectsAsync.value!.map((obj) {
                    final isSelected = obj.id == selectedObjectId;
                    return Marker(
                      point: LatLng(obj.latitude, obj.longitude),
                      width: 50,
                      height: 50,
                      child: GestureDetector(
                        onTap: () => _showObjectSummary(context, ref, obj.id),
                        child: Icon(
                          Icons.location_on,
                          color: isSelected ? AppTheme.accentColor : AppTheme.errorColor,
                          size: isSelected ? 50 : 40,
                        ),
                      ),
                    );
                  }).toList(),
                ),

              // User Location Marker
              if (mapState.userLocation != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: mapState.userLocation!,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.my_location,
                        color: AppTheme.accentColor,
                        size: 30,
                      ),
                    ),
                  ],
                ),
            ],
          ),

          // Top Search Bar
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            right: 16,
            child: Row(
              children: [
                const Expanded(child: _MapSearchBar()),
                const SizedBox(width: 8),
                const SyncIndicator(),
              ],
            ),
          ),

          // Right side controls
          Positioned(
            right: 16,
            bottom: MediaQuery.of(context).padding.bottom + 100, // Above bottom nav
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MapControlButton(
                  icon: Icons.layers_outlined,
                  onPressed: () {
                    // TODO: Open layer selector
                  },
                ),
                const SizedBox(height: 8),
                _MapControlButton(
                  icon: Icons.add,
                  onPressed: _zoomIn,
                ),
                const SizedBox(height: 8),
                _MapControlButton(
                  icon: Icons.remove,
                  onPressed: _zoomOut,
                ),
                const SizedBox(height: 8),
                _MapControlButton(
                  icon: mapState.isLoadingLocation
                      ? Icons.hourglass_empty
                      : Icons.my_location,
                  onPressed: mapState.isLoadingLocation ? null : _handleMyLocation,
                  color: mapState.userLocation != null ? AppTheme.primaryColor : AppTheme.textPrimaryColor,
                ),
              ],
            ),
          ),
          
          // Navigation handled by ShellRoute now
        ],
      ),
    );
  }
}

class _MapSearchBar extends StatelessWidget {
  const _MapSearchBar();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppTheme.textSecondaryColor),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Cari lokasi...',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  fillColor: Colors.transparent,
                  filled: true,
                ),
                onSubmitted: (value) {
                  // TODO: implement search
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.tune, color: AppTheme.textSecondaryColor),
              onPressed: () {
                // TODO: implement filter
              },
            )
          ],
        ),
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;

  const _MapControlButton({
    required this.icon,
    this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: color ?? AppTheme.textPrimaryColor),
        onPressed: onPressed,
      ),
    );
  }
}


