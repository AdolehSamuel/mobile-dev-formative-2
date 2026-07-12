import 'package:catalyst/app.dart';
import 'package:catalyst/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

late IntegrationTestWidgetsFlutterBinding binding;

Future<void> pumpAWhile(WidgetTester tester, [int ms = 800]) async {
  final DateTime end = DateTime.now().add(Duration(milliseconds: ms));
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
    await Future<void>.delayed(const Duration(milliseconds: 60));
  }
}

Future<bool> waitFor(
  WidgetTester tester,
  Finder finder, {
  int tries = 60,
}) async {
  for (int i = 0; i < tries; i++) {
    await tester.pump(const Duration(milliseconds: 120));
    if (finder.evaluate().isNotEmpty) {
      return true;
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
  return false;
}

Future<void> shoot(WidgetTester tester, String name) async {
  await pumpAWhile(tester, 500);
  await binding.convertFlutterSurfaceToImage();
  await tester.pump();
  await binding.takeScreenshot(name);
}

Future<void> main() async {
  binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('live firebase discovery', (WidgetTester tester) async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await tester.pumpWidget(const ProviderScope(child: CatalystApp()));

    final bool alreadyHome = await waitFor(
      tester,
      find.text('Find your next role'),
      tries: 20,
    );
    if (!alreadyHome) {
      await waitFor(tester, find.text('I already have an account'));
      await tester.tap(find.text('I already have an account'));
      await waitFor(tester, find.byType(TextFormField));

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'catalyst.student@alustudent.com',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Catalyst123',
      );
      await pumpAWhile(tester, 300);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    }

    final bool reachedHome = await waitFor(
      tester,
      find.text('Find your next role'),
    );
    expect(reachedHome, true);
    await shoot(tester, 'fb_01_discover');

    final bool hasOpportunity = await waitFor(
      tester,
      find.text('Flutter Engineering Intern'),
    );
    expect(hasOpportunity, true);
    await tester.tap(find.text('Flutter Engineering Intern').first);

    final bool reachedDetail = await waitFor(
      tester,
      find.text('About the role'),
    );
    expect(reachedDetail, true);
    await shoot(tester, 'fb_02_detail');
  });
}
