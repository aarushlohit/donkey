import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:donkey/features/mascots/domain/services/mascot_selector.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';

void main() {
  group("MascotSelector Engine Tests", () {
    test("Selects Mimi for study and assignment tasks", () {
      final mascot = MascotSelector.selectBestMascot(
        title: "Complete NPTEL Assignment",
        description: "Week 4 machine learning",
      );
      expect(mascot.id, equals("mimi"));
    });

    test("Selects Mochi for meals and food tasks", () {
      final mascot = MascotSelector.selectBestMascot(
        title: "Go eat lunch with friends",
      );
      expect(mascot.id, equals("mochi"));
    });

    test("Selects Panda for night tablet and bedtime reminders", () {
      final mascot = MascotSelector.selectBestMascot(
        title: "Take night tablet",
        timeOfDay: const TimeOfDay(hour: 22, minute: 0),
      );
      expect(mascot.id, equals("panda"));
    });

    test("Selects Puppy for workouts and running", () {
      final mascot = MascotSelector.selectBestMascot(
        title: "Morning 5k run in the park",
      );
      expect(mascot.id, equals("puppy"));
    });

    test("Selects Bunny for water and meditation", () {
      final mascot = MascotSelector.selectBestMascot(
        title: "Drink water and meditate",
      );
      expect(mascot.id, equals("bunny"));
    });

    test("Manual override takes precedence", () {
      final mascot = MascotSelector.selectBestMascot(
        title: "Workout gym session",
        manualMascotId: "mimi",
      );
      expect(mascot.id, equals("mimi"));
    });

    test("All 6 mascots are present in MascotRegistry with 41+ assets", () {
      expect(MascotRegistry.allMascots.length, equals(6));
      int totalAssets = 0;
      for (final m in MascotRegistry.allMascots) {
        totalAssets += m.assets.length;
      }
      expect(totalAssets, greaterThanOrEqualTo(40));
    });
  });
}
