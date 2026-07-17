import 'dart:async';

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

  testWidgets('OverscrollFeedback supports start-only feedback',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OverscrollFeedback.strings(
            position: OverscrollFeedbackPosition.start,
            messages: const ['First', 'Second'],
            startReachLimitWidget: const Text('Start reached'),
          ),
        ),
      ),
    );

    expect(find.text('First'), findsOneWidget);
    expect(find.text('Second'), findsOneWidget);
  });

  testWidgets('hold release runs only after reaching the trigger distance',
      (tester) async {
    final releaseDistances = <double>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OverscrollFeedback.strings(
            messages: const ['Only item'],
            reachLimitWidget: const Text('End reached'),
            hapticsEnabled: false,
            holdTriggerDistance: 20,
            onReachLimitHoldRelease: releaseDistances.add,
          ),
        ),
      ),
    );

    final gesture =
        await tester.startGesture(tester.getCenter(find.text('Only item')));
    await gesture.moveBy(const Offset(0, -10));
    await gesture.up();
    await tester.pump();

    expect(releaseDistances, isEmpty);

    final triggeringGesture =
        await tester.startGesture(tester.getCenter(find.text('Only item')));
    await triggeringGesture.moveBy(const Offset(0, -120));
    await tester.pump();

    expect(releaseDistances, isEmpty);

    await triggeringGesture.up();
    await tester.pump();

    expect(releaseDistances, hasLength(1));
    expect(releaseDistances.single, greaterThanOrEqualTo(20));
  });

  testWidgets('ReachLimitListener supports SingleChildScrollView',
      (tester) async {
    final releaseDistances = <double>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReachLimitListener(
            holdTriggerDistance: 20,
            onReachLimitHoldRelease: releaseDistances.add,
            child: const SingleChildScrollView(
              physics: BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              child: SizedBox(height: 100, child: Text('Content')),
            ),
          ),
        ),
      ),
    );

    final gesture =
        await tester.startGesture(tester.getCenter(find.text('Content')));
    await gesture.moveBy(const Offset(0, -120));
    await tester.pump();
    expect(releaseDistances, isEmpty);

    await gesture.up();
    await tester.pump();

    expect(releaseDistances, hasLength(1));
  });

  testWidgets('ReachLimitListener supports CustomScrollView', (tester) async {
    final releaseDistances = <double>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReachLimitListener(
            holdTriggerDistance: 20,
            onReachLimitHoldRelease: releaseDistances.add,
            child: const CustomScrollView(
              physics: BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(height: 100, child: Text('Sliver content')),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final gesture = await tester
        .startGesture(tester.getCenter(find.text('Sliver content')));
    await gesture.moveBy(const Offset(0, -120));
    await tester.pump();
    await gesture.up();
    await tester.pump();

    expect(releaseDistances, hasLength(1));
  });

  testWidgets('load more runs on release and ignores concurrent requests',
      (tester) async {
    final request = Completer<void>();
    var loadCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OverscrollFeedback.builder(
            itemCount: 1,
            itemBuilder: (context, index) => const Text('Paged item'),
            reachLimitWidget: const Text('Pull to load'),
            holdTriggerDistance: 20,
            hapticsEnabled: false,
            loadingBuilder: (context, progress) => const Text('Loading page'),
            onLoadMore: () {
              loadCount++;
              return request.future;
            },
          ),
        ),
      ),
    );

    final dragPoint = tester.getCenter(find.text('Paged item'));
    Future<void> pullAndRelease() async {
      final gesture = await tester.startGesture(dragPoint);
      await gesture.moveBy(const Offset(0, -120));
      await tester.pump();
      await gesture.up();
      await tester.pump();
    }

    await pullAndRelease();

    expect(loadCount, 1);
    expect(find.text('Loading page'), findsOneWidget);

    await pullAndRelease();
    expect(loadCount, 1);

    request.complete();
    await tester.pump();

    expect(find.text('Loading page'), findsNothing);
  });

  testWidgets('load more exposes errors and permits retry', (tester) async {
    var loadCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OverscrollFeedback.builder(
            itemCount: 1,
            itemBuilder: (context, index) => const Text('Retry item'),
            reachLimitWidget: const Text('Pull to load'),
            holdTriggerDistance: 20,
            hapticsEnabled: false,
            loadMoreErrorBuilder: (context, error, progress) {
              return Text('Load failed: $error');
            },
            onLoadMore: () async {
              loadCount++;
              throw StateError('network');
            },
          ),
        ),
      ),
    );

    final dragPoint = tester.getCenter(find.text('Retry item'));
    Future<void> pullAndRelease() async {
      final gesture = await tester.startGesture(dragPoint);
      await gesture.moveBy(const Offset(0, -120));
      await tester.pump();
      await gesture.up();
      await tester.pump();
    }

    await pullAndRelease();

    expect(loadCount, 1);
    expect(find.textContaining('Load failed'), findsOneWidget);

    await pullAndRelease();
    expect(loadCount, 2);
  });

  testWidgets('no-more builder replaces end feedback when exhausted',
      (tester) async {
    var loadCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OverscrollFeedback.builder(
            itemCount: 1,
            itemBuilder: (context, index) => const Text('Final item'),
            reachLimitWidget: const Text('Pull to load'),
            holdTriggerDistance: 20,
            hapticsEnabled: false,
            hasMore: false,
            noMoreBuilder: (context, progress) => const Text('All loaded'),
            onLoadMore: () async {
              loadCount++;
            },
          ),
        ),
      ),
    );

    final gesture =
        await tester.startGesture(tester.getCenter(find.text('Final item')));
    await gesture.moveBy(const Offset(0, -120));
    await tester.pump();

    expect(find.text('All loaded', skipOffstage: false), findsOneWidget);

    await gesture.up();
    await tester.pump();
    expect(loadCount, 0);
  });
}
