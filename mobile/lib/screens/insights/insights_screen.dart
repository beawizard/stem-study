import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/melon_art.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _data;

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
    try {
      final data = await context.read<AppState>().api.insights();
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tablet = AppTheme.isTablet(context);
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      );
    }

    final d = _data ?? const {};
    final accuracy =
        d['accuracy'] ?? d['accuracy_pct'] ?? d['overall_accuracy'];
    final avgMs =
        d['avg_time_ms'] ?? d['average_time_ms'] ?? d['avg_elapsed_ms'];
    final recs =
        (d['recommendations'] as List?) ??
        (d['study_recommendations'] as List?) ??
        const [];

    String accuracyLabel;
    if (accuracy is num) {
      accuracyLabel = accuracy <= 1
          ? '${(accuracy * 100).round()}%'
          : '${accuracy.round()}%';
    } else {
      accuracyLabel = accuracy?.toString() ?? '—';
    }

    String timeLabel = '—';
    if (avgMs is num) {
      final sec = (avgMs / 1000).round();
      timeLabel = sec >= 60 ? '${sec ~/ 60}m ${sec % 60}s' : '${sec}s';
    }

    final accuracyCard = MelonSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.track_changes_rounded, color: MelonColors.brand),
              SizedBox(width: 8),
              Text(
                'Accuracy',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 90,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final h in [28.0, 40.0, 52.0, 64.0, 78.0, 90.0])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Container(
                              height: h,
                              decoration: BoxDecoration(
                                color: const Color(0xFF5EEAD4),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    accuracyLabel,
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: MelonColors.brand,
                      height: 1,
                    ),
                  ),
                  const Text(
                    'Great job!',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: MelonColors.brand,
                    ),
                  ),
                  const Text(
                    'You’re getting stronger\nevery day.',
                    style: TextStyle(
                      color: MelonColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );

    final timeCard = MelonSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.schedule_rounded, color: MelonColors.brand),
              SizedBox(width: 8),
              Text(
                'Average time per set',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            timeLabel,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w900,
              color: MelonColors.brand,
              height: 1,
            ),
          ),
          const Text(
            'Nice focus! You’re solving problems steadily.',
            style: TextStyle(
              color: MelonColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    final recCard = MelonSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.star_rounded, color: MelonColors.brand),
              SizedBox(width: 8),
              Text(
                'Recommendations for you',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (recs.isEmpty)
            const Text(
              'Complete a few sets to get study tips.',
              style: TextStyle(
                color: MelonColors.muted,
                fontWeight: FontWeight.w600,
              ),
            )
          else
            ...recs.take(4).map((r) {
              final text = r is Map
                  ? (r['message'] ?? r['text'] ?? r['title'] ?? r).toString()
                  : r.toString();
              return Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDFA),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFFCCFBF1),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        color: MelonColors.brand,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        text,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: MelonColors.brand,
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );

    // Just under the camera island, matching the Home title.
    final top = (MediaQuery.paddingOf(context).top - 12).clamp(0.0, 80.0);
    return RefreshIndicator(
      color: MelonColors.brand,
      onRefresh: _load,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          tablet ? 28 : 18,
          top,
          tablet ? 28 : 18,
          24,
        ),
        children: [
          Text(
            'Insights',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: MelonColors.brandDark,
            ),
          ),
          const Text(
            'Let’s see how you’re doing!',
            style: TextStyle(
              color: MelonColors.brand,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          if (tablet)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      accuracyCard,
                      const SizedBox(height: 12),
                      timeCard,
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: recCard),
              ],
            )
          else ...[
            accuracyCard,
            const SizedBox(height: 12),
            timeCard,
            const SizedBox(height: 12),
            recCard,
          ],
          const SizedBox(height: 12),
          MelonSurface(
            color: const Color(0xFFE7F8F4),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: MelonColors.brand,
                  child: Icon(Icons.school_rounded, color: Colors.white),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Keep going, superstar!',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Every bit of practice helps you grow.',
                        style: TextStyle(
                          color: MelonColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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
