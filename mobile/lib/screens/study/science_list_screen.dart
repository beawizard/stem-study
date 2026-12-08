import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/melon_art.dart';
import 'science_lesson_screen.dart';

class ScienceListScreen extends StatefulWidget {
  const ScienceListScreen({super.key, this.category = 'Science'});

  final String category;

  @override
  State<ScienceListScreen> createState() => _ScienceListScreenState();
}

class _ScienceListScreenState extends State<ScienceListScreen> {
  bool _loading = true;
  String? _error;
  List<dynamic> _topics = const [];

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
      final all = await api.listScienceTopics();
      final filtered = all.where((t) {
        final m = Map<String, dynamic>.from(t as Map);
        final cat = (m['category'] ?? 'Science').toString();
        return cat.toLowerCase() == widget.category.toLowerCase();
      }).toList();
      if (!mounted) return;
      setState(() {
        _topics = filtered.isNotEmpty ? filtered : all;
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
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(child: Text(_error!));
    }
    if (_topics.isEmpty) {
      return Center(
        child: Text(
          'No ${widget.category} lessons yet.',
          style: const TextStyle(color: MelonColors.muted),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: _topics.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final t = Map<String, dynamic>.from(_topics[i] as Map);
        final id = (t['subject_id'] ?? t['id']).toString();
        final title = (t['name'] ?? t['title'] ?? 'Lesson').toString();
        final summary = (t['summary'] ?? '').toString();
        final image = (t['image_url'] ?? '').toString();
        return MelonSurface(
          padding: EdgeInsets.zero,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ScienceLessonScreen(subjectId: id),
                  ),
                );
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: image.isNotEmpty
                          ? Image.network(
                              image,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stack) => const ColoredBox(
                                color: Color(0xFFE7F8EE),
                                child: Icon(Icons.science_rounded, size: 72, color: MelonColors.brand),
                              ),
                            )
                          : const ColoredBox(
                              color: Color(0xFFE7F8EE),
                              child: Icon(Icons.science_rounded, size: 72, color: MelonColors.brand),
                            ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                        if (summary.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: MelonColors.muted, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
