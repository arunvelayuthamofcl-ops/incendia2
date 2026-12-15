import 'package:flutter/material.dart';

import '../components/site_scaffold.dart';
import '../components/ui.dart';
import '../theme/app_theme.dart';

class AboutTeamPage extends StatelessWidget {
  const AboutTeamPage({super.key});

  @override
  Widget build(BuildContext context) {
    const team = [
      ('Isha A.', 'Founder & Academic Lead',
          'Drives curriculum design across CBSE, ICSE and IB with a focus on clarity and rigour.',
          [Color(0xFFF97316), Color(0xFFEF4444)]),
      ('Arjun M.', 'Life Skills & Entrepreneurship Coach',
          'Guides students on communication, critical thinking and building real-world projects.',
          [Color(0xFF6366F1), Color(0xFF7C3AED)]),
      ('Priya S.', 'Student Success Mentor',
          'Partners with families to personalise learning plans and track progress.',
          [Color(0xFF0EA5E9), Color(0xFF14B8A6)]),
    ];

    return SiteScaffold(
      children: [
        const PageHero(
          eyebrow: 'Our team',
          title: 'Mentors, coaches and cheerleaders.',
          lead: 'Built by educators, mentors and parents — here to guide every '
              'student, academically and beyond.',
        ),
        Section(
          child: Reveal(
            child: ResponsiveGrid(
              children: [
                for (final m in team) _MemberCard(m.$1, m.$2, m.$3, m.$4),
              ],
            ),
          ),
        ),
        CtaBand(
          title: 'Want to teach with us?',
          lead: 'We’re always looking for educators who care about more than marks.',
          actions: [
            PillButton(
              label: 'See careers',
              large: true,
              onPressed: () => goTo(context, '/careers'),
            ),
          ],
        ),
      ],
    );
  }
}

class _MemberCard extends StatelessWidget {
  final String name;
  final String role;
  final String bio;
  final List<Color> colors;

  const _MemberCard(this.name, this.role, this.bio, this.colors);

  @override
  Widget build(BuildContext context) {
    final initials = name.split(' ').map((p) => p[0]).join();
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                initials,
                style: AppText.display(context, color: Colors.white)
                    .copyWith(fontSize: 72),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppText.title()),
                const SizedBox(height: 4),
                Text(role, style: AppText.label(color: AppColors.flame, size: 14)),
                const SizedBox(height: 12),
                Text(bio, style: AppText.body(size: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
