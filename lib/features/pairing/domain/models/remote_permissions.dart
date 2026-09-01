class RemotePermissions {
  final bool canCreateRemoteTasks;
  final bool canSendReminders;
  final bool canScheduleReminders;
  final bool canSendCustomMessages;
  final bool canSeeCompletionStatus;
  final bool canSeeReminderHistory;
  final bool canViewTaskStatus;
  final bool canViewDeviceStatus;
  final bool canShareLiveLocation;
  final bool canSendVoiceCheer;
  final bool canSendCameraCheckIn;
  final bool canReceiveSosAlerts;

  const RemotePermissions({
    this.canCreateRemoteTasks = false,
    this.canSendReminders = false,
    this.canScheduleReminders = false,
    this.canSendCustomMessages = false,
    this.canSeeCompletionStatus = false,
    this.canSeeReminderHistory = false,
    this.canShareLiveLocation = false,
    this.canSendVoiceCheer = true,
    this.canSendCameraCheckIn = true,
    this.canReceiveSosAlerts = true,
    bool? canViewTaskStatus,
    bool? canViewDeviceStatus,
    bool? canSendSupportMessages,
  })  : canViewTaskStatus = canViewTaskStatus ?? canSeeCompletionStatus,
        canViewDeviceStatus = canViewDeviceStatus ?? canSeeCompletionStatus;

  const RemotePermissions.fullGuardian()
      : canCreateRemoteTasks = true,
        canSendReminders = true,
        canScheduleReminders = true,
        canSendCustomMessages = true,
        canSeeCompletionStatus = true,
        canSeeReminderHistory = true,
        canViewTaskStatus = true,
        canViewDeviceStatus = true,
        canShareLiveLocation = true,
        canSendVoiceCheer = true,
        canSendCameraCheckIn = true,
        canReceiveSosAlerts = true;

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
    bool? canShareLiveLocation,
    bool? canSendVoiceCheer,
    bool? canSendCameraCheckIn,
    bool? canReceiveSosAlerts,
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
      canShareLiveLocation: canShareLiveLocation ?? this.canShareLiveLocation,
      canSendVoiceCheer: canSendVoiceCheer ?? this.canSendVoiceCheer,
      canSendCameraCheckIn: canSendCameraCheckIn ?? this.canSendCameraCheckIn,
      canReceiveSosAlerts: canReceiveSosAlerts ?? this.canReceiveSosAlerts,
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
      'canShareLiveLocation': canShareLiveLocation,
      'canSendVoiceCheer': canSendVoiceCheer,
      'canSendCameraCheckIn': canSendCameraCheckIn,
      'canReceiveSosAlerts': canReceiveSosAlerts,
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
      canShareLiveLocation: map['canShareLiveLocation'] ?? false,
      canSendVoiceCheer: map['canSendVoiceCheer'] ?? true,
      canSendCameraCheckIn: map['canSendCameraCheckIn'] ?? true,
      canReceiveSosAlerts: map['canReceiveSosAlerts'] ?? true,
    );
  }
}
