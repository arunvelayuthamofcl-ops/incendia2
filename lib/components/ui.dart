import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Full-width band with centred, width-capped content.
class Section extends StatelessWidget {
  final Widget child;
  final Color background;
  final double? verticalPadding;
  final double maxWidth;

  const Section({
    super.key,
    required this.child,
    this.background = AppColors.paper,
    this.verticalPadding,
    this.maxWidth = Breakpoints.contentMax,
  });

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    return Container(
      width: double.infinity,
      color: background,
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? 20 : 40,
        vertical: verticalPadding ?? (mobile ? 64 : 112),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}

/// Eyebrow + headline + optional lead paragraph.
class SectionHeader extends StatelessWidget {
  final String? eyebrow;
  final String title;
  final String? lead;
  final bool dark;
  final bool center;

  const SectionHeader({
    super.key,
    this.eyebrow,
    required this.title,
    this.lead,
    this.dark = false,
    this.center = false,
  });

  @override
  Widget build(BuildContext context) {
    final align = center ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment:
          center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Text(eyebrow!.toUpperCase(), style: AppText.eyebrow(), textAlign: align),
          const SizedBox(height: 14),
        ],
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Text(
            title,
            textAlign: align,
            style: AppText.headline(
              context,
              color: dark ? AppColors.textOnDark : AppColors.text,
            ),
          ),
        ),
        if (lead != null) ...[
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              lead!,
              textAlign: align,
              style: AppText.lead(
                context,
                color: dark ? AppColors.textOnDarkMuted : AppColors.textMuted,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

enum PillStyle { flame, light, dark, outlineLight, outlineDark, whatsapp }

/// Apple-style pill button with a gentle hover lift.
class PillButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final PillStyle style;
  final IconData? icon;
  final bool large;
  final bool expand;

  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = PillStyle.flame,
    this.icon,
    this.large = false,
    this.expand = false,
  });

  @override
  State<PillButton> createState() => _PillButtonState();
}

class _PillButtonState extends State<PillButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    late Color bg;
    late Color fg;
    Border? border;
    switch (widget.style) {
      case PillStyle.flame:
        bg = AppColors.flame;
        fg = Colors.white;
      case PillStyle.light:
        bg = Colors.white;
        fg = AppColors.ink;
      case PillStyle.dark:
        bg = AppColors.ink;
        fg = Colors.white;
      case PillStyle.whatsapp:
        bg = AppColors.whatsapp;
        fg = Colors.white;
      case PillStyle.outlineLight:
        bg = Colors.white.withValues(alpha: _hover ? 0.14 : 0.06);
        fg = Colors.white;
        border = Border.all(color: Colors.white.withValues(alpha: 0.35));
      case PillStyle.outlineDark:
        bg = _hover ? AppColors.paperSoft : Colors.transparent;
        fg = AppColors.text;
        border = Border.all(color: AppColors.hairline, width: 1.2);
    }

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: widget.large ? 20 : 18, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            overflow: TextOverflow.ellipsis,
            style: AppText.label(color: fg, size: widget.large ? 17 : 15),
          ),
        ),
      ],
    );

    return MouseRegion(
      cursor: widget.onPressed == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _hover ? -1.5 : 0, 0),
          padding: EdgeInsets.symmetric(
            horizontal: widget.large ? 28 : 20,
            vertical: widget.large ? 17 : 12,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border: border,
            boxShadow: _hover &&
                    (widget.style == PillStyle.flame ||
                        widget.style == PillStyle.whatsapp)
                ? [
                    BoxShadow(
                      color: bg.withValues(alpha: 0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : const [],
          ),
          child: content,
        ),
      ),
    );
  }
}

/// Notion-style card: hairline border, icon, title, text.
class NotionCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String body;
  final Widget? footer;
  final bool dark;

  const NotionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.footer,
    this.dark = false,
  });

  @override
  State<NotionCard> createState() => _NotionCardState();
}

