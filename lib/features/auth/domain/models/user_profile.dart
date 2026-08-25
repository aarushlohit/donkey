class UserProfile {
  final String id;
  final String displayName;
  final String? email;
  final String avatarMascotId;
  final String role; // "companion" or "controller"
  final bool isAnonymous;
  final bool hasCompletedOnboarding;
  final int streak;
  final int xp;
  final int hearts;
  final DateTime createdAt;
  final DateTime lastActive;

  UserProfile({
    required this.id,
    required this.displayName,
    this.email,
    this.avatarMascotId = "donkey",
    this.role = "companion",
    this.isAnonymous = false,
    this.hasCompletedOnboarding = false,
    this.streak = 7,
    this.xp = 420,
    this.hearts = 56,
    DateTime? createdAt,
    DateTime? lastActive,
  })  : createdAt = createdAt ?? DateTime.now(),
        lastActive = lastActive ?? DateTime.now();

  String get name => displayName;
  bool get isCompanion => role == "companion";
  bool get isController => role == "controller";

  UserProfile copyWith({
    String? id,
    String? displayName,
    String? email,
    String? avatarMascotId,
    String? role,
    bool? isAnonymous,
    bool? hasCompletedOnboarding,
    int? streak,
    int? xp,
    int? hearts,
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
      hasCompletedOnboarding: hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      streak: streak ?? this.streak,
      xp: xp ?? this.xp,
      hearts: hearts ?? this.hearts,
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
      "hasCompletedOnboarding": hasCompletedOnboarding,
      "streak": streak,
      "xp": xp,
      "hearts": hearts,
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
      isAnonymous: map["isAnonymous"] ?? false,
      hasCompletedOnboarding: map["hasCompletedOnboarding"] ?? false,
      streak: map["streak"] ?? 7,
      xp: map["xp"] ?? 420,
      hearts: map["hearts"] ?? 56,
      createdAt: map["createdAt"] != null ? DateTime.parse(map["createdAt"]) : DateTime.now(),
      lastActive: map["lastActive"] != null ? DateTime.parse(map["lastActive"]) : DateTime.now(),
    );
  }
}
