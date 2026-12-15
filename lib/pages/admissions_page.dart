import 'package:flutter/material.dart';

import '../components/enquiry_form.dart';
import '../components/site_scaffold.dart';
import '../components/ui.dart';
import '../theme/app_theme.dart';

class AdmissionsPage extends StatelessWidget {
  const AdmissionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    const steps = [
      ('Send an enquiry', 'Fill in the form below — it opens WhatsApp with your details ready to send.'),
      ('Free demo class', 'Your child attends a demo session and meets the mentors.'),
      ('Assessment', 'A short assessment helps us understand your child’s current level.'),
      ('Begin the journey', 'Pick a batch, attend orientation and start learning.'),
    ];

    return SiteScaffold(
      children: [
        PageHero(
          eyebrow: 'Admissions · Grades 9–12',
          title: 'Joining Incendia is simple.',
          lead: 'Students from CBSE, ICSE, IB and State boards are welcome. Limited '
              'seats keep every batch small.',
          actions: [
            PillButton(
              label: 'Book a free demo',
              onPressed: () => showEnquirySheet(context),
            ),
            PillButton(
              label: 'View fees',
              style: PillStyle.outlineLight,
              onPressed: () => goTo(context, '/fees'),
            ),
          ],
        ),
        Section(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Reveal(
                child: SectionHeader(
                  eyebrow: 'How to apply',
                  title: 'Four steps. No pressure.',
                ),
              ),
              const SizedBox(height: 44),
              Reveal(
                delay: const Duration(milliseconds: 120),
                child: ResponsiveGrid(
                  desktopColumns: 4,
                  children: [
                    for (final (i, s) in steps.indexed) _StepCard(i + 1, s.$1, s.$2),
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
                  eyebrow: 'Why Incendia',
                  title: 'Build confidence. Learn real-life skills. Become future-ready.',
                ),
              ),
              const SizedBox(height: 44),
              Reveal(
                delay: const Duration(milliseconds: 120),
                child: ResponsiveGrid(
                  children: const [
                    NotionCard(icon: Icons.psychology_rounded, title: 'Real-world skills',
                        body: 'Financial literacy, communication and problem-solving.'),
                    NotionCard(icon: Icons.school_rounded, title: 'Expert mentors',
                        body: 'Experienced educators who care deeply about growth.'),
                    NotionCard(icon: Icons.groups_rounded, title: 'Small batches',
                        body: 'Personal attention and peer interaction that matters.'),
                    NotionCard(icon: Icons.volunteer_activism_rounded, title: 'Student-centred',
                        body: 'Interactive, inclusive and empowering by design.'),
                    NotionCard(icon: Icons.eco_rounded, title: 'Holistic development',
                        body: 'Emotional, social and cognitive growth, equally.'),
                    NotionCard(icon: Icons.rocket_launch_rounded, title: 'Future readiness',
                        body: 'Preparation for careers, relationships and adult life.'),
                  ],
                ),
              ),
            ],
          ),
        ),
        Section(
          maxWidth: 860,
          child: Reveal(
            child: Column(
              children: [
                const SectionHeader(
                  eyebrow: 'Enquiry',
                  title: 'Start your enquiry.',
                  lead: 'Takes under a minute. We’ll reply on WhatsApp.',
                  center: true,
                ),
                SizedBox(height: mobile ? 32 : 48),
                const EnquiryCard(
                  title: 'Enquiry / registration',
                  subtitle: 'Fields marked * are required.',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  final int number;
  final String title;
  final String body;

  const _StepCard(this.number, this.title, this.body);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.flameGradient,
            ),
            child: Text('$number', style: AppText.label(color: Colors.white)),
          ),
          const SizedBox(height: 18),
          Text(title, style: AppText.title(size: 19)),
          const SizedBox(height: 8),
          Text(body, style: AppText.body(size: 15)),
        ],
      ),
    );
  }
}
