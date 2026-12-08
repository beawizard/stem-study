import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/melon_art.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.subjectId,
    required this.levelId,
    required this.levelLabel,
  });

  final String subjectId;
  final String levelId;
  final String levelLabel;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _loading = true;
  String? _error;
  String? _sessionId;
  List<Map<String, dynamic>> _questions = const [];
  int _index = 0;
  final Map<String, String> _answers = {};
  String? _selected;
  DateTime? _startedAt;
  Timer? _ticker;
  Duration _elapsed = Duration.zero;
  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final api = context.read<AppState>().api;
    try {
      final session = await api.startSession({
        'subject_id': widget.subjectId,
        'level_id': widget.levelId,
      });
      final sid = (session['session_id'] ?? session['id']).toString();
      final rawQuestions = (session['questions'] as List?) ?? const [];
      final questions = rawQuestions
          .map((q) => Map<String, dynamic>.from(q as Map))
          .toList();
      if (!mounted) return;
      setState(() {
        _sessionId = sid;
        _questions = questions;
        _loading = false;
        _startedAt = DateTime.now();
      });
      _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
        if (_startedAt == null || !mounted) return;
        setState(() => _elapsed = DateTime.now().difference(_startedAt!));
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Map<String, dynamic> get _current => _questions[_index];

  List<String> _choicesFor(Map<String, dynamic> q) {
    final choices = q['choices'] ?? q['options'];
    if (choices is List && choices.isNotEmpty) {
      return choices.map((e) => e.toString()).toList();
    }
    // Open numeric — offer no MCQ buttons; use text field path via prompt only.
    return const [];
  }

  Future<void> _submitCurrent() async {
    final q = _current;
    final qid = (q['question_id'] ?? q['id']).toString();
    final answer = _selected;
    if (answer == null || answer.isEmpty) return;
    _answers[qid] = answer;

    if (_index < _questions.length - 1) {
      setState(() {
        _index += 1;
        _selected = null;
      });
      return;
    }
    await _complete();
  }

  Future<void> _complete() async {
    final sid = _sessionId;
    if (sid == null) return;
    _ticker?.cancel();
    final api = context.read<AppState>().api;
    final elapsedMs = _elapsed.inMilliseconds;
    final answers = _answers.entries
        .map((e) => {'question_id': e.key, 'answer': e.value})
        .toList();
    try {
      final res = await api.completeSession(sid, {
        'answers': answers,
        'elapsed_ms': elapsedMs,
        'client_elapsed_ms': elapsedMs,
      });
      if (!mounted) return;
      setState(() => _result = res);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(_error!)),
      );
    }
    if (_result != null) {
      return _ResultsView(
        result: _result!,
        onDone: () => Navigator.of(context).pop(true),
      );
    }
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.levelLabel)),
        body: const Center(child: Text('No questions in this set yet.')),
      );
    }

    final q = _current;
    final prompt = (q['prompt'] ?? q['question'] ?? q['text'] ?? '').toString();
    final choices = _choicesFor(q);
    final total = _questions.length;

    final shown = total > 10 ? 10 : total;
    return Scaffold(
      backgroundColor: const Color(0xFFDDF6F1),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Text(
                    widget.levelLabel,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                  ),
                  const SizedBox(width: 8),
                  ...List.generate(shown, (i) {
                    final on = i <= (_index * shown / total).floor();
                    return Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: on ? MelonColors.brand : const Color(0xFFD1D5DB),
                        shape: BoxShape.circle,
                      ),
                    );
                  }),
                  const Spacer(),
                  Text('${_index + 1} of $total', style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(width: 8),
                  const Icon(Icons.schedule_rounded, size: 18, color: MelonColors.brandDark),
                  const SizedBox(width: 4),
                  Text(_fmt(_elapsed), style: const TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                flex: 5,
                child: MelonSurface(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      prompt,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF1F3A4D),
                            height: 1.15,
                          ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (choices.isNotEmpty)
                Expanded(
                  flex: 4,
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.7,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      for (final c in choices)
                        Material(
                          color: _selected == c ? const Color(0xFFF5C451) : Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          elevation: 1,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () => setState(() => _selected = c),
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    c,
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF1F3A4D),
                                    ),
                                  ),
                                  if (_selected == c) ...[
                                    const SizedBox(width: 6),
                                    const Icon(Icons.star_rounded, color: Colors.white, size: 28),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                )
              else
                TextField(
                  decoration: const InputDecoration(labelText: 'Your answer'),
                  onChanged: (v) => _selected = v.trim(),
                  onSubmitted: (_) => _submitCurrent(),
                ),
              const SizedBox(height: 8),
              const Icon(Icons.favorite_rounded, color: MelonColors.brand),
              const Text(
                "You've got this",
                style: TextStyle(
                  color: MelonColors.brandDark,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
              Container(width: 36, height: 3, color: MelonColors.brand),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _selected == null || _selected!.isEmpty ? null : _submitCurrent,
                  child: Text(_index == total - 1 ? 'Finish' : 'Next'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultsView extends StatelessWidget {
  const _ResultsView({required this.result, required this.onDone});

  final Map<String, dynamic> result;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final correct = result['correct_count'] ?? result['correct'] ?? '—';
    final total = result['total'] ?? result['question_count'] ?? '—';
    final badge = (result['badge'] ?? result['speed_badge'] ?? 'Nice work!').toString();
    final xp = result['xp'] ?? result['xp_earned'] ?? 0;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: MelonColors.accent.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.emoji_events_rounded,
                    size: 64, color: MelonColors.accent),
              ),
              const SizedBox(height: 20),
              Text(
                badge,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Score $correct / $total',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: MelonColors.brandDark,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                '+$xp XP',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: MelonColors.muted,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const Spacer(),
              FilledButton(onPressed: onDone, child: const Text('Done')),
            ],
          ),
        ),
      ),
    );
  }
}
