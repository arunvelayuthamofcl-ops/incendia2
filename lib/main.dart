import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'pages/about_page.dart';
import 'pages/about_team_page.dart';
import 'pages/about_values_page.dart';
import 'pages/academic.dart';
import 'pages/admissions_faqs_page.dart';
import 'pages/admissions_fees_page.dart';
import 'pages/admissions_page.dart';
import 'pages/careers_page.dart';
import 'pages/contact_us_page.dart';
import 'pages/gallery_page.dart';
import 'pages/home_page.dart';
import 'pages/life_skills_page.dart';
import 'pages/schedule_page.dart';
import 'theme/app_theme.dart';

void main() {
  // Clean URLs (incendia.in/about instead of incendia.in/#/about).
  usePathUrlStrategy();
  runApp(const IncendiaApp());
}

const _titleSuffix = 'Incendia · Tuition + Life Skills, Grades 9–12, Bengaluru';

final Map<String, ({String title, WidgetBuilder builder})> appRoutes = {
  '/': (title: _titleSuffix, builder: (_) => const HomePage()),
  '/about': (title: 'Our Story · Incendia', builder: (_) => const AboutUsPage()),
  '/values': (title: 'Our Values · Incendia', builder: (_) => const AboutValuesPage()),
  '/team': (title: 'Our Team · Incendia', builder: (_) => const AboutTeamPage()),
  '/academics': (title: 'Academics · Incendia', builder: (_) => const AcademicPage()),
  '/life-skills': (title: 'Life Skills · Incendia', builder: (_) => const LifeSkillsPage()),
  '/schedule': (title: 'Schedule · Incendia', builder: (_) => const SchedulePage()),
  '/admissions': (title: 'Admissions · Incendia', builder: (_) => const AdmissionsPage()),
  '/fees': (title: 'Fees · Incendia', builder: (_) => const AdmissionsFeesPage()),
  '/faqs': (title: 'FAQs · Incendia', builder: (_) => const AdmissionsFaqsPage()),
  '/gallery': (title: 'Gallery · Incendia', builder: (_) => const GalleryPage()),
  '/careers': (title: 'Careers · Incendia', builder: (_) => const CareersPage()),
  '/contact': (title: 'Contact · Incendia', builder: (_) => const ContactUsPage()),
};

/// Old links that may already be shared or indexed.
const _aliases = {
  '/academic': '/academics',
  '/program': '/academics',
  '/lifeskills': '/life-skills',
};

class IncendiaApp extends StatelessWidget {
  const IncendiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: _titleSuffix,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      onGenerateRoute: (settings) {
        var name = settings.name ?? '/';
        if (name.length > 1 && name.endsWith('/')) {
          name = name.substring(0, name.length - 1);
        }
        name = _aliases[name] ?? name;
        final route = appRoutes[name] ?? appRoutes['/']!;
        final resolvedName = appRoutes.containsKey(name) ? name : '/';
        return PageRouteBuilder(
          settings: RouteSettings(name: resolvedName, arguments: settings.arguments),
          transitionDuration: const Duration(milliseconds: 320),
          reverseTransitionDuration: const Duration(milliseconds: 220),
          pageBuilder: (context, _, __) => Title(
            title: route.title,
            color: AppColors.flame,
            child: route.builder(context),
          ),
          transitionsBuilder: (context, animation, _, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.015), end: Offset.zero)
                    .animate(curved),
                child: child,
              ),
            );
          },
        );
      },
    );
  }
}
