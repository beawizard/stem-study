import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class TechnologyListScreen extends StatefulWidget {
  const TechnologyListScreen({super.key});

  @override
  State<TechnologyListScreen> createState() => _TechnologyListScreenState();
}

class _TechnologyListScreenState extends State<TechnologyListScreen> {
  bool _loading = true;
  String? _error;
  List<dynamic> _topics = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<AppState>().api;
    try {
      final topics = await api.listTechnologyTopics();
      if (!mounted) return;
      setState(() {
        _topics = topics;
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
    if (_error != null) return Center(child: Text(_error!));
    if (_topics.isEmpty) {
      return const Center(child: Text('No Technology presentations yet.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: _topics.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final t = Map<String, dynamic>.from(_topics[i] as Map);
        final id = (t['subject_id'] ?? t['id']).toString();
        final title = (t['name'] ?? t['title'] ?? 'Presentation').toString();
        return Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0x3338BDF8),
              child: Icon(Icons.slideshow_rounded, color: MelonColors.brandDark),
            ),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TechnologyPlayerScreen(subjectId: id),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class TechnologyPlayerScreen extends StatefulWidget {
  const TechnologyPlayerScreen({super.key, required this.subjectId});
  final String subjectId;

  @override
  State<TechnologyPlayerScreen> createState() => _TechnologyPlayerScreenState();
}

class _TechnologyPlayerScreenState extends State<TechnologyPlayerScreen> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _pages = const [];
  int _index = 0;
  final _player = AudioPlayer();
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final api = context.read<AppState>().api;
    try {
      final topic = await api.getTechnologyTopic(widget.subjectId);
      try {
        await api.recordTopicAccess({
          'subject_id': widget.subjectId,
          'minutes': 1,
        });
      } catch (_) {}
      final pages = ((topic['pages'] as List?) ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (!mounted) return;
      setState(() {
        _pages = pages;
        _loading = false;
      });
      if (pages.isNotEmpty) await _playCurrent();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _playCurrent() async {
    if (_pages.isEmpty) return;
    final audio = (_pages[_index]['audio_url'] ?? '').toString();
    await _player.stop();
    if (audio.isEmpty) {
      setState(() => _playing = false);
      return;
    }
    await _player.play(UrlSource(audio));
    setState(() => _playing = true);
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _player.pause();
      setState(() => _playing = false);
    } else {
      await _player.resume();
      setState(() => _playing = true);
    }
  }

  Future<void> _go(int delta) async {
    final next = _index + delta;
    if (next < 0 || next >= _pages.length) return;
    setState(() => _index = next);
    await _playCurrent();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(_error!)));
    }
    if (_pages.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('No slides in this presentation.')),
      );
    }

    final page = _pages[_index];
    final image = (page['image_url'] ?? '').toString();
    final text = (page['text'] ?? page['caption'] ?? '').toString();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_index + 1} / ${_pages.length}'),
      ),
      body: Column(
        children: [
          Expanded(
            child: image.isEmpty
                ? const Center(
                    child: Icon(Icons.image_outlined, color: Colors.white54, size: 64),
                  )
                : Image.network(
                    image,
                    fit: BoxFit.contain,
                    width: double.infinity,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white54,
                      size: 64,
                    ),
                  ),
          ),
          if (text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _index > 0 ? () => _go(-1) : null,
                  icon: const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 36),
                ),
                const SizedBox(width: 12),
                FilledButton.tonal(
                  onPressed: _toggle,
                  child: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: _index < _pages.length - 1 ? () => _go(1) : null,
                  icon: const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 36),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
