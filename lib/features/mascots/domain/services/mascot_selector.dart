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

  static MascotProfile selectForTask(TaskModel task) {
    final cat = task.category.toLowerCase();
    final title = task.title.toLowerCase();
    final desc = task.description.toLowerCase();

    if (cat.contains("study") || title.contains("nptel") || title.contains("study") || title.contains("assignment") || title.contains("read") || title.contains("exam") || desc.contains("study")) {
      return MascotRegistry.mimi;
    }
    if (cat.contains("food") || title.contains("lunch") || title.contains("dinner") || title.contains("eat") || title.contains("snack") || title.contains("breakfast")) {
      return MascotRegistry.mochi;
    }
    if (cat.contains("sleep") || title.contains("night") || title.contains("bed") || title.contains("sleep") || title.contains("tablet") || title.contains("pill")) {
      return MascotRegistry.panda;
    }
    if (cat.contains("exercise") || title.contains("workout") || title.contains("run") || title.contains("gym") || title.contains("walk") || title.contains("stretch")) {
      return MascotRegistry.puppy;
    }
    if (cat.contains("health") || title.contains("med") || title.contains("water") || title.contains("breath") || title.contains("doctor") || title.contains("calm")) {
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
