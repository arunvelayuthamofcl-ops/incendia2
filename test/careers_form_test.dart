import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:incendia_webpage/pages/careers_page.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _RecordingLauncher extends Fake
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform {
  final launched = <String>[];

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    return true;
  }
}

void main() {
  testWidgets('careers application opens WhatsApp with the applicant details',
      (tester) async {
    final launcher = _RecordingLauncher();
    UrlLauncherPlatform.instance = launcher;
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: CareersPage()));
    await tester.pumpAndSettle();

    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Future<void> type(String label, String value) async {
      final f = find.widgetWithText(TextFormField, label);
      await tester.ensureVisible(f);
      await tester.enterText(f, value);
    }

    // Submitting empty shows errors and opens nothing.
    await tap(find.text('Send application on WhatsApp'));
    expect(launcher.launched, isEmpty);
    expect(find.text('Please select at least one option'), findsNWidgets(3));

    await type('Full name *', 'Meera K');
    await type('Mobile number *', '9876543210');
    await type('Email *', 'meera@example.com');
    await type('Teaching experience *', '3 years');
    await type('Qualification *', 'MSc Physics');
    await tap(find.text('Physics'));
    await tap(find.text('Grade 11'));
    await tap(find.text('CBSE'));
    await tap(find.text('Yes'));
    await tap(find.text('Send application on WhatsApp'));

    expect(launcher.launched, hasLength(1));
    final text = Uri.parse(launcher.launched.single).queryParameters['text']!;
    expect(text, contains('*Name:* Meera K'));
    expect(text, contains('*Email:* meera@example.com'));
    expect(text, contains('*Subjects:* Physics'));
    expect(text, contains('*Grades:* Grade 11'));
    expect(text, contains('*Boards:* CBSE'));
    expect(text, contains('*Qualification:* MSc Physics'));
    expect(text, contains('(Mon–Fri, 6–9 PM):* Yes'));
  });
}
