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

    expect(find.text('Message'), findsOneWidget);
    expect(find.text('Update'), findsOneWidget);
  });

  testWidgets('OverscrollFeedback.builder renders lazy items', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OverscrollFeedback.builder(
            itemCount: 2,
            itemBuilder: (context, index) {
              return Text('Lazy item $index');
            },
            reachLimitBuilder: (context, progress) {
              return Text('Progress ${progress.toStringAsFixed(1)}');
            },
          ),
        ),
      ),
    );

    expect(find.text('Lazy item 0'), findsOneWidget);
    expect(find.text('Lazy item 1'), findsOneWidget);
  });
}