class _NotionCardState extends State<NotionCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final dark = widget.dark;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          color: dark
              ? (_hover ? AppColors.inkCard : AppColors.inkRaised)
              : (_hover ? AppColors.paperSoft : AppColors.paper),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: dark ? AppColors.inkBorder : AppColors.hairline,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: dark
                    ? AppColors.flame.withValues(alpha: 0.14)
                    : AppColors.flame.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(widget.icon, size: 22, color: AppColors.flame),
            ),
            const SizedBox(height: 18),
            Text(
              widget.title,
              style: AppText.title(
                size: 19,
                color: dark ? AppColors.textOnDark : AppColors.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.body,
              style: AppText.body(
                size: 15,
                color: dark ? AppColors.textOnDarkMuted : AppColors.textMuted,
              ),
            ),
            if (widget.footer != null) ...[
              const SizedBox(height: 16),
              widget.footer!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Responsive grid that lays children out in equal-width columns.
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final int desktopColumns;
  final int tabletColumns;
  final double spacing;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.desktopColumns = 3,
    this.tabletColumns = 2,
    this.spacing = 20,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w < 600
            ? 1
            : (w < 900 ? tabletColumns : desktopColumns);
        final itemWidth = (w - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final c in children) SizedBox(width: itemWidth, child: c),
          ],
        );
      },
    );
  }
}

/// Data for a Netflix-style poster card.
class PosterData {
  final IconData icon;
  final String title;
  final String body;
  final List<Color> colors;
  final String? tag;

  const PosterData({
    required this.icon,
    required this.title,
    required this.body,
    required this.colors,
    this.tag,
  });
}

/// Netflix-style horizontal rail with arrow controls on wide screens.
class Rail extends StatefulWidget {
  final String title;
  final String? subtitle;
  final List<PosterData> items;
  final bool dark;

  const Rail({
    super.key,
    required this.title,
    this.subtitle,
    required this.items,
    this.dark = true,
  });

  @override
  State<Rail> createState() => _RailState();
}

class _RailState extends State<Rail> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scrollBy(double delta) {
    final target = (_controller.offset + delta)
        .clamp(0.0, _controller.position.maxScrollExtent);
    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    final cardWidth = mobile ? 240.0 : 290.0;
    final sidePad = mobile
        ? 20.0
        : ((MediaQuery.sizeOf(context).width - Breakpoints.contentMax) / 2)
            .clamp(40.0, double.infinity);
    final fg = widget.dark ? AppColors.textOnDark : AppColors.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: sidePad),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title, style: AppText.title(color: fg, size: mobile ? 22 : 26)),
                    if (widget.subtitle != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        widget.subtitle!,
                        style: AppText.body(
                          color: widget.dark
                              ? AppColors.textOnDarkMuted
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!mobile) ...[
                _ArrowButton(
                  icon: Icons.chevron_left_rounded,
                  dark: widget.dark,
                  onTap: () => _scrollBy(-cardWidth * 2),
                ),
                const SizedBox(width: 10),
                _ArrowButton(
                  icon: Icons.chevron_right_rounded,
                  dark: widget.dark,
                  onTap: () => _scrollBy(cardWidth * 2),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          height: mobile ? 320 : 360,
          child: ListView.separated(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: sidePad, vertical: 12),
            itemCount: widget.items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, i) => SizedBox(
              width: cardWidth,
              child: PosterCard(data: widget.items[i], index: i + 1),
            ),
          ),
        ),
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool dark;

  const _ArrowButton({required this.icon, required this.onTap, required this.dark});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: dark ? AppColors.inkCard : AppColors.paperSoft,
      shape: CircleBorder(
        side: BorderSide(color: dark ? AppColors.inkBorder : AppColors.hairline),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: dark ? Colors.white : AppColors.text),
        ),
      ),
    );
  }
}

/// Poster card that lifts and reveals its description on hover.
class PosterCard extends StatefulWidget {
  final PosterData data;
  final int index;

  const PosterCard({super.key, required this.data, required this.index});

  @override
  State<PosterCard> createState() => _PosterCardState();
}

