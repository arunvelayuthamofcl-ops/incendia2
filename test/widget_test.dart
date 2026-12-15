import 'package:flutter_test/flutter_test.dart';

import 'package:incendia_webpage/main.dart';
import 'package:incendia_webpage/utils/whatsapp.dart';

void main() {
  group('WhatsApp enquiries', () {
    test('message lists filled fields in bold and skips empty ones', () {
      final message = buildWhatsAppMessage('Hello', {
        'Student': 'Asha',
        'Grade': 'Grade 10',
        'Message': '   ',
      });
      expect(message, 'Hello\n\n*Student:* Asha\n*Grade:* Grade 10');
    });

    test('link targets the Incendia number with the text encoded', () {
      final uri = whatsappUri('Hi & welcome\n*Grade:* 9');
      expect(uri.host, 'wa.me');
      expect(uri.path, '/${SiteInfo.whatsappNumber}');
      expect(uri.queryParameters['text'], 'Hi & welcome\n*Grade:* 9');
    });

    test('link without a message has no text parameter', () {
      expect(whatsappUri().hasQuery, isFalse);
    });
  });

  test('every nav and footer route is registered', () {
    for (final route in [
      '/', '/about', '/values', '/team', '/academics', '/life-skills',
      '/schedule', '/admissions', '/fees', '/faqs', '/gallery', '/careers',
      '/contact',
    ]) {
      expect(appRoutes.containsKey(route), isTrue, reason: route);
    }
  });
}
