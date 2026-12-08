import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/melon_art.dart';
import 'quiz_screen.dart';

class MathLevelsScreen extends StatefulWidget {
  const MathLevelsScreen({super.key, this.subjectId});

  /// When set, open this topic's sets instead of the first Mathematics topic.
  final String? subjectId;

  @override
  State<MathLevelsScreen> createState() => _MathLevelsScreenState();
}

class _MathLevelsScreenState extends State<MathLevelsScreen> {
  bool _loading = true;
  String? _error;
  String? _subjectId;
  List<dynamic> _levels = const [];
  Map<String, dynamic>? _landing;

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
      final subjects = await api.listSubjects();
      final math = subjects.cast<Map>().where((s) {
        final cat = (s['category'] ?? '').toString().toLowerCase();
        final kind = (s['content_kind'] ?? '').toString().toLowerCase();
        return cat == 'mathematics' && kind != 'lesson';
      }).toList();
      final wanted = widget.subjectId;
      Map? subject;
      if (wanted != null && wanted.isNotEmpty) {
        for (final raw in subjects) {
          final s = Map<String, dynamic>.from(raw as Map);
          final sid = (s['subject_id'] ?? s['id'] ?? '').toString();
          if (sid == wanted) {
            subject = s;
            break;
          }
        }
      }
      subject ??= math.isNotEmpty ? math.first : null;
      if (subject == null && subjects.isNotEmpty) {
        subject = subjects.first as Map;
      }
      if (subject == null) {
        setState(() {
          _loading = false;
          _error = 'No mathematics topics yet.';
        });
        return;
      }
      final sid = (subject['subject_id'] ?? subject['id']).toString();
      final boot = await api.studyBootstrap(subjectId: sid);
      final landing = Map<String, dynamic>.from(
        (boot['landing'] as Map?) ?? await api.studyLanding(sid),
      );
      final levels = (landing['levels'] as List?) ?? const [];
      if (!mounted) return;
      setState(() {
        _subjectId = sid;
        _landing = landing;
        _levels = levels;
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

  bool _unlocked(Map level) {
    final id = (level['level_id'] ?? level['id'] ?? '').toString();
    final unlocked = _landing?['unlocked_level_ids'];
    if (unlocked is List) {
      return unlocked.map((e) => e.toString()).contains(id) || unlocked.isEmpty;
    }
    final status = (level['status'] ?? level['lock_state'] ?? 'unlocked').toString();
    return status != 'locked';
  }

  bool _completed(Map level) {
    final id = (level['level_id'] ?? level['id'] ?? '').toString();
    final done = _landing?['completed_level_ids'];
    if (done is List) return done.map((e) => e.toString()).contains(id);
    return level['completed'] == true;
  }

  Future<void> _start(Map level) async {
    final sid = _subjectId;
    if (sid == null) return;
    final lid = (level['level_id'] ?? level['id']).toString();
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => QuizScreen(subjectId: sid, levelId: lid, levelLabel: lid),
      ),
    );
    if (result == true) _load();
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

    final doneCount = _levels.where((raw) {
      return _completed(Map<String, dynamic>.from(raw as Map));
    }).length;
    final progress = _levels.isEmpty ? 0.0 : doneCount / _levels.length;

    final list = ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _levels.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final level = Map<String, dynamic>.from(_levels[i] as Map);
        final id = (level['level_id'] ?? level['id'] ?? 'Level').toString();
        final name = (level['name'] ?? level['title'] ?? id).toString();
        final unlocked = _unlocked(level);
        final completed = _completed(level);
        final wash = completed
            ? const Color(0xFFE7F8EE)
            : unlocked
                ? const Color(0xFFFFF6E4)
                : const Color(0xFFF3F4F6);
        final badge = completed
            ? MelonColors.brand
            : unlocked
                ? const Color(0xFFF59E0B)
                : const Color(0xFF9CA3AF);
        return Material(
          color: wash,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: unlocked ? () => _start(level) : null,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
                    child: unlocked
                        ? Text(
                            id.replaceAll('Level', '').trim(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              height: 1.05,
                            ),
                          )
                        : const Icon(Icons.lock_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(id, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                        Text(name, style: const TextStyle(color: MelonColors.muted, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  if (completed)
                    const Column(
                      children: [
                        Text('Complete', style: TextStyle(color: MelonColors.ok, fontWeight: FontWeight.w800)),
                        Icon(Icons.check_circle_rounded, color: MelonColors.ok),
                      ],
                    )
                  else if (unlocked)
                    FilledButton(
                      onPressed: () => _start(level),
                      style: FilledButton.styleFrom(
                        backgroundColor: MelonColors.accent,
                        foregroundColor: const Color(0xFF7C4A03),
                        minimumSize: const Size(84, 42),
                      ),
                      child: const Text('Start'),
                    )
                  else
                    const Icon(Icons.lock_outline_rounded, color: Color(0xFF9CA3AF)),
                ],
              ),
            ),
          ),
        );
      },
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(tablet ? 28 : 18, 8, tablet ? 28 : 18, 24),
      children: [
        Text(
          'Study Mathematics',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: MelonColors.brandDark,
              ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            const Text('Your Progress', style: TextStyle(fontWeight: FontWeight.w700, color: MelonColors.muted)),
            const Spacer(),
            Text('${(progress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w900, color: MelonColors.brand)),
            const SizedBox(width: 6),
            const Icon(Icons.star_rounded, color: MelonColors.accent),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress == 0 ? 0.08 : progress,
            minHeight: 12,
            backgroundColor: const Color(0xFFE5E7EB),
            color: MelonColors.brand,
          ),
        ),
        const SizedBox(height: 16),
        list,
        const SizedBox(height: 14),
        MelonSurface(
          color: const Color(0xFFE7F6F3),
          padding: const EdgeInsets.all(14),
          child: const Row(
            children: [
              CircleAvatar(
                backgroundColor: MelonColors.brand,
                child: Icon(Icons.lightbulb_rounded, color: Colors.white),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Keep going!', style: TextStyle(fontWeight: FontWeight.w900)),
                    Text(
                      'Practice a little every day to build big math skills.',
                      style: TextStyle(color: MelonColors.muted, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