class _PosterCardState extends State<PosterCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final touch = Breakpoints.isMobile(context);
    final showBody = _hover || touch;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? 1.04 : 1,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: d.colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _hover ? 0.45 : 0.2),
                blurRadius: _hover ? 30 : 12,
                offset: Offset(0, _hover ? 16 : 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Large index numeral, a nod to Netflix's "Top 10" rows.
              Positioned(
                right: -6,
                top: -24,
                child: Text(
                  '${widget.index}',
                  style: AppText.title(
                    size: 140,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.55),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (d.tag != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          d.tag!,
                          style: AppText.label(color: Colors.white, size: 12),
                        ),
                      ),
                    const Spacer(),
                    Icon(d.icon, size: 42, color: Colors.white),
                    const SizedBox(height: 14),
                    Text(
                      d.title,
                      style: AppText.title(color: Colors.white, size: 21),
                    ),
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 220),
                      crossFadeState: showBody
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      firstChild: const SizedBox(width: double.infinity),
                      secondChild: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          d.body,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            color: Colors.white.withValues(alpha: 0.85),
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Notion-style toggle block for FAQs.
class FaqToggle extends StatefulWidget {
  final String question;
  final String answer;

  const FaqToggle({super.key, required this.question, required this.answer});

  @override
  State<FaqToggle> createState() => _FaqToggleState();
}

class _FaqToggleState extends State<FaqToggle> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: Row(
                children: [
                  AnimatedRotation(
                    turns: _open ? 0.25 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.play_arrow_rounded,
                        size: 20, color: AppColors.textMuted),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(widget.question, style: AppText.label(size: 17)),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _open
                ? Padding(
                    padding: const EdgeInsets.only(left: 32, bottom: 22),
                    child: Text(widget.answer, style: AppText.body()),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Fades and slides its child up the first time it scrolls into view.
class Reveal extends StatefulWidget {
  final Widget child;
  final Duration delay;

  const Reveal({super.key, required this.child, this.delay = Duration.zero});

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> {
  bool _visible = false;
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_check);
    _checkAfterLayout(0);
  }

  /// During a route transition ancestors may not be laid out yet, so keep
  /// trying for a few frames until the position can be measured.
  void _checkAfterLayout(int attempt) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_visible || !mounted) return;
      if (!_check() && attempt < 60) _checkAfterLayout(attempt + 1);
    });
  }

  /// Returns false if the position could not be measured yet.
  bool _check() {
    if (_visible || !mounted) return true;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return false;
    final double top;
    try {
      top = box.localToGlobal(Offset.zero).dy;
    } catch (_) {
      return false;
    }
    if (top < MediaQuery.sizeOf(context).height * 0.92) {
      _position?.removeListener(_check);
      Future.delayed(widget.delay, () {
        if (mounted) setState(() => _visible = true);
      });
    }
    return true;
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOut,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.06),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Soft radial "flame" glow used behind dark heroes.
class FlameGlow extends StatelessWidget {
  final Alignment alignment;
  final double size;
  final double opacity;

  const FlameGlow({
    super.key,
    this.alignment = Alignment.topCenter,
    this.size = 900,
    this.opacity = 0.55,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Align(
          alignment: alignment,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.flame.withValues(alpha: opacity),
                  AppColors.spark.withValues(alpha: opacity * 0.35),
                  Colors.transparent,
                ],
                stops: const [0, 0.35, 0.7],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dark cinematic header used at the top of inner pages.
class PageHero extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String lead;
  final List<Widget> actions;

  const PageHero({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.lead,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    return Container(
      width: double.infinity,
      color: AppColors.ink,
      child: Stack(
        children: [
          const FlameGlow(alignment: Alignment(0.9, -1.6), size: 760, opacity: 0.4),
          Section(
            background: Colors.transparent,
            verticalPadding: 0,
            child: Padding(
              padding: EdgeInsets.only(top: mobile ? 130 : 180, bottom: mobile ? 64 : 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(eyebrow.toUpperCase(), style: AppText.eyebrow()),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Text(
                      title,
                      style: AppText.display(context, color: AppColors.textOnDark)
                          .copyWith(fontSize: mobile ? 40 : 68),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Text(lead,
                        style: AppText.lead(context, color: AppColors.textOnDarkMuted)),
                  ),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    Wrap(spacing: 12, runSpacing: 12, children: actions),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Closing call-to-action band.
class CtaBand extends StatelessWidget {
  final String title;
  final String lead;
  final List<Widget> actions;

  const CtaBand({
    super.key,
    required this.title,
    required this.lead,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.ink,
      child: Stack(
        children: [
          const FlameGlow(alignment: Alignment(0, 2.2), size: 900, opacity: 0.45),
          Section(
            background: Colors.transparent,
            child: Reveal(
              child: Column(
                children: [
                  SectionHeader(title: title, lead: lead, dark: true, center: true),
                  const SizedBox(height: 32),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: actions,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
