class RemotePermissions {
  final bool canCreateRemoteTasks;
  final bool canSendReminders;
  final bool canScheduleReminders;
  final bool canSendCustomMessages;
  final bool canSeeCompletionStatus;
  final bool canSeeReminderHistory;
  final bool canViewTaskStatus;
  final bool canViewDeviceStatus;

  const RemotePermissions({
    this.canCreateRemoteTasks = false,
    this.canSendReminders = false,
    this.canScheduleReminders = false,
    this.canSendCustomMessages = false,
    this.canSeeCompletionStatus = false,
    this.canSeeReminderHistory = false,
    bool? canViewTaskStatus,
    bool? canViewDeviceStatus,
    bool? canSendSupportMessages,
  })  : canViewTaskStatus = canViewTaskStatus ?? canSeeCompletionStatus,
        canViewDeviceStatus = canViewDeviceStatus ?? canSeeCompletionStatus;

  bool get canSendSupportMessages => canSendCustomMessages;

  RemotePermissions copyWith({
    bool? canCreateRemoteTasks,
    bool? canSendReminders,
    bool? canScheduleReminders,
    bool? canSendCustomMessages,
    bool? canSeeCompletionStatus,
    bool? canSeeReminderHistory,
    bool? canViewTaskStatus,
    bool? canViewDeviceStatus,
    bool? canSendSupportMessages,
  }) {
    return RemotePermissions(
      canCreateRemoteTasks: canCreateRemoteTasks ?? this.canCreateRemoteTasks,
      canSendReminders: canSendReminders ?? this.canSendReminders,
      canScheduleReminders: canScheduleReminders ?? this.canScheduleReminders,
      canSendCustomMessages: canSendCustomMessages ?? canSendSupportMessages ?? this.canSendCustomMessages,
      canSeeCompletionStatus: canSeeCompletionStatus ?? canViewTaskStatus ?? this.canSeeCompletionStatus,
      canSeeReminderHistory: canSeeReminderHistory ?? this.canSeeReminderHistory,
      canViewTaskStatus: canViewTaskStatus ?? this.canViewTaskStatus,
      canViewDeviceStatus: canViewDeviceStatus ?? this.canViewDeviceStatus,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'canCreateRemoteTasks': canCreateRemoteTasks,
      'canSendReminders': canSendReminders,
      'canScheduleReminders': canScheduleReminders,
      'canSendCustomMessages': canSendCustomMessages,
      'canSeeCompletionStatus': canSeeCompletionStatus,
      'canSeeReminderHistory': canSeeReminderHistory,
      'canViewTaskStatus': canViewTaskStatus,
      'canViewDeviceStatus': canViewDeviceStatus,
    };
  }

  factory RemotePermissions.fromMap(Map<String, dynamic> map) {
    return RemotePermissions(
      canCreateRemoteTasks: map['canCreateRemoteTasks'] ?? map['canCreateTasks'] ?? false,
      canSendReminders: map['canSendReminders'] ?? false,
      canScheduleReminders: map['canScheduleReminders'] ?? false,
      canSendCustomMessages: map['canSendCustomMessages'] ?? map['canSendSupportMessages'] ?? false,
      canSeeCompletionStatus: map['canSeeCompletionStatus'] ?? map['canViewTaskStatus'] ?? false,
      canSeeReminderHistory: map['canSeeReminderHistory'] ?? false,
      canViewTaskStatus: map['canViewTaskStatus'] ?? false,
      canViewDeviceStatus: map['canViewDeviceStatus'] ?? false,
    );
  }
}
