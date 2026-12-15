import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:incendia_webpage/components/enquiry_form.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _RecordingLauncher extends Fake
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform {
  final launched = <String>[];

  @override
  Future<bool> canLaunch(String url) async => true;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    return true;
  }
}

void main() {
  late _RecordingLauncher launcher;

  setUp(() {
    launcher = _RecordingLauncher();
    UrlLauncherPlatform.instance = launcher;
  });

  Future<void> pumpForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: EnquiryForm())),
      ),
    );
  }

  Future<void> pick(WidgetTester tester, String field, String option) async {
    await tester.tap(find.text(field));
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  testWidgets('does not open WhatsApp until required fields are filled',
      (tester) async {
    await pumpForm(tester);
    await tester.tap(find.text('Send enquiry on WhatsApp'));
    await tester.pumpAndSettle();

    expect(launcher.launched, isEmpty);
    expect(find.text('Required'), findsWidgets);
  });

  testWidgets('opens WhatsApp with every answer in the message', (tester) async {
    await pumpForm(tester);

    await tester.enterText(
        find.widgetWithText(TextFormField, "Student's name *"), 'Asha');
    await tester.enterText(
        find.widgetWithText(TextFormField, "Parent's name *"), 'Ravi');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Mobile number *'), '98765 43210');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Subjects (e.g. Maths, Physics)'),
        'Maths');
    await pick(tester, 'Grade *', 'Grade 10');
    await pick(tester, 'Board *', 'ICSE');
    await tester.tap(find.text('Weekends'));
    await tester.pump();

    await tester.tap(find.text('Send enquiry on WhatsApp'));
    await tester.pumpAndSettle();

    expect(launcher.launched, hasLength(1));
    final uri = Uri.parse(launcher.launched.single);
    expect(uri.host, 'wa.me');
    expect(uri.path, '/916361596877');
    final text = uri.queryParameters['text']!;
    expect(text, startsWith("Hi Incendia! I'd like to enquire about admission."));
    expect(text, contains('*Interested in:* Free demo class'));
    expect(text, contains('*Student:* Asha'));
    expect(text, contains('*Grade:* Grade 10'));
    expect(text, contains('*Board:* ICSE'));
    expect(text, contains('*Parent:* Ravi'));
    expect(text, contains('*Phone:* 98765 43210'));
    expect(text, contains('*Preferred timing:* Weekends'));
    expect(text, contains('*Subjects:* Maths'));
    expect(text, isNot(contains('*Message:*')));
  });
}
