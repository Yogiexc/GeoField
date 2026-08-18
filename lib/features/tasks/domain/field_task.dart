class FieldTask {
  final String id;
  final String title;
  final String description;
  final String status; // 'Assigned', 'In Progress', 'Completed'
  final String objectId;
  final DateTime scheduledAt;

  const FieldTask({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.objectId,
    required this.scheduledAt,
  });

  FieldTask copyWith({
    String? id,
    String? title,
    String? description,
    String? status,
    String? objectId,
    DateTime? scheduledAt,
  }) {
    return FieldTask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      objectId: objectId ?? this.objectId,
      scheduledAt: scheduledAt ?? this.scheduledAt,
    );
  }
}
