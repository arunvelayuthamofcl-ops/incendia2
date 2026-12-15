import 'package:flutter/material.dart';

import '../components/enquiry_form.dart';
import '../components/site_scaffold.dart';
import '../components/ui.dart';
import '../theme/app_theme.dart';
import '../utils/whatsapp.dart';

class AdmissionsFeesPage extends StatelessWidget {
  const AdmissionsFeesPage({super.key});

  @override
  Widget build(BuildContext context) {
    const plans = [
      ('Board Prep', 'CBSE / ICSE', '₹18,000', '3 months', false),
      ('IB Support', 'IB', '₹24,000', '3 months', false),
      ('Life Skills + Entrepreneurship', 'Weekends', '₹9,500', '6 weeks', false),
      ('Full Pathway', 'Academics + Life Skills', '₹42,000', '6 months', true),
    ];

    return SiteScaffold(
      children: [
        const PageHero(
          eyebrow: 'Fees',
          title: 'Simple, transparent pricing.',
          lead: 'Clear fees for every learning pathway.',
        ),
        Section(
          child: Reveal(
            child: ResponsiveGrid(
              desktopColumns: 4,
              children: [
                for (final p in plans)
                  _PlanCard(
                    name: p.$1,
                    audience: p.$2,
                    price: p.$3,
                    duration: p.$4,
                    featured: p.$5,
                  ),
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
                  title: 'Not sure which track fits?',
                  lead: 'Book a free consultation and we’ll share a personalised fee breakdown.',
                  center: true,
                ),
                const SizedBox(height: 28),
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
                      label: 'Ask about fees on WhatsApp',
                      style: PillStyle.outlineDark,
                      large: true,
                      onPressed: () => openWhatsApp(
                        context,
                        'Hi Incendia! Could you share a fee breakdown for my child?',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String name;
  final String audience;
  final String price;
  final String duration;
  final bool featured;

  const _PlanCard({
    required this.name,
    required this.audience,
    required this.price,
    required this.duration,
    required this.featured,
  });

  @override
  Widget build(BuildContext context) {
    final fg = featured ? AppColors.textOnDark : AppColors.text;
    final muted = featured ? AppColors.textOnDarkMuted : AppColors.textMuted;
    return Container(
      constraints: const BoxConstraints(minHeight: 300),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: featured ? AppColors.ink : AppColors.paper,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: featured ? AppColors.ink : AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (featured)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                gradient: AppColors.flameGradient,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text('Most complete', style: AppText.label(color: Colors.white, size: 12)),
            ),
          Text(name, style: AppText.title(color: fg, size: 20)),
          const SizedBox(height: 4),
          Text(audience, style: AppText.body(color: muted, size: 14)),
          const SizedBox(height: 28),
          Text(price, style: AppText.headline(context, color: fg).copyWith(fontSize: 40)),
          const SizedBox(height: 4),
          Text('for $duration', style: AppText.body(color: muted, size: 14)),
          const SizedBox(height: 24),
          PillButton(
            label: 'Enquire',
            style: featured ? PillStyle.flame : PillStyle.outlineDark,
            expand: true,
            onPressed: () => openWhatsApp(
              context,
              "Hi Incendia! I'm interested in the $name programme ($price, $duration).",
            ),
          ),
        ],
      ),
    );
  }
}
