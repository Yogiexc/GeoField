import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geofield/features/map/domain/map_layer.dart';
import 'package:latlong2/latlong.dart';

class MapState {
  final LatLng currentCenter;
  final double zoom;
  final List<MapLayer> layers;
  final LatLng? userLocation;
  final bool isLoadingLocation;

  const MapState({
    required this.currentCenter,
    required this.zoom,
    required this.layers,
    this.userLocation,
    this.isLoadingLocation = false,
  });

  MapState copyWith({
    LatLng? currentCenter,
    double? zoom,
    List<MapLayer>? layers,
    LatLng? userLocation,
    bool? isLoadingLocation,
  }) {
    return MapState(
      currentCenter: currentCenter ?? this.currentCenter,
      zoom: zoom ?? this.zoom,
      layers: layers ?? this.layers,
      userLocation: userLocation ?? this.userLocation,
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
    );
  }
}

class MapStateController extends Notifier<MapState> {
  @override
  MapState build() {
    return const MapState(
      currentCenter: LatLng(-7.571234, 110.823421), // Default to Surakarta as per prompt
      zoom: 13.0,
      layers: [
        MapLayer(id: 'base', name: 'Base Map (OSM)', type: MapLayerType.baseMap),
        MapLayer(id: 'infra', name: 'Infrastructure', type: MapLayerType.infrastructure),
        MapLayer(id: 'admin', name: 'Administrative Area', type: MapLayerType.administrative, isVisible: false),
      ],
    );
  }

  void toggleLayer(String layerId) {
    final newLayers = state.layers.map((layer) {
      if (layer.id == layerId) {
        return layer.copyWith(isVisible: !layer.isVisible);
      }
      return layer;
    }).toList();

    state = state.copyWith(layers: newLayers);
  }

  void updateLocation(LatLng newLocation) {
    state = state.copyWith(userLocation: newLocation, currentCenter: newLocation, zoom: 15.0);
  }

  void setLoadingLocation(bool isLoading) {
    state = state.copyWith(isLoadingLocation: isLoading);
  }
}

final mapControllerProvider = NotifierProvider<MapStateController, MapState>(() {
  return MapStateController();
});
