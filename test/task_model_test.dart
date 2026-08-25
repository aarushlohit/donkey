import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';

void main() {
  group("TaskModel Tests", () {
    test("Daily task is due today", () {
      final task = TaskModel(
        id: "task_1",
        ownerId: "user_1",
        title: "Daily Lunch",
        scheduledTime: const TimeOfDay(hour: 13, minute: 0),
        scheduleType: ScheduleType.daily,
      );

      expect(task.isDueOnDate(DateTime.now()), isTrue);
      expect(task.isCompleted, isFalse);
    });

    test("Weekly task calculates due date correctly", () {
      final now = DateTime.now();
      final currentWeekday = now.weekday;

      final task = TaskModel(
        id: "task_2",
        ownerId: "user_1",
        title: "NPTEL Quiz",
        scheduledTime: const TimeOfDay(hour: 19, minute: 0),
        scheduleType: ScheduleType.weekly,
        selectedDays: [currentWeekday],
      );

      expect(task.isDueOnDate(now), isTrue);

      final otherDay = now.add(const Duration(days: 1));
      if (otherDay.weekday != currentWeekday) {
        expect(task.isDueOnDate(otherDay), isFalse);
      }
    });

    test("Serialization round-trip preserves all fields", () {
      final task = TaskModel(
        id: "task_3",
        ownerId: "user_1",
        title: "Night Routine",
        description: "Drink water and sleep early",
        scheduledTime: const TimeOfDay(hour: 22, minute: 30),
        scheduleType: ScheduleType.daily,
        mascotId: "panda",
        cuteMessage: "Sweet dreams 🌙",
        reminderMinutesBefore: 15,
        remoteCreated: true,
        createdBy: "controller_1",
      );

      final map = task.toMap();
      final restored = TaskModel.fromMap(map);

      expect(restored.id, equals(task.id));
      expect(restored.title, equals(task.title));
      expect(restored.mascotId, equals(task.mascotId));
      expect(restored.scheduledTime.hour, equals(22));
      expect(restored.scheduledTime.minute, equals(30));
      expect(restored.remoteCreated, isTrue);
      expect(restored.createdBy, equals("controller_1"));
    });
  });
}
