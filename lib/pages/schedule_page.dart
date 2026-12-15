import 'package:flutter/material.dart';

import '../components/enquiry_form.dart';
import '../components/site_scaffold.dart';
import '../components/ui.dart';
import '../theme/app_theme.dart';
import '../utils/whatsapp.dart';

class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    const batches = [
      (Icons.wb_twilight_rounded, 'Morning batch', '8:00 AM – 12:00 PM',
          'For early risers with fresh minds ready to learn.'),
      (Icons.wb_sunny_rounded, 'Afternoon batch', '1:00 PM – 5:00 PM',
          'For students comfortable with afternoon sessions.'),
      (Icons.dark_mode_rounded, 'Evening batch', '6:00 PM – 9:00 PM',
          'Fits neatly after school hours.'),
      (Icons.calendar_month_rounded, 'Weekend classes', 'Saturday & Sunday',
          'Life-skills modules plus revision and practice batches.'),
    ];

    return SiteScaffold(
      children: [
        const PageHero(
          eyebrow: 'Schedule',
          title: 'Timings that fit your week.',
          lead: 'Flexible batches around school, with weekends for life skills and revision.',
        ),
        Section(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Reveal(
                child: SectionHeader(
                  eyebrow: 'Batches',
                  title: 'Choose what works for you.',
                ),
              ),
              const SizedBox(height: 44),
              Reveal(
                delay: const Duration(milliseconds: 120),
                child: ResponsiveGrid(
                  desktopColumns: 4,
                  children: [
                    for (final b in batches)
                      NotionCard(
                        icon: b.$1,
                        title: b.$2,
                        body: b.$4,
                        footer: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.flame.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            b.$3,
                            style: AppText.label(color: AppColors.flame, size: 13),
                          ),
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
                  eyebrow: 'Good to know',
                  title: 'Built around your child.',
                ),
              ),
              const SizedBox(height: 44),
              Reveal(
                delay: const Duration(milliseconds: 120),
                child: ResponsiveGrid(
                  children: const [
                    NotionCard(icon: Icons.groups_rounded, title: 'Small class sizes',
                        body: 'Personal attention in every session.'),
                    NotionCard(icon: Icons.replay_rounded, title: 'Make-up classes',
                        body: 'Missed a session? We help you catch up.'),
                    NotionCard(icon: Icons.laptop_mac_rounded, title: 'Online and offline',
                        body: 'Join in person or live online.'),
                    NotionCard(icon: Icons.insights_rounded, title: 'Progress tracking',
                        body: 'Regular parent updates and parent–teacher meetings.'),
                    NotionCard(icon: Icons.track_changes_rounded, title: 'Weak-subject focus',
                        body: 'Extra attention where your child needs it most.'),
                    NotionCard(icon: Icons.co_present_rounded, title: 'Experienced teachers',
                        body: 'Qualified mentors who care about understanding.'),
                  ],
                ),
              ),
            ],
          ),
        ),
        CtaBand(
          title: 'Need help choosing a batch?',
          lead: 'Our counsellors will find a schedule that fits your child.',
          actions: [
            PillButton(
              label: 'Book a free demo',
              large: true,
              onPressed: () => showEnquirySheet(context),
            ),
            PillButton(
              label: 'Ask on WhatsApp',
              style: PillStyle.outlineLight,
              large: true,
              onPressed: () => openWhatsApp(
                context,
                'Hi Incendia! Could you help me choose the right batch timing?',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
