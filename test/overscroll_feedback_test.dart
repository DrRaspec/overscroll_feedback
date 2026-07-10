import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:overscroll_feedback/overscroll_feedback.dart';

void main() {
  testWidgets('OverscrollFeedback renders string items', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OverscrollFeedback.strings(
            messages: const ['Message', 'Update'],
            reachLimitWidget: const Text('End reached'),
          ),
        ),
      ),
    );

    expect(find.text('Message 1'), findsOneWidget);
    expect(find.text('Update 2'), findsOneWidget);
  });
}
