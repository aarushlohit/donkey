class UserProfile {
  final String id;
  final String displayName;
  final String? email;
  final String avatarMascotId;
  final String role; // "companion" or "controller"
  final bool isAnonymous;
  final DateTime createdAt;
  final DateTime lastActive;

  UserProfile({
    required this.id,
    required this.displayName,
    this.email,
    this.avatarMascotId = "donkey",
    this.role = "companion",
    this.isAnonymous = true,
    DateTime? createdAt,
    DateTime? lastActive,
  })  : createdAt = createdAt ?? DateTime.now(),
        lastActive = lastActive ?? DateTime.now();

  bool get isCompanion => role == "companion";
  bool get isController => role == "controller";

  UserProfile copyWith({
    String? id,
    String? displayName,
    String? email,
    String? avatarMascotId,
    String? role,
    bool? isAnonymous,
    DateTime? createdAt,
    DateTime? lastActive,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      avatarMascotId: avatarMascotId ?? this.avatarMascotId,
      role: role ?? this.role,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "displayName": displayName,
      "email": email,
      "avatarMascotId": avatarMascotId,
      "role": role,
      "isAnonymous": isAnonymous,
      "createdAt": createdAt.toIso8601String(),
      "lastActive": lastActive.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map["id"] ?? "",
      displayName: map["displayName"] ?? "Little Donkey Friend",
      email: map["email"],
      avatarMascotId: map["avatarMascotId"] ?? "donkey",
      role: map["role"] ?? "companion",
      isAnonymous: map["isAnonymous"] ?? true,
      createdAt: map["createdAt"] != null ? DateTime.parse(map["createdAt"]) : DateTime.now(),
      lastActive: map["lastActive"] != null ? DateTime.parse(map["lastActive"]) : DateTime.now(),
    );
  }
}
