import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../widgets/melon_art.dart';

class StudyHubScreen extends StatelessWidget {
  const StudyHubScreen({super.key, required this.onSelectCategory});

  final void Function(String category) onSelectCategory;

  @override
  Widget build(BuildContext context) {
    final tablet = AppTheme.isTablet(context);
    final tiles = [
      _AdventureTile(
        category: 'Science',
        levels: 'Levels 1–3 Unlocked',
        cta: 'Explore',
        onTap: () => onSelectCategory('Science'),
      ),
      _AdventureTile(
        category: 'Technology',
        levels: 'Levels 1–4 Unlocked',
        cta: 'Explore',
        onTap: () => onSelectCategory('Technology'),
      ),
      _AdventureTile(
        category: 'Engineering',
        levels: 'Levels 1–3 Unlocked',
        cta: 'Build',
        onTap: () => onSelectCategory('Engineering'),
      ),
      _AdventureTile(
        category: 'Mathematics',
        levels: 'Levels 1–5 Unlocked',
        cta: 'Practice',
        onTap: () => onSelectCategory('Mathematics'),
      ),
    ];

    return ListView(
      padding: EdgeInsets.fromLTRB(tablet ? 28 : 18, 8, tablet ? 28 : 18, 24),
      children: [
        Text(
          'Choose your adventure',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: MelonColors.brandDark,
                height: 1.1,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          'Explore big ideas. Build skills. Have fun.',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: MelonColors.muted,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 18),
        GridView.count(
          crossAxisCount: tablet ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: tablet ? 0.82 : 0.86,
          children: tiles,
        ),
        const SizedBox(height: 16),
        MelonSurface(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: Color(0xFFE6F7F5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.rocket_launch_rounded, color: MelonColors.brand, size: 28),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Keep going!', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    Text(
                      'You’re building amazing skills.',
                      style: TextStyle(color: MelonColors.muted, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const ProgressRing(value: 0.72, size: 62),
            ],
          ),
        ),
      ],
    );
  }
}

class _AdventureTile extends StatelessWidget {
  const _AdventureTile({
    required this.category,
    required this.levels,
    required this.cta,
    required this.onTap,
  });

  final String category;
  final String levels;
  final String cta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = StemStyle.of(category);
    return Material(
      color: style.wash,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
          child: Column(
            children: [
              const Spacer(),
              SubjectGlyph(category: category, size: 84),
              const SizedBox(height: 12),
              Text(
                style.name,
                style: TextStyle(
                  color: style.ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star_rounded, color: MelonColors.accent, size: 16),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      levels,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: style.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                '$cta  >',
                style: TextStyle(
                  color: style.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
