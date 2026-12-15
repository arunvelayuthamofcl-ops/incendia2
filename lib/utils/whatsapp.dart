import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Contact details used across the site.
class SiteInfo {
  SiteInfo._();

  /// WhatsApp / phone number in international format, digits only.
  static const whatsappNumber = '916361596877';
  static const phoneDisplay = '+91 63615 96877';
  static const phoneUri = 'tel:+916361596877';
  static const mapsUrl = 'https://maps.app.goo.gl/m6bMEkJgmfFU8QcBA';
  static const area = 'Indiranagar, Bengaluru';
}

/// Builds a wa.me link that opens a chat with [SiteInfo.whatsappNumber]
/// with [message] already typed in.
Uri whatsappUri([String message = '']) {
  final path = '/${SiteInfo.whatsappNumber}';
  if (message.isEmpty) return Uri.https('wa.me', path);
  return Uri.https('wa.me', path, {'text': message});
}

/// Formats labelled fields as a WhatsApp message. Empty values are skipped,
/// and `*bold*` is WhatsApp's own markup.
String buildWhatsAppMessage(String heading, Map<String, String> fields) {
  final lines = <String>[heading, ''];
  fields.forEach((label, value) {
    final v = value.trim();
    if (v.isNotEmpty) lines.add('*$label:* $v');
  });
  return lines.join('\n');
}

/// Opens WhatsApp with [message]. Returns false (and shows a snackbar with
/// the number) if nothing could be opened.
Future<bool> openWhatsApp(BuildContext context, [String message = '']) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  bool opened = false;
  try {
    opened = await launchUrl(
      whatsappUri(message),
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  } catch (_) {
    opened = false;
  }
  if (!opened) {
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          'Could not open WhatsApp. Please message us on ${SiteInfo.phoneDisplay}.',
        ),
      ),
    );
  }
  return opened;
}

Future<void> openExternal(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  bool opened = false;
  try {
    opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  } catch (_) {
    opened = false;
  }
  if (!opened) {
    messenger?.showSnackBar(
      SnackBar(content: Text('Could not open $url')),
    );
  }
}
