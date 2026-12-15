import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/whatsapp.dart';
import 'enquiry_form.dart';
import 'ui.dart';

class NavLink {
  final String label;
  final String route;
  const NavLink(this.label, this.route);
}

const primaryNav = [
  NavLink('About', '/about'),
  NavLink('Academics', '/academics'),
  NavLink('Life Skills', '/life-skills'),
  NavLink('Schedule', '/schedule'),
  NavLink('Admissions', '/admissions'),
  NavLink('Fees', '/fees'),
  NavLink('Contact', '/contact'),
];

const _footerColumns = {
  'Learn': [
    NavLink('Academics', '/academics'),
    NavLink('Life Skills', '/life-skills'),
    NavLink('Schedule', '/schedule'),
  ],
  'Admissions': [
    NavLink('How to apply', '/admissions'),
    NavLink('Fees', '/fees'),
    NavLink('FAQs', '/faqs'),
  ],
  'Incendia': [
    NavLink('Our story', '/about'),
    NavLink('Our values', '/values'),
    NavLink('Our team', '/team'),
    NavLink('Gallery', '/gallery'),
    NavLink('Careers', '/careers'),
    NavLink('Contact', '/contact'),
  ],
};

void goTo(BuildContext context, String route) {
  final current = ModalRoute.of(context)?.settings.name;
  if (current == route) return;
  if (route == '/') {
    Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
  } else {
    Navigator.of(context).pushNamed(route);
  }
}

/// Page frame shared by every page: floating glass navbar, scrolling
/// content, footer and a floating WhatsApp button.
///
/// When [darkTop] is true the navbar starts transparent with white text
/// (for pages that open on a dark hero) and turns frosted on scroll.
class SiteScaffold extends StatefulWidget {
  final List<Widget> children;
  final bool darkTop;

  const SiteScaffold({super.key, required this.children, this.darkTop = true});

  @override
  State<SiteScaffold> createState() => _SiteScaffoldState();
}

class _SiteScaffoldState extends State<SiteScaffold> {
  final _scroll = ScrollController();
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final s = _scroll.offset > 24;
      if (s != _scrolled) setState(() => _scrolled = s);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scroll,
            child: Column(
              children: [
                ...widget.children,
                const SiteFooter(),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _NavBar(onDark: widget.darkTop && !_scrolled, frosted: _scrolled),
          ),
          const Positioned(right: 20, bottom: 20, child: _WhatsAppFab()),
        ],
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  final bool onDark;
  final bool frosted;

  const _NavBar({required this.onDark, required this.frosted});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 1100;
    final fg = onDark ? Colors.white : AppColors.text;
    final current = ModalRoute.of(context)?.settings.name;

