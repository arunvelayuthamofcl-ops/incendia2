import 'package:flutter/material.dart';

import '../components/enquiry_form.dart';
import '../components/site_scaffold.dart';
import '../components/ui.dart';
import '../theme/app_theme.dart';

class AboutValuesPage extends StatelessWidget {
  const AboutValuesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    const values = [
      ('01', 'Every student is seen.',
          'Small batches mean no one hides at the back. Mentors know each student’s strengths, gaps and goals.'),
      ('02', 'Every question matters.',
          'Asking “why” is encouraged, never judged. Curiosity is where understanding begins.'),
      ('03', 'Every spark finds its flame.',
          'We help each student find what they’re good at and build the confidence to pursue it.'),
      ('04', 'Marks open doors. Mindset shapes destinies.',
          'We care about results, and about the person who earns them.'),
    ];

    return SiteScaffold(
      children: [
        const PageHero(
          eyebrow: 'Our values',
          title: 'What we stand for.',
          lead: 'Trusted by parents. Loved by students. Four ideas guide everything we do.',
        ),
        Section(
          maxWidth: 920,
          child: Column(
            children: [
              for (final (i, v) in values.indexed)
                Reveal(
                  delay: Duration(milliseconds: 80 * i),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: mobile ? 32 : 48),
                    decoration: BoxDecoration(
                      border: Border(
                        top: i == 0
                            ? BorderSide.none
                            : const BorderSide(color: AppColors.hairline),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: mobile ? 48 : 110,
                          child: ShaderMask(
                            shaderCallback: (r) => AppColors.flameGradient.createShader(r),
                            child: Text(
                              v.$1,
                              style: AppText.title(color: Colors.white, size: mobile ? 22 : 34),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(v.$2,
                                  style: AppText.headline(context)
                                      .copyWith(fontSize: mobile ? 26 : 40)),
                              const SizedBox(height: 12),
                              Text(v.$3, style: AppText.lead(context)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        CtaBand(
          title: 'See our values in a real class.',
          lead: 'Book a free demo — no pressure, no commitment.',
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
