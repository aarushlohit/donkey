import 'package:flutter/material.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/mascots/domain/models/mascot_profile.dart';
import 'package:donkey/features/tasks/domain/models/task_model.dart';

class MascotSelector {
  static MascotProfile selectBestMascot({
    required String title,
    String? description,
    String? category,
    TimeOfDay? timeOfDay,
    String? manualMascotId,
  }) {
    if (manualMascotId != null && manualMascotId.isNotEmpty) {
      return MascotRegistry.getById(manualMascotId);
    }
    final t = TaskModel(
      id: '',
      title: title,
      description: description ?? '',
      category: category ?? '',
    );
    return selectForTask(t);
  }

  static MascotProfile suggestMascotForTask({
    required String title,
    String? category,
    TimeOfDay? time,
  }) {
    return selectBestMascot(title: title, category: category, timeOfDay: time);
  }

  static bool _hasWord(String text, List<String> words) {
    for (final w in words) {
      if (RegExp(r'\b' + RegExp.escape(w) + r'\b', caseSensitive: false).hasMatch(text)) {
        return true;
      }
    }
    return false;
  }

  static MascotProfile selectForTask(TaskModel task) {
    final cat = task.category.toLowerCase();
    final text = "${task.title} ${task.description}".toLowerCase();

    if (cat.contains("study") || _hasWord(text, ["study", "nptel", "assignment", "read", "reading", "exam", "quiz", "homework", "class", "revision"])) {
      return MascotRegistry.mimi;
    }
    if (cat.contains("food") || _hasWord(text, ["food", "lunch", "dinner", "breakfast", "eat", "eating", "snack", "meal", "coffee", "tea"])) {
      return MascotRegistry.mochi;
    }
    if (cat.contains("sleep") || _hasWord(text, ["sleep", "bed", "bedtime", "nap", "night", "rest", "tablet", "pill", "medicine"])) {
      return MascotRegistry.panda;
    }
    if (cat.contains("exercise") || _hasWord(text, ["exercise", "workout", "gym", "run", "running", "walk", "walking", "stretch", "jog", "sports"])) {
      return MascotRegistry.puppy;
    }
    if (cat.contains("health") || _hasWord(text, ["health", "med", "water", "hydrate", "hydration", "breathe", "breath", "doctor", "calm", "yoga"])) {
      return MascotRegistry.bunny;
    }

    return MascotRegistry.getById(task.mascotId);
  }

  static MascotProfile selectForTimeOfDay([DateTime? time]) {
    final hour = (time ?? DateTime.now()).hour;
    if (hour >= 21 || hour < 6) {
      return MascotRegistry.panda;
    } else if (hour >= 6 && hour < 9) {
      return MascotRegistry.puppy;
    } else if (hour >= 12 && hour < 14) {
      return MascotRegistry.mochi;
    } else if (hour >= 14 && hour < 18) {
      return MascotRegistry.mimi;
    } else {
      return MascotRegistry.donkey;
    }
  }
}
