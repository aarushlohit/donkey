class SupportMessage {
  final String id;
  final String companionUserId;
  final String senderId;
  final String senderName;
  final String message;
  final String mascotId;
  final DateTime timestamp;
  final bool isDelivered;

  SupportMessage({
    required this.id,
    required this.companionUserId,
    required this.senderId,
    required this.senderName,
    required this.message,
    this.mascotId = "donkey",
    DateTime? timestamp,
    this.isDelivered = false,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "companionUserId": companionUserId,
      "senderId": senderId,
      "senderName": senderName,
      "message": message,
      "mascotId": mascotId,
      "timestamp": timestamp.toIso8601String(),
      "isDelivered": isDelivered,
    };
  }

  factory SupportMessage.fromMap(Map<String, dynamic> map) {
    return SupportMessage(
      id: map["id"] ?? "",
      companionUserId: map["companionUserId"] ?? "",
      senderId: map["senderId"] ?? "",
      senderName: map["senderName"] ?? "Controller",
      message: map["message"] ?? "",
      mascotId: map["mascotId"] ?? "donkey",
      timestamp: map["timestamp"] != null ? DateTime.parse(map["timestamp"]) : DateTime.now(),
      isDelivered: map["isDelivered"] ?? false,
    );
  }
}
