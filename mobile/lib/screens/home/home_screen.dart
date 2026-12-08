import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/melon_art.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onOpenStudyCategory, this.onOpenLesson});

  final void Function(String category)? onOpenStudyCategory;
  final void Function(String subjectId, String category)? onOpenLesson;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  String? _error;
  List<dynamic> _leaderboard = const [];
  List<Map<String, String>> _cards = const [];

  static const _fallback = [
    ('Science', "Newton's Laws", 'Explore motion and forces'),
    ('Technology', 'Simple Circuits', 'Build and test circuits'),
    ('Engineering', 'Build a Bridge', 'Design sturdy structures'),
    ('Mathematics', 'Fractions Fun', 'Understand parts of a whole'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final api = context.read<AppState>().api;
    try {
      final board = await api.leaderboard(limit: 20);
      final rec = await api.recommendations();
      final raw =
          (rec['lessons'] ?? rec['items'] ?? rec['recommendations'] ?? [])
              as List? ??
          const [];
      final cards = <Map<String, String>>[];
      for (final item in raw) {
        if (item is! Map) continue;
        final category = (item['category'] ?? 'Mathematics').toString();
        cards.add({
          'id': (item['subject_id'] ?? item['id'] ?? '').toString(),
          'category': category,
          'title':
              (item['topic'] ??
                      item['title'] ??
                      item['name'] ??
                      StemStyle.of(category).name)
                  .toString(),
          'subtitle': (item['summary'] ?? item['description'] ?? '').toString(),
          'image': _httpsMedia(item['image_url']?.toString() ?? ''),
        });
      }
      if (cards.isEmpty) {
        for (final f in _fallback) {
          cards.add({
            'id': '',
            'category': f.$1,
            'title': f.$2,
            'subtitle': f.$3,
            'image': '',
          });
        }
      }
      if (!mounted) return;
      setState(() {
        _leaderboard = board;
        _cards = cards;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _cards = [
          for (final f in _fallback)
            {
              'id': '',
              'category': f.$1,
              'title': f.$2,
              'subtitle': f.$3,
              'image': '',
            },
        ];
        _loading = false;
      });
    }
  }

  Widget _thumbFallback(StemStyle style) {
    return ColoredBox(
      color: style.button,
      child: Center(child: SubjectGlyph(category: style.name, size: 88)),
    );
  }

  /// Stored covers are often the HTTP S3 website URL. iOS blocks those.
  static String _httpsMedia(String raw) {
    var url = raw.trim();
    if (url.isEmpty) return '';
    if (url.startsWith('http://')) {
      url = url.replaceFirst('http://', 'https://');
    }
    return url.replaceFirst('.s3-website-', '.s3.');
  }

  @override
  Widget build(BuildContext context) {
    final tablet = AppTheme.isTablet(context);
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: MelonColors.brand),
      );
    }

    final header = Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'mElon',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: MelonColors.brand,
                      height: 0.95,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Basic Education',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: MelonColors.ink,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Row(
                children: [
                  Icon(Icons.eco_rounded, color: Color(0xFF16A34A), size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Learning is fun',
                    style: TextStyle(
                      color: Color(0xFFD97706),
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Positioned(top: 0, right: 0, child: RocketMark(size: 72)),
      ],
    );

    final carousel = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Recommended for you',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                color: MelonColors.brandDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: tablet ? 180 : 149,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _cards.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final card = _cards[i];
              final style = StemStyle.of(card['category']);
              final image = card['image'] ?? '';
              return SizedBox(
                width: tablet ? 144 : 118,
                child: Material(
                  color: style.button,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      final id = card['id'] ?? '';
                      if (id.isNotEmpty) {
                        widget.onOpenLesson?.call(id, style.name);
                      } else {
                        widget.onOpenStudyCategory?.call(style.name);
                      }
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (image.isNotEmpty)
                          Image.network(
                            image,
                            fit: BoxFit.cover,
                            alignment: const Alignment(0, -0.35),
                            errorBuilder: (context, error, stack) =>
                                _thumbFallback(style),
                          )
                        else
                          _thumbFallback(style),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x00000000),
                                Color(0x00000000),
                                Color(0xCC061412),
                              ],
                              stops: [0, 0.45, 1],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Spacer(),
                              Text(
                                card['title'] ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                style.name,
                                style: const TextStyle(
                                  color: Color(0xFFE7F6F3),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10,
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
            },
          ),
        ),
      ],
    );

    final board = MelonSurface(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_rounded, color: MelonColors.accent),
              const SizedBox(width: 8),
              Text(
                'Leaderboard',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: MelonColors.brandDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              SizedBox(
                width: 36,
                child: Text(
                  'Rank',
                  style: TextStyle(
                    color: MelonColors.muted,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Name',
                  style: TextStyle(
                    color: MelonColors.muted,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                'XP',
                style: TextStyle(
                  color: MelonColors.muted,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              SizedBox(
                width: 48,
                child: Text(
                  'Grade',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: MelonColors.muted,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (_leaderboard.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No rankings yet. Complete a set to earn XP!',
                style: TextStyle(
                  color: MelonColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            ...List.generate(_leaderboard.take(8).length, (i) {
              final row = Map<String, dynamic>.from(_leaderboard[i] as Map);
              final name = (row['name'] ?? row['nickname'] ?? 'Learner')
                  .toString();
              final xp = row['xp'] ?? row['XP'] ?? 0;
              final grade = (row['grade'] ?? row['grade_level'] ?? '—')
                  .toString();
              final colors = [
                const Color(0xFF0F766E),
                const Color(0xFF0284C7),
                const Color(0xFFF97316),
                const Color(0xFF7C3AED),
                const Color(0xFFDB2777),
              ];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: i < 3
                          ? MelonColors.brand
                          : const Color(0xFFE2E8F0),
                      child: Text(
                        '${row['rank'] ?? i + 1}',
                        style: TextStyle(
                          color: i < 3 ? Colors.white : MelonColors.ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: colors[i % colors.length].withValues(
                        alpha: 0.18,
                      ),
                      child: Text(
                        name.isEmpty ? '?' : name[0].toUpperCase(),
                        style: TextStyle(
                          color: colors[i % colors.length],
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Text(
                      '$xp',
                      style: const TextStyle(
                        color: Color(0xFFD97706),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Icon(
                      Icons.star_rounded,
                      color: MelonColors.accent,
                      size: 18,
                    ),
                    SizedBox(
                      width: 36,
                      child: Text(
                        grade,
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: MelonColors.brand,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );

    // Just under the camera island. Full safe-area padding left a gap above the title.
    final top = (MediaQuery.paddingOf(context).top - 6).clamp(0.0, 80.0);
    return RefreshIndicator(
      color: MelonColors.brand,
      onRefresh: _load,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          tablet ? 28 : 18,
          top,
          tablet ? 28 : 18,
          28,
        ),
        children: [
          header,
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(color: MelonColors.danger, fontSize: 12),
            ),
          ],
          const SizedBox(height: 18),
          if (tablet)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: carousel),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: board),
              ],
            )
          else ...[
            carousel,
            const SizedBox(height: 18),
            board,
          ],
        ],
      ),
    );
  }
}