    final bar = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: 64,
      decoration: BoxDecoration(
        color: frosted
            ? Colors.white.withValues(alpha: 0.78)
            : Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: frosted ? AppColors.hairline : Colors.transparent,
          ),
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Row(
            children: [
              _Logo(color: fg),
              if (!compact) ...[
                const SizedBox(width: 24),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
                      children: [
                        for (final link in primaryNav)
                          _NavItem(
                            link: link,
                            color: fg,
                            active: current == link.route,
                          ),
                        const SizedBox(width: 14),
                        PillButton(
                          label: 'Book a free demo',
                          onPressed: () => showEnquirySheet(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                const Spacer(),
                PillButton(
                  label: 'Free demo',
                  onPressed: () => showEnquirySheet(context),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Menu',
                  icon: Icon(Icons.menu_rounded, color: fg),
                  onPressed: () => _openMenu(context),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (!frosted) return bar;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: bar,
      ),
    );
  }

  void _openMenu(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Menu',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (ctx, _, __) => _MobileMenu(parentContext: context),
      transitionBuilder: (ctx, anim, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: child,
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  final Color color;
  const _Logo({required this.color});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => goTo(context, '/'),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShaderMask(
              shaderCallback: (r) => AppColors.flameGradient.createShader(r),
              child: const Icon(Icons.local_fire_department_rounded,
                  color: Colors.white, size: 26),
            ),
            const SizedBox(width: 6),
            Text(
              'incendia',
              style: AppText.title(color: color, size: 21)
                  .copyWith(letterSpacing: -0.8, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final NavLink link;
  final Color color;
  final bool active;

  const _NavItem({required this.link, required this.color, required this.active});

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final strong = _hover || widget.active;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () => goTo(context, widget.link.route),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 150),
            style: AppText.label(
              size: 14,
              color: widget.color.withValues(alpha: strong ? 1 : 0.72),
            ),
            child: Text(widget.link.label),
          ),
        ),
      ),
    );
  }
}

/// Full-screen, Apple-style mobile menu.
class _MobileMenu extends StatelessWidget {
  final BuildContext parentContext;
  const _MobileMenu({required this.parentContext});

  @override
  Widget build(BuildContext context) {
    final links = [
      const NavLink('Home', '/'),
      ...primaryNav,
      const NavLink('FAQs', '/faqs'),
      const NavLink('Gallery', '/gallery'),
      const NavLink('Careers', '/careers'),
    ];
    return Material(
      color: Colors.transparent,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          color: AppColors.ink.withValues(alpha: 0.92),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                  child: Row(
                    children: [
                      const _Logo(color: Colors.white),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Close menu',
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
                    children: [
                      for (final l in links)
                        InkWell(
                          onTap: () {
                            Navigator.of(context).pop();
                            goTo(parentContext, l.route);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              l.label,
                              style: AppText.title(color: Colors.white, size: 28),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
                  child: PillButton(
                    label: 'Chat on WhatsApp',
                    icon: Icons.chat_rounded,
                    style: PillStyle.whatsapp,
                    large: true,
                    expand: true,
                    onPressed: () => openWhatsApp(
                      context,
                      "Hi Incendia! I'd like to know more about your programmes.",
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WhatsAppFab extends StatefulWidget {
  const _WhatsAppFab();

  @override
  State<_WhatsAppFab> createState() => _WhatsAppFabState();
}

class _WhatsAppFabState extends State<_WhatsAppFab> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    return Tooltip(
      message: 'Chat with us on WhatsApp',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: () => openWhatsApp(
            context,
            "Hi Incendia! I'd like to know more about your programmes.",
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(
              horizontal: mobile ? 16 : 20,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: AppColors.whatsapp,
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: AppColors.whatsapp.withValues(alpha: _hover ? 0.5 : 0.3),
                  blurRadius: _hover ? 28 : 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.chat_rounded, color: Colors.white, size: 22),
                if (!mobile) ...[
                  const SizedBox(width: 8),
                  Text('WhatsApp us', style: AppText.label(color: Colors.white)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    final brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Logo(color: AppColors.text),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            'Academic mastery and real-world life skills for Grades 9–12. '
            'CBSE · ICSE · IB · State boards.',
            style: AppText.body(size: 14),
          ),
        ),
        const SizedBox(height: 18),
        _FooterLink(
          label: SiteInfo.phoneDisplay,
          onTap: () => openExternal(context, SiteInfo.phoneUri),
        ),
        _FooterLink(
          label: 'WhatsApp',
          onTap: () => openWhatsApp(context),
        ),
        _FooterLink(
          label: SiteInfo.area,
          onTap: () => openExternal(context, SiteInfo.mapsUrl),
        ),
      ],
    );

    final columns = [
      for (final entry in _footerColumns.entries)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(entry.key, style: AppText.label(size: 13)),
            const SizedBox(height: 12),
            for (final l in entry.value)
              _FooterLink(label: l.label, onTap: () => goTo(context, l.route)),
          ],
        ),
    ];

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.paperSoft,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      padding: EdgeInsets.fromLTRB(mobile ? 20 : 40, 56, mobile ? 20 : 40, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.contentMax),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (mobile) ...[
                brand,
                const SizedBox(height: 36),
                Wrap(spacing: 48, runSpacing: 28, children: columns),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: brand),
                    for (final c in columns) Expanded(child: c),
                  ],
                ),
              const SizedBox(height: 40),
              const Divider(color: AppColors.hairline, height: 1),
              const SizedBox(height: 20),
              Text(
                '© ${DateTime.now().year} Incendia. Where every spark finds its flame.',
                style: AppText.body(size: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _FooterLink({required this.label, required this.onTap});

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Text(
            widget.label,
            style: AppText.body(
              size: 14,
              color: _hover ? AppColors.text : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
