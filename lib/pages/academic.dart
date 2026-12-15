import 'package:flutter/material.dart';

import '../components/enquiry_form.dart';
import '../components/site_scaffold.dart';
import '../components/ui.dart';
import '../content/site_content.dart';
import '../theme/app_theme.dart';

class AcademicPage extends StatelessWidget {
  const AcademicPage({super.key});

  @override
  Widget build(BuildContext context) {
    const boardPosters = [
      PosterData(
        icon: Icons.menu_book_rounded,
        title: 'CBSE',
        body: 'Analytical thinking and a strong JEE / NEET foundation.',
        colors: [Color(0xFF2563EB), Color(0xFF172554)],
        tag: 'National',
      ),
      PosterData(
        icon: Icons.auto_stories_rounded,
        title: 'ICSE',
        body: 'Balanced curriculum with a special focus on English.',
        colors: [Color(0xFF059669), Color(0xFF022C22)],
        tag: 'National',
      ),
      PosterData(
        icon: Icons.public_rounded,
        title: 'IB',
        body: 'Inquiry-led learning with IA and Extended Essay support.',
        colors: [Color(0xFF9333EA), Color(0xFF2E1065)],
        tag: 'International',
      ),
      PosterData(
        icon: Icons.account_balance_rounded,
        title: 'State Boards',
        body: 'Regionally relevant teaching across all core subjects.',
        colors: [Color(0xFFEA580C), Color(0xFF431407)],
        tag: 'Regional',
      ),
    ];

    return SiteScaffold(
      children: [
        PageHero(
          eyebrow: 'Academics · Grades 9–12',
          title: 'Mastery, board by board.',
          lead: 'Board-specific coaching with structured learning paths, weekly tests '
              'and the confidence that comes from truly understanding.',
          actions: [
            PillButton(
              label: 'Book a free demo',
              onPressed: () => showEnquirySheet(context),
            ),
            PillButton(
              label: 'See the schedule',
              style: PillStyle.outlineLight,
              onPressed: () => goTo(context, '/schedule'),
            ),
          ],
        ),
        Container(
          color: AppColors.ink,
          padding: const EdgeInsets.only(bottom: 96),
          child: const Rail(
            title: 'Boards we teach',
            subtitle: 'CBSE, ICSE, IB and State boards — each taught the way it examines.',
            items: boardPosters,
          ),
        ),
        Section(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Reveal(
                child: SectionHeader(
                  eyebrow: 'In detail',
                  title: 'Curriculum options for every learner.',
                ),
              ),
              const SizedBox(height: 44),
              Reveal(
                delay: const Duration(milliseconds: 120),
                child: ResponsiveGrid(
                  desktopColumns: 2,
                  children: [
                    for (final b in boards)
                      NotionCard(
                        icon: b.icon,
                        title: b.name,
                        body: b.summary,
                        footer: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final h in b.highlights)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: [
                                    const Icon(Icons.check_rounded,
                                        size: 18, color: AppColors.flame),
                                    const SizedBox(width: 8),
                                    Text(h, style: AppText.label(size: 14)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Section(
          background: AppColors.paperSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Reveal(
                child: SectionHeader(
                  eyebrow: 'How classes run',
                  title: 'Structure that builds confidence.',
                ),
              ),
              const SizedBox(height: 44),
              Reveal(
                delay: const Duration(milliseconds: 120),
                child: ResponsiveGrid(
                  desktopColumns: 4,
                  children: const [
                    NotionCard(
                      icon: Icons.lightbulb_rounded,
                      title: 'Concepts first',
                      body: 'Conceptual understanding and problem-solving before rote practice.',
                    ),
                    NotionCard(
                      icon: Icons.edit_note_rounded,
                      title: 'Regular practice',
                      body: 'Practice sessions and assignments after every topic.',
                    ),
                    NotionCard(
                      icon: Icons.assignment_rounded,
                      title: 'Weekly tests',
                      body: 'Weekly tests and monthly assessments to track progress.',
                    ),
                    NotionCard(
                      icon: Icons.live_help_rounded,
                      title: 'Doubt clearing',
                      body: 'Dedicated time for questions, plus extra focus on weak subjects.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        CtaBand(
          title: 'Ready to take the next step?',
          lead: 'Talk to a counsellor and find the right batch for your child.',
          actions: [
            PillButton(
              label: 'Book a free demo',
              large: true,
              onPressed: () => showEnquirySheet(context),
            ),
            PillButton(
              label: 'View fees',
              style: PillStyle.outlineLight,
              large: true,
              onPressed: () => goTo(context, '/fees'),
            ),
          ],
        ),
      ],
    );
  }
}
