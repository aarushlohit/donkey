import 'package:flutter/material.dart';

enum TaskStatus { pending, completed, snoozed, skipped, reminderSent }
enum ScheduleType { once, daily, weekly, custom }

class TaskModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final DateTime date;
  final String time;
  final String repeatRule;
  final ScheduleType scheduleType;
  final List<int> selectedDays;
  final bool enabled;
  final String mascotId;
  final String? mascotAssetId;
  final String cuteMessage;
  final String? hiddenGeneratedMessage;
  final List<String> generatedMessagePool;
  final List<String> usedMessageHistory;
  final String messageSource; // 'circle' | 'user' | 'gemini' | 'fallback'
  final String? circleSenderName;
  final String? circleSenderEmoji;
  final String? circleOverrideMode; // 'next' | 'immediate' | 'custom'
  final int snoozeCount;
  final DateTime? lastTriggeredAt;
  final int priority;
  final String? colorTheme;
  final int reminderMinutesBefore;
  final bool completionTracking;
  final bool remoteCreated;
  final String? createdBy;
  final DateTime? completedAt;
  final DateTime? snoozedUntil;
  final TaskStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  TaskModel({
    required this.id,
    required this.title,
    this.description = "",
    this.category = "✨ Other",
    DateTime? date,
    dynamic scheduledTime,
    String? time,
    this.repeatRule = "Every day",
    this.scheduleType = ScheduleType.daily,
    this.selectedDays = const [1, 2, 3, 4, 5, 6, 7],
    this.enabled = true,
    this.mascotId = "donkey",
    this.mascotAssetId,
    this.cuteMessage = "",
    this.hiddenGeneratedMessage,
    this.generatedMessagePool = const [],
    this.usedMessageHistory = const [],
    this.messageSource = "gemini",
    this.circleSenderName,
    this.circleSenderEmoji,
    this.circleOverrideMode,
    this.snoozeCount = 0,
    this.lastTriggeredAt,
    this.priority = 1,
    this.colorTheme,
    int? reminderMinutesBefore,
    int? reminderMinutes,
    this.completionTracking = true,
    this.remoteCreated = false,
    String? createdBy,
    String? ownerId,
    this.completedAt,
    this.snoozedUntil,
    this.status = TaskStatus.pending,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdBy = createdBy ?? ownerId,
        time = time ?? (scheduledTime is TimeOfDay ? "${scheduledTime.hour.toString().padLeft(2, '0')}:${scheduledTime.minute.toString().padLeft(2, '0')}" : "09:00"),
        date = _resolveDate(date, scheduledTime),
        reminderMinutesBefore = reminderMinutesBefore ?? reminderMinutes ?? 0,
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  static DateTime _resolveDate(DateTime? d, dynamic st) {
    final base = d ?? DateTime.now();
    if (st is TimeOfDay) {
      return DateTime(base.year, base.month, base.day, st.hour, st.minute);
    } else if (st is DateTime) {
      return st;
    }
    return base;
  }

  DateTime get dueDate => date;
  String get ownerId => createdBy ?? 'user';
  DateTime get scheduledTime => date;
  DateTime get scheduledAt => date;
  String get characterId => mascotId;
  String get customMessage => cuteMessage;
  String get repeatType => repeatRule;
  List<int> get repeatDays => selectedDays;
  bool get isActive => enabled;
  int get reminderMinutes => reminderMinutesBefore;
  /// One-off reminders stay completed; recurring ones count as done only for
  /// the day they were completed, so they come back as pending the next day.
  bool get isCompleted {
    if (status != TaskStatus.completed) return false;
    if (scheduleType == ScheduleType.once) return true;
    final done = completedAt;
    if (done == null) return true;
    final now = DateTime.now();
    return done.year == now.year && done.month == now.month && done.day == now.day;
  }
  bool get isSnoozed => status == TaskStatus.snoozed;

  /// Exact priority order:
  /// 1. Circle custom message
  /// 2. User custom message
  /// 3. Hidden / Gemini generated message
  /// 4. Fallback message
  String get resolvedMessage {
    if (circleSenderName != null && cuteMessage.isNotEmpty && messageSource == 'circle') {
      return cuteMessage;
    }
    if (cuteMessage.isNotEmpty && messageSource == 'user') {
      return cuteMessage;
    }
    if (hiddenGeneratedMessage != null && hiddenGeneratedMessage!.isNotEmpty) {
      return hiddenGeneratedMessage!;
    }
    if (cuteMessage.isNotEmpty) {
      return cuteMessage;
    }
    return "You've got this, friend! 💗";
  }

  bool isDueOnDate(DateTime d) {
    final targetDate = DateTime(d.year, d.month, d.day);
    final taskDate = DateTime(date.year, date.month, date.day);

    if (scheduleType == ScheduleType.once) {
      return targetDate.year == taskDate.year &&
             targetDate.month == taskDate.month &&
             targetDate.day == taskDate.day;
    }

    if (scheduleType == ScheduleType.daily) {
      return !targetDate.isBefore(taskDate);
    }

    if (scheduleType == ScheduleType.weekly) {
      return !targetDate.isBefore(taskDate) && targetDate.weekday == taskDate.weekday;
    }

    return targetDate.year == taskDate.year &&
           targetDate.month == taskDate.month &&
           targetDate.day == taskDate.day;
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    DateTime? date,
    String? time,
    String? repeatRule,
    ScheduleType? scheduleType,
    List<int>? selectedDays,
    bool? enabled,
    String? mascotId,
    String? mascotAssetId,
    String? cuteMessage,
    String? hiddenGeneratedMessage,
    List<String>? generatedMessagePool,
    List<String>? usedMessageHistory,
    String? messageSource,
    String? circleSenderName,
    String? circleSenderEmoji,
    String? circleOverrideMode,
    int? snoozeCount,
    DateTime? lastTriggeredAt,
    int? priority,
    String? colorTheme,
    int? reminderMinutesBefore,
    bool? completionTracking,
    bool? remoteCreated,
    String? createdBy,
    DateTime? completedAt,
    DateTime? snoozedUntil,
    TaskStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      date: date ?? this.date,
      time: time ?? this.time,
      repeatRule: repeatRule ?? this.repeatRule,
      scheduleType: scheduleType ?? this.scheduleType,
      selectedDays: selectedDays ?? this.selectedDays,
      enabled: enabled ?? this.enabled,
      mascotId: mascotId ?? this.mascotId,
      mascotAssetId: mascotAssetId ?? this.mascotAssetId,
      cuteMessage: cuteMessage ?? this.cuteMessage,
      hiddenGeneratedMessage: hiddenGeneratedMessage ?? this.hiddenGeneratedMessage,
      generatedMessagePool: generatedMessagePool ?? this.generatedMessagePool,
      usedMessageHistory: usedMessageHistory ?? this.usedMessageHistory,
      messageSource: messageSource ?? this.messageSource,
      circleSenderName: circleSenderName ?? this.circleSenderName,
      circleSenderEmoji: circleSenderEmoji ?? this.circleSenderEmoji,
      circleOverrideMode: circleOverrideMode ?? this.circleOverrideMode,
      snoozeCount: snoozeCount ?? this.snoozeCount,
      lastTriggeredAt: lastTriggeredAt ?? this.lastTriggeredAt,
      priority: priority ?? this.priority,
      colorTheme: colorTheme ?? this.colorTheme,
      reminderMinutesBefore: reminderMinutesBefore ?? this.reminderMinutesBefore,
      completionTracking: completionTracking ?? this.completionTracking,
      remoteCreated: remoteCreated ?? this.remoteCreated,
      createdBy: createdBy ?? this.createdBy,
      completedAt: completedAt ?? this.completedAt,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'date': date.toIso8601String(),
      'time': time,
      'repeatRule': repeatRule,
      'scheduleType': scheduleType.name,
      'selectedDays': selectedDays,
      'enabled': enabled,
      'mascotId': mascotId,
      'mascotAssetId': mascotAssetId,
      'cuteMessage': cuteMessage,
      'hiddenGeneratedMessage': hiddenGeneratedMessage,
      'generatedMessagePool': generatedMessagePool,
      'usedMessageHistory': usedMessageHistory,
      'messageSource': messageSource,
      'circleSenderName': circleSenderName,
      'circleSenderEmoji': circleSenderEmoji,
      'circleOverrideMode': circleOverrideMode,
      'snoozeCount': snoozeCount,
      'lastTriggeredAt': lastTriggeredAt?.toIso8601String(),
      'priority': priority,
      'colorTheme': colorTheme,
      'reminderMinutesBefore': reminderMinutesBefore,
      'completionTracking': completionTracking,
      'remoteCreated': remoteCreated,
      'createdBy': createdBy,
      'ownerId': ownerId,
      'completedAt': completedAt?.toIso8601String(),
      'snoozedUntil': snoozedUntil?.toIso8601String(),
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    ScheduleType sType = ScheduleType.daily;
    if (map['scheduleType'] == 'once') {
      sType = ScheduleType.once;
    } else if (map['scheduleType'] == 'weekly') {
      sType = ScheduleType.weekly;
    } else if (map['scheduleType'] == 'custom') {
      sType = ScheduleType.custom;
    }

    final timeStr = map['time'] ?? '09:00';
    int h = 9;
    int m = 0;
    if (timeStr.contains(":")) {
      final parts = timeStr.split(":");
      h = int.tryParse(parts[0]) ?? 9;
      m = int.tryParse(parts[1]) ?? 0;
    }
    final dateVal = map['scheduledAt'] ?? map['date'];
    final rawDate = dateVal != null ? DateTime.parse(dateVal).toLocal() : DateTime.now();
    final syncedDate = DateTime(rawDate.year, rawDate.month, rawDate.day, h, m);

    return TaskModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '✨ Other',
      date: syncedDate,
      time: timeStr,
      repeatRule: map['repeatRule'] ?? map['repeatType'] ?? 'Every day',
      scheduleType: sType,
      selectedDays: List<int>.from(map['selectedDays'] ?? map['repeatDays'] ?? [1, 2, 3, 4, 5, 6, 7]),
      enabled: map['enabled'] ?? map['isActive'] ?? true,
      mascotId: map['characterId'] ?? map['mascotId'] ?? 'donkey',
      mascotAssetId: map['mascotAssetId'],
      cuteMessage: map['customMessage'] ?? map['cuteMessage'] ?? '',
      hiddenGeneratedMessage: map['hiddenGeneratedMessage'],
      generatedMessagePool: List<String>.from(map['generatedMessagePool'] ?? []),
      usedMessageHistory: List<String>.from(map['usedMessageHistory'] ?? []),
      messageSource: map['messageSource'] ?? 'gemini',
      circleSenderName: map['circleSenderName'],
      circleSenderEmoji: map['circleSenderEmoji'],
      circleOverrideMode: map['circleOverrideMode'],
      snoozeCount: map['snoozeCount'] ?? 0,
      lastTriggeredAt: map['lastTriggeredAt'] != null ? DateTime.tryParse(map['lastTriggeredAt']) : null,
      priority: map['priority'] ?? 1,
      colorTheme: map['colorTheme'],
      reminderMinutesBefore: map['reminderMinutesBefore'] ?? map['reminderMinutes'] ?? 0,
      completionTracking: map['completionTracking'] ?? true,
      remoteCreated: map['remoteCreated'] ?? false,
      createdBy: map['createdBy'],
      completedAt: map['completedAt'] != null ? DateTime.tryParse(map['completedAt']) : null,
      snoozedUntil: map['snoozedUntil'] != null ? DateTime.tryParse(map['snoozedUntil']) : null,
      status: TaskStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => TaskStatus.pending,
      ),
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now(),
    );
  }
}
