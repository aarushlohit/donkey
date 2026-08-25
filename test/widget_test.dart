import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:donkey/shared/widgets/rounded_card.dart';
import 'package:donkey/shared/widgets/cute_progress_ring.dart';
import 'package:donkey/shared/widgets/aesthetic_button.dart';

void main() {
  testWidgets("CuteProgressRing renders progress correctly", (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CuteProgressRing(progress: 0.75),
        ),
      ),
    );

    expect(find.text("75%"), findsOneWidget);
    expect(find.text("Done"), findsOneWidget);
  });

  testWidgets("AestheticButton responds to tap", (tester) async {
    bool tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AestheticButton(
            label: "Tap Me",
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text("Tap Me"));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets("RoundedCard renders child properly", (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RoundedCard(
            child: Text("Hello Donkey Companion"),
          ),
        ),
      ),
    );

    expect(find.text("Hello Donkey Companion"), findsOneWidget);
  });
}
