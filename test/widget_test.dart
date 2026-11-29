// Tests that tap through the app like a user would.
// Run them with: flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jadwali/main.dart';

void main() {
  // use a phone-sized screen (360 x 780)
  void usePhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('demo data, generate, then move to the next schedule', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const MyApp());
    expect(find.text('No courses yet'), findsOneWidget);

    await tester.tap(find.byTooltip('Load demo data'));
    await tester.pumpAndSettle();
    expect(find.text('CSCI 250 - Data Structures'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Generate schedules'), 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generate schedules'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Best schedule'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Best schedule'), findsOneWidget);

    await tester.tap(find.byTooltip('Next schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Schedule 2'), findsOneWidget);
  });

  testWidgets('conflict demo shows the clash and an alternative', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byTooltip('Load conflict demo'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Generate schedules'), 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generate schedules'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('No conflict-free schedule'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('No conflict-free schedule'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Without CSCI 250'), 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Without CSCI 250'));
    await tester.pumpAndSettle();
    expect(find.text('Without CSCI 250'), findsOneWidget); // the banner
    expect(find.text('Best schedule'), findsOneWidget);
  });

  testWidgets('add a course with the dialog', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Add course'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Course code'), 'csci 410');
    await tester.enterText(find.widgetWithText(TextField, 'Course name'), 'Mobile Application');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('CSCI 410 - Mobile Application'), findsOneWidget);
    expect(find.text('No sections yet, add at least one.'), findsOneWidget);
  });
}
