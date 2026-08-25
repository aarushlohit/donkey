import 'package:donkey/features/pairing/domain/models/remote_permissions.dart';

enum ConnectionStatus { active, pending, revoked }

class CircleConnection {
  final String id;
  final String name;
  final String avatarEmoji;
  final String mascotId;
  final ConnectionStatus status;
  final RemotePermissions permissions;
  final DateTime connectedAt;

  CircleConnection({
    required this.id,
    required this.name,
    this.avatarEmoji = "❤️",
    String? mascotId,
    String? avatarMascotId,
    this.status = ConnectionStatus.active,
    this.permissions = const RemotePermissions(),
    DateTime? connectedAt,
  })  : mascotId = mascotId ?? avatarMascotId ?? "donkey",
        connectedAt = connectedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'avatarEmoji': avatarEmoji,
      'mascotId': mascotId,
      'status': status.name,
      'permissions': permissions.toMap(),
      'connectedAt': connectedAt.toIso8601String(),
    };
  }

  factory CircleConnection.fromMap(Map<String, dynamic> map) {
    return CircleConnection(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      avatarEmoji: map['avatarEmoji'] ?? '❤️',
      mascotId: map['mascotId'] ?? 'donkey',
      status: ConnectionStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ConnectionStatus.active,
      ),
      permissions: map['permissions'] != null
          ? RemotePermissions.fromMap(Map<String, dynamic>.from(map['permissions']))
          : const RemotePermissions(),
      connectedAt: map['connectedAt'] != null ? DateTime.parse(map['connectedAt']) : DateTime.now(),
    );
  }
}
