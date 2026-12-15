import 'package:flutter/material.dart';

import '../components/enquiry_form.dart';
import '../components/site_scaffold.dart';
import '../components/ui.dart';
import '../theme/app_theme.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    final para = AppText.lead(context, color: AppColors.text)
        .copyWith(fontSize: mobile ? 19 : 24, height: 1.55);

    return SiteScaffold(
      children: [
        PageHero(
          eyebrow: 'Our story',
          title: 'The spark behind Incendia.',
          lead: 'Built by educators, mentors and parents who believe real learning '
              'goes beyond finishing the syllabus.',
          actions: [
            PillButton(label: 'Meet the team', onPressed: () => goTo(context, '/team')),
            PillButton(
              label: 'Our values',
              style: PillStyle.outlineLight,
              onPressed: () => goTo(context, '/values'),
            ),
          ],
        ),
        Section(
          maxWidth: 760,
          child: Reveal(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'In every child lies a spark — a quiet curiosity, a restless question, '
                  'a flicker of confidence waiting to ignite. But in crowded classrooms '
                  'and exam-driven systems, that spark is often overlooked.',
                  style: para,
                ),
                const SizedBox(height: 28),
                Text(
                  'At Incendia, we exist to protect that spark. To fan it. To turn it into '
                  'a steady flame of understanding, clarity and purpose. We’re '
                  'reimagining what tuition means.',
                  style: para.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 28),
                Text(
                  'We started as educators, mentors and parents who believed that real '
                  'learning goes beyond finishing the syllabus. It’s about mastering '
                  'fundamentals, building the confidence to ask “why”, and learning '
                  'skills that last a lifetime — not just till the next test.',
                  style: AppText.body(size: 18),
                ),
              ],
            ),
          ),
        ),
        Section(
          background: AppColors.paperSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Reveal(
                child: SectionHeader(
                  eyebrow: 'What we’ve grown into',
                  title: 'From one classroom to a learning community.',
                ),
              ),
              const SizedBox(height: 44),
              Reveal(
                delay: const Duration(milliseconds: 120),
                child: ResponsiveGrid(
                  children: const [
                    NotionCard(
                      icon: Icons.account_balance_rounded,
                      title: 'Every major board',
                      body: 'CBSE, ICSE, IB and State boards, taught the way each one examines.',
                    ),
                    NotionCard(
                      icon: Icons.school_rounded,
                      title: 'Grades 9 to 12',
                      body: 'The years that shape board results, college choices and confidence.',
                    ),
                    NotionCard(
                      icon: Icons.balance_rounded,
                      title: 'Academics + life skills',
                      body: 'Excellence in exams, balanced with the skills to thrive after them.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Section(
          child: Reveal(
            child: Column(
              children: [
                Text(
                  '“Whether your child dreams of becoming a scientist, an artist, a doctor '
                  'or an innovator — we’re here to walk with them.”',
                  textAlign: TextAlign.center,
                  style: AppText.headline(context).copyWith(fontSize: mobile ? 26 : 40),
                ),
                const SizedBox(height: 20),
                Text(
                  'Where every student is seen, every question matters, and every spark finds its flame.',
                  textAlign: TextAlign.center,
                  style: AppText.lead(context),
                ),
              ],
            ),
          ),
        ),
        CtaBand(
          title: 'Meet us in person.',
          lead: 'Book a free demo class and see how we teach.',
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
