import 'package:flutter/material.dart';

import '../components/enquiry_form.dart';
import '../components/site_scaffold.dart';
import '../components/ui.dart';
import '../theme/app_theme.dart';

/// Gallery tiles. Add real photos by setting `image` to an asset path
/// (and listing it under `assets` in pubspec.yaml).
class GalleryItem {
  final IconData icon;
  final String title;
  final String caption;
  final List<Color> colors;
  final String? image;

  const GalleryItem(this.icon, this.title, this.caption, this.colors, {this.image});
}

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    const tiles = [
      GalleryItem(Icons.account_balance_rounded, 'Classrooms', 'Small-batch learning spaces',
          [Color(0xFF1F2937), Color(0xFF111827)]),
      GalleryItem(Icons.mic_rounded, 'Life-skills workshops', 'Speaking, debating, presenting',
          [Color(0xFF7C2D12), Color(0xFF1C1917)]),
      GalleryItem(Icons.science_rounded, 'Hands-on learning', 'Experiments and projects',
          [Color(0xFF064E3B), Color(0xFF022C22)]),
      GalleryItem(Icons.emoji_events_rounded, 'Celebrations', 'Results days and milestones',
          [Color(0xFF713F12), Color(0xFF1C1917)]),
      GalleryItem(Icons.handshake_rounded, 'Parent meetings', 'Progress, together',
          [Color(0xFF1E3A8A), Color(0xFF0F172A)]),
      GalleryItem(Icons.celebration_rounded, 'Events', 'Showcases and presentations',
          [Color(0xFF581C87), Color(0xFF1E1B4B)]),
    ];

    return SiteScaffold(
      children: [
        const PageHero(
          eyebrow: 'Gallery',
          title: 'Life at Incendia.',
          lead: 'A look inside our classrooms, workshops and celebrations.',
        ),
        Container(
          color: AppColors.ink,
          child: Section(
            background: Colors.transparent,
            verticalPadding: 0,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 96),
              child: Reveal(
                child: ResponsiveGrid(
                  spacing: 16,
                  children: [for (final t in tiles) _GalleryTile(t)],
                ),
              ),
            ),
          ),
        ),
        CtaBand(
          title: 'See it in person.',
          lead: 'Visit the centre during a free demo class.',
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

class _GalleryTile extends StatefulWidget {
  final GalleryItem tile;
  const _GalleryTile(this.tile);

  @override
  State<_GalleryTile> createState() => _GalleryTileState();
}

class _GalleryTileState extends State<_GalleryTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.tile;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? 1.02 : 1,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.inkBorder),
              gradient: LinearGradient(
                colors: t.colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              image: t.image == null
                  ? null
                  : DecorationImage(image: AssetImage(t.image!), fit: BoxFit.cover),
            ),
            child: Stack(
              children: [
                if (t.image == null)
                  Center(
                    child: Icon(t.icon, size: 56, color: Colors.white.withValues(alpha: 0.85)),
                  ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.6),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.title, style: AppText.title(color: Colors.white, size: 19)),
                      const SizedBox(height: 2),
                      Text(t.caption,
                          style: AppText.body(color: AppColors.textOnDarkMuted, size: 14)),
                    ],
                  ),
                ),
                if (t.image == null)
                  Positioned(
                    top: 14,
                    right: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text('Photos coming soon',
                          style: AppText.label(color: AppColors.textOnDarkMuted, size: 11)),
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
