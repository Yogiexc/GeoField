enum MapLayerType {
  baseMap,
  infrastructure,
  administrative,
}

class MapLayer {
  final String id;
  final String name;
  final MapLayerType type;
  final bool isVisible;

  const MapLayer({
    required this.id,
    required this.name,
    required this.type,
    this.isVisible = true,
  });

  MapLayer copyWith({
    String? id,
    String? name,
    MapLayerType? type,
    bool? isVisible,
  }) {
    return MapLayer(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      isVisible: isVisible ?? this.isVisible,
    );
  }
}
