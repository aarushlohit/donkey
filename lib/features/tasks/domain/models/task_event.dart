class TaskEvent {
  final String id;
  final String taskId;
  final String ownerId;
  final String type;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  TaskEvent({
    required this.id,
    required this.taskId,
    required this.ownerId,
    required this.type,
    DateTime? timestamp,
    this.metadata = const {},
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "taskId": taskId,
      "ownerId": ownerId,
      "type": type,
      "timestamp": timestamp.toIso8601String(),
      "metadata": metadata,
    };
  }

  factory TaskEvent.fromMap(Map<String, dynamic> map) {
    return TaskEvent(
      id: map["id"] ?? "",
      taskId: map["taskId"] ?? "",
      ownerId: map["ownerId"] ?? "",
      type: map["type"] ?? "",
      timestamp: map["timestamp"] != null ? DateTime.tryParse(map["timestamp"]) ?? DateTime.now() : DateTime.now(),
      metadata: Map<String, dynamic>.from(map["metadata"] ?? {}),
    );
  }
}
