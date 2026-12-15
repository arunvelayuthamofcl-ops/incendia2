import 'package:flutter/material.dart';

import '../components/enquiry_form.dart';
import '../components/site_scaffold.dart';
import '../components/ui.dart';
import '../content/site_content.dart';
import '../theme/app_theme.dart';

class LifeSkillsPage extends StatelessWidget {
  const LifeSkillsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteScaffold(
      children: [
        PageHero(
          eyebrow: 'Life skills · Weekends',
          title: 'Skills for the real world.',
          lead: 'Twelve hands-on modules in critical thinking, communication, money and '
              'well-being — the things school rarely has time for.',
          actions: [
            PillButton(
              label: 'Book a free demo',
              onPressed: () => showEnquirySheet(context),
            ),
          ],
        ),
        Container(
          color: AppColors.ink,
          padding: const EdgeInsets.only(bottom: 96),
          child: const Rail(
            title: 'Top 12 modules',
            subtitle: 'Hover or tap a card to see what’s covered.',
            items: lifeSkills,
          ),
        ),
        Section(
          background: AppColors.paperSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Reveal(
                child: SectionHeader(
                  eyebrow: 'All modules',
                  title: 'What your child will learn.',
                ),
              ),
              const SizedBox(height: 44),
              Reveal(
                delay: const Duration(milliseconds: 120),
                child: ResponsiveGrid(
                  children: [
                    for (final s in lifeSkills)
                      NotionCard(icon: s.icon, title: s.title, body: s.body),
                  ],
                ),
              ),
            ],
          ),
        ),
        CtaBand(
          title: 'Interested in life skills?',
          lead: 'Join a weekend session and see the difference for yourself.',
          actions: [
            PillButton(
              label: 'Book a free demo',
              large: true,
              onPressed: () => showEnquirySheet(context),
            ),
          ],
        ),
      ],
    );
  }
}
