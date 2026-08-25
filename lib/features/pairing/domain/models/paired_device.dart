class PairedDevice {
  final String deviceId;
  final String name;
  final String platform;
  final DateTime lastSeen;
  final bool isOnline;
  final String appVersion;
  final String? role;

  PairedDevice({
    required this.deviceId,
    required this.name,
    required this.platform,
    required this.lastSeen,
    this.isOnline = true,
    this.appVersion = "1.0.0",
    this.role = "companion",
  });

  Map<String, dynamic> toMap() {
    return {
      "deviceId": deviceId,
      "name": name,
      "platform": platform,
      "lastSeen": lastSeen.toIso8601String(),
      "isOnline": isOnline,
      "appVersion": appVersion,
      "role": role,
    };
  }

  factory PairedDevice.fromMap(Map<String, dynamic> map) {
    return PairedDevice(
      deviceId: map["deviceId"] ?? "",
      name: map["name"] ?? "Donkey Device",
      platform: map["platform"] ?? "Android",
      lastSeen: map["lastSeen"] != null ? DateTime.parse(map["lastSeen"]) : DateTime.now(),
      isOnline: map["isOnline"] ?? false,
      appVersion: map["appVersion"] ?? "1.0.0",
      role: map["role"] ?? "companion",
    );
  }
}
