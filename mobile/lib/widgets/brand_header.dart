import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, this.compact = false, this.onTap});

  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      children: [
        Container(
          width: compact ? 36 : 44,
          height: compact ? 36 : 44,
          decoration: BoxDecoration(
            color: MelonColors.brand,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'mElon',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: MelonColors.brandDark,
                    height: 1.05,
                  ),
            ),
            if (!compact)
              Text(
                'Basic Education',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: MelonColors.muted,
                      fontWeight: FontWeight.w700,
                    ),
              ),
          ],
        ),
      ],
    );

    if (onTap == null) return child;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: child,
    );
  }
}
