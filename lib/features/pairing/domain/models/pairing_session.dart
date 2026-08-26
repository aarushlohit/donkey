import 'package:donkey/features/pairing/domain/models/remote_permissions.dart';

class PairingSession {
  final String sessionId;
  final String controllerUserId;
  final String controllerName;
  final String token;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String status; // PENDING, ACTIVE, EXPIRED, REVOKED
  final String? companionUserId;
  final RemotePermissions permissions;

  PairingSession({
    required this.sessionId,
    required this.controllerUserId,
    required this.controllerName,
    required this.token,
    required this.createdAt,
    required this.expiresAt,
    this.status = "PENDING",
    this.companionUserId,
    this.permissions = const RemotePermissions(),
  });

  String get code => token;
  String get pairingCode => token;
  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isActive => status == "ACTIVE" && !isExpired;

  PairingSession copyWith({
    String? sessionId,
    String? controllerUserId,
    String? controllerName,
    String? token,
    DateTime? createdAt,
    DateTime? expiresAt,
    String? status,
    String? companionUserId,
    RemotePermissions? permissions,
  }) {
    return PairingSession(
      sessionId: sessionId ?? this.sessionId,
      controllerUserId: controllerUserId ?? this.controllerUserId,
      controllerName: controllerName ?? this.controllerName,
      token: token ?? this.token,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      status: status ?? this.status,
      companionUserId: companionUserId ?? this.companionUserId,
      permissions: permissions ?? this.permissions,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "sessionId": sessionId,
      "controllerUserId": controllerUserId,
      "controllerName": controllerName,
      "token": token,
      "createdAt": createdAt.toIso8601String(),
      "expiresAt": expiresAt.toIso8601String(),
      "status": status,
      "companionUserId": companionUserId,
      "permissions": permissions.toMap(),
    };
  }

  factory PairingSession.fromMap(Map<String, dynamic> map) {
    return PairingSession(
      sessionId: map["sessionId"] ?? "",
      controllerUserId: map["controllerUserId"] ?? "",
      controllerName: map["controllerName"] ?? "Companion Controller",
      token: map["token"] ?? "",
      createdAt: map["createdAt"] != null ? DateTime.parse(map["createdAt"]) : DateTime.now(),
      expiresAt: map["expiresAt"] != null ? DateTime.parse(map["expiresAt"]) : DateTime.now().add(const Duration(minutes: 15)),
      status: map["status"] ?? "PENDING",
      companionUserId: map["companionUserId"],
      permissions: map["permissions"] != null
          ? RemotePermissions.fromMap(Map<String, dynamic>.from(map["permissions"]))
          : const RemotePermissions(),
    );
  }
}
