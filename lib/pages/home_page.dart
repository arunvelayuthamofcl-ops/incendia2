import 'package:flutter/material.dart';

import '../components/enquiry_form.dart';
import '../components/site_scaffold.dart';
import '../components/ui.dart';
import '../content/site_content.dart';
import '../theme/app_theme.dart';
import '../utils/whatsapp.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteScaffold(
      children: [
        const _Hero(),
        Container(
          color: AppColors.ink,
          padding: const EdgeInsets.only(bottom: 96),
          child: const Rail(
            title: '12 life skills schools don’t teach',
            subtitle: 'Weekend modules that turn teenagers into capable young adults.',
            items: lifeSkills,
          ),
        ),
        const _Statement(),
        const _HowItWorks(),
        const _Boards(),
        const _FaqPreview(),
        const _EnquirySection(),
      ],
    );
  }
}

class _Hero extends StatefulWidget {
  const _Hero();

  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..forward();

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  Widget _stagger(double start, Widget child) {
    final anim = CurvedAnimation(
      parent: _intro,
      curve: Interval(start, (start + 0.5).clamp(0, 1), curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(anim),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final mobile = size.width < Breakpoints.mobile;
    final display = AppText.display(context, color: AppColors.textOnDark);

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: mobile ? 640 : size.height.clamp(680, 980)),
      color: AppColors.ink,
      child: Stack(
        children: [
          const FlameGlow(alignment: Alignment(0, 1.9), size: 1300, opacity: 0.5),
          const FlameGlow(alignment: Alignment(1.4, -1.4), size: 700, opacity: 0.18),
          Section(
            background: Colors.transparent,
            verticalPadding: 0,
            child: Padding(
              padding: EdgeInsets.only(top: mobile ? 140 : 210, bottom: mobile ? 72 : 120),
              child: Column(
                children: [
                  _stagger(
                    0,
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                      ),
                      child: Text(
                        'Grades 9–12  ·  ${SiteInfo.area}',
                        style: AppText.label(color: AppColors.textOnDarkMuted, size: 13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _stagger(
                    0.1,
                    Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(text: 'Where every spark\nfinds its '),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.baseline,
                            baseline: TextBaseline.alphabetic,
                            child: ShaderMask(
                              shaderCallback: (r) =>
                                  AppColors.flameGradient.createShader(r),
                              child: Text('flame.',
                                  style: display.copyWith(color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: display,
                    ),
                  ),
                  const SizedBox(height: 26),
                  _stagger(
                    0.25,
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Text(
                        'Board-focused academics on weekdays. Real-world life skills on '
                        'weekends. Small batches and mentors who know every student by name.',
                        textAlign: TextAlign.center,
                        style: AppText.lead(context, color: AppColors.textOnDarkMuted),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  _stagger(
                    0.35,
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        PillButton(
                          label: 'Book a free demo',
                          large: true,
                          onPressed: () => showEnquirySheet(context),
                        ),
                        PillButton(
                          label: 'Explore programmes',
                          style: PillStyle.outlineLight,
                          large: true,
                          icon: Icons.arrow_forward_rounded,
                          onPressed: () => goTo(context, '/academics'),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: mobile ? 56 : 88),
                  _stagger(0.5, const _FactStrip()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FactStrip extends StatelessWidget {
  const _FactStrip();

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    const facts = [
      ('9–12', 'Grades'),
      ('4', 'Boards'),
      ('12', 'Life-skill modules'),
      ('2020', 'Teaching since'),
    ];
    final items = [
      for (final f in facts)
        SizedBox(
          width: mobile ? 150 : 220,
          child: Column(
            children: [
              Text(f.$1,
                  style: AppText.title(color: Colors.white, size: mobile ? 30 : 40)),
              const SizedBox(height: 6),
              Text(
                f.$2,
                textAlign: TextAlign.center,
                style: AppText.body(color: AppColors.textOnDarkMuted, size: 13),
              ),
            ],
          ),
        ),
    ];
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 28,
      children: items,
    );
  }
}

class _Statement extends StatelessWidget {
  const _Statement();

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    final style = AppText.display(context).copyWith(fontSize: mobile ? 38 : 72);
    return Section(
      child: Reveal(
        child: Column(
          children: [
            Text('Marks open doors.', textAlign: TextAlign.center, style: style),
            ShaderMask(
              shaderCallback: (r) => AppColors.flameGradient.createShader(r),
              child: Text(
                'Mindset shapes destinies.',
                textAlign: TextAlign.center,
                style: style.copyWith(color: Colors.white),
              ),
            ),
            const SizedBox(height: 28),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Text(
                'At Incendia we teach students how to solve equations — and how to '
                'speak with clarity, think with depth and grow with integrity.',
                textAlign: TextAlign.center,
                style: AppText.lead(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    return Section(
      background: AppColors.paperSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Reveal(
            child: SectionHeader(
              eyebrow: 'How it works',
              title: 'A week at Incendia.',
              lead: 'Two tracks that fit around school, designed to work together.',
            ),
          ),
          const SizedBox(height: 48),
          Reveal(
            delay: const Duration(milliseconds: 120),
            child: ResponsiveGrid(
              desktopColumns: 4,
              children: [
                NotionCard(
                  icon: Icons.menu_book_rounded,
                  title: 'Weekdays: Academics',
                  body: 'Board-specific coaching in Maths, Sciences and more, with weekly tests and doubt-clearing.',
                  footer: _TextLink('See academics', () => goTo(context, '/academics')),
                ),
                NotionCard(
                  icon: Icons.eco_rounded,
                  title: 'Weekends: Life Skills',
                  body: 'Hands-on modules on money, communication, well-being and careers.',
                  footer: _TextLink('See all 12 modules', () => goTo(context, '/life-skills')),
                ),
                const NotionCard(
                  icon: Icons.groups_rounded,
                  title: 'Small batches',
                  body: 'Every student is seen and every question matters. No one hides at the back.',
                ),
                const NotionCard(
                  icon: Icons.trending_up_rounded,
                  title: 'Progress you can see',
                  body: 'Monthly assessments, regular parent updates and parent–teacher meetings.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TextLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _TextLink(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: AppText.label(color: AppColors.flame, size: 14)),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.flame),
          ],
        ),
      ),
    );
  }
}

class _Boards extends StatelessWidget {
  const _Boards();

  @override
  Widget build(BuildContext context) {
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Reveal(
            child: SectionHeader(
              eyebrow: 'Academics',
              title: 'Every board. One standard.',
              lead: 'Coaching built around how each board teaches and examines.',
            ),
          ),
          const SizedBox(height: 48),
          Reveal(
            delay: const Duration(milliseconds: 120),
            child: ResponsiveGrid(
              desktopColumns: 4,
              children: [
                for (final b in boards)
                  NotionCard(
                    icon: b.icon,
                    title: b.name,
                    body: b.summary,
                    footer: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [for (final h in b.highlights) _Tag(h)],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  const _Tag(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.paperSoft,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Text(text, style: AppText.label(size: 12, color: AppColors.textMuted)),
    );
  }
}

class _FaqPreview extends StatelessWidget {
  const _FaqPreview();

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    final header = SectionHeader(
      eyebrow: 'FAQs',
      title: 'Questions parents ask.',
      lead: mobile ? null : 'Can’t find your answer? Message us on WhatsApp.',
    );
    final list = Column(
      children: [
        for (final f in faqs.take(4)) FaqToggle(question: f.q, answer: f.a),
        const SizedBox(height: 20),
        Align(
          alignment: Alignment.centerLeft,
          child: _TextLink('All FAQs', () => goTo(context, '/faqs')),
        ),
      ],
    );
    return Section(
      background: AppColors.paperSoft,
      child: Reveal(
        child: mobile
            ? Column(children: [header, const SizedBox(height: 32), list])
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: header),
                  const SizedBox(width: 64),
                  Expanded(flex: 3, child: list),
                ],
              ),
      ),
    );
  }
}

class _EnquirySection extends StatelessWidget {
  const _EnquirySection();

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context) || Breakpoints.isTablet(context);
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          eyebrow: 'Get started',
          title: 'Come see it for yourself.',
          lead: 'Book a free demo class. Meet the mentors, sit in on a session and '
              'decide with no pressure.',
        ),
        const SizedBox(height: 28),
        _ContactRow(
          icon: Icons.chat_rounded,
          label: 'WhatsApp us',
          value: SiteInfo.phoneDisplay,
          onTap: () => openWhatsApp(context),
        ),
        _ContactRow(
          icon: Icons.call_rounded,
          label: 'Call',
          value: SiteInfo.phoneDisplay,
          onTap: () => openExternal(context, SiteInfo.phoneUri),
        ),
        _ContactRow(
          icon: Icons.place_rounded,
          label: 'Visit',
          value: SiteInfo.area,
          onTap: () => openExternal(context, SiteInfo.mapsUrl),
        ),
      ],
    );
    return Section(
      child: Reveal(
        child: mobile
            ? Column(children: [intro, const SizedBox(height: 40), const EnquiryCard()])
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: intro),
                  const SizedBox(width: 64),
                  const Expanded(flex: 5, child: EnquiryCard()),
                ],
              ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.paperSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.hairline),
              ),
              child: Icon(icon, size: 20, color: AppColors.text),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.body(size: 13)),
                Text(value, style: AppText.label()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
