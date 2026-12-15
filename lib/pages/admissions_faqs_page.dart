import 'package:flutter/material.dart';

import '../components/site_scaffold.dart';
import '../components/ui.dart';
import '../content/site_content.dart';
import '../theme/app_theme.dart';
import '../utils/whatsapp.dart';

class AdmissionsFaqsPage extends StatelessWidget {
  const AdmissionsFaqsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteScaffold(
      children: [
        const PageHero(
          eyebrow: 'FAQs',
          title: 'Questions, answered.',
          lead: 'The things parents ask us most about joining Incendia.',
        ),
        Section(
          maxWidth: 820,
          child: Reveal(
            child: Column(
              children: [
                for (final f in faqs) FaqToggle(question: f.q, answer: f.a),
              ],
            ),
          ),
        ),
        Section(
          background: AppColors.paperSoft,
          maxWidth: 760,
          child: Reveal(
            child: Column(
              children: [
                const SectionHeader(
                  title: 'Still have a question?',
                  lead: 'Message us — a real person will reply.',
                  center: true,
                ),
                const SizedBox(height: 28),
                PillButton(
                  label: 'Ask on WhatsApp',
                  icon: Icons.chat_rounded,
                  style: PillStyle.whatsapp,
                  large: true,
                  onPressed: () => openWhatsApp(
                    context,
                    'Hi Incendia! I have a question about admissions.',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
