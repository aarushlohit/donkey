class UserStats {
  final int streakDays;
  final int totalXp;
  final int heartsCount;
  final int userLevel;
  final int weeklyCompleted;
  final int weeklySnoozed;
  final int weeklyWaiting; // Non-judgmental language instead of "missed"

  const UserStats({
    this.streakDays = 7,
    this.totalXp = 420,
    this.heartsCount = 56,
    this.userLevel = 12,
    this.weeklyCompleted = 12,
    this.weeklySnoozed = 3,
    this.weeklyWaiting = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'streakDays': streakDays,
      'totalXp': totalXp,
      'heartsCount': heartsCount,
      'userLevel': userLevel,
      'weeklyCompleted': weeklyCompleted,
      'weeklySnoozed': weeklySnoozed,
      'weeklyWaiting': weeklyWaiting,
    };
  }

  factory UserStats.fromMap(Map<String, dynamic> map) {
    return UserStats(
      streakDays: map['streakDays'] ?? 7,
      totalXp: map['totalXp'] ?? 420,
      heartsCount: map['heartsCount'] ?? 56,
      userLevel: map['userLevel'] ?? 12,
      weeklyCompleted: map['weeklyCompleted'] ?? 12,
      weeklySnoozed: map['weeklySnoozed'] ?? 3,
      weeklyWaiting: map['weeklyWaiting'] ?? 1,
    );
  }
}
