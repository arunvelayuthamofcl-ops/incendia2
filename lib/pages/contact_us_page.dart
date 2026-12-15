import 'package:flutter/material.dart';

import '../components/enquiry_form.dart';
import '../components/site_scaffold.dart';
import '../components/ui.dart';
import '../theme/app_theme.dart';
import '../utils/whatsapp.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    final cards = [
      _ContactCard(
        icon: Icons.chat_rounded,
        title: 'WhatsApp',
        value: SiteInfo.phoneDisplay,
        note: 'Fastest way to reach us',
        action: 'Start chat',
        onTap: () => openWhatsApp(
          context,
          "Hi Incendia! I'd like to know more about your programmes.",
        ),
      ),
      _ContactCard(
        icon: Icons.call_rounded,
        title: 'Call',
        value: SiteInfo.phoneDisplay,
        note: 'Talk to a counsellor',
        action: 'Call now',
        onTap: () => openExternal(context, SiteInfo.phoneUri),
      ),
      _ContactCard(
        icon: Icons.place_rounded,
        title: 'Visit',
        value: SiteInfo.area,
        note: 'Drop by for a centre visit',
        action: 'Open in Maps',
        onTap: () => openExternal(context, SiteInfo.mapsUrl),
      ),
    ];

    return SiteScaffold(
      children: [
        const PageHero(
          eyebrow: 'Contact',
          title: 'Let’s talk.',
          lead: 'Questions about batches, boards or fees? We’re here to help.',
        ),
        Section(
          child: Reveal(child: ResponsiveGrid(children: cards)),
        ),
        Section(
          background: AppColors.paperSoft,
          maxWidth: 860,
          child: Reveal(
            child: Column(
              children: [
                const SectionHeader(
                  eyebrow: 'Enquiry',
                  title: 'Prefer to write it down?',
                  lead: 'Send us the details and we’ll reply on WhatsApp.',
                  center: true,
                ),
                SizedBox(height: mobile ? 32 : 48),
                const EnquiryCard(title: 'Send an enquiry'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String note;
  final String action;
  final VoidCallback onTap;

  const _ContactCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.note,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NotionCard(
      icon: icon,
      title: title,
      body: '$value\n$note',
      footer: PillButton(
        label: action,
        style: PillStyle.outlineDark,
        onPressed: onTap,
      ),
    );
  }
}
