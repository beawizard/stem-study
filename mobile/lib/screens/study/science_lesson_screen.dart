import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/melon_art.dart';

class ScienceLessonScreen extends StatefulWidget {
  const ScienceLessonScreen({super.key, required this.subjectId});

  final String subjectId;

  @override
  State<ScienceLessonScreen> createState() => _ScienceLessonScreenState();
}

class _ScienceLessonScreenState extends State<ScienceLessonScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _topic;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<AppState>().api;
    try {
      final topic = await api.getScienceTopic(widget.subjectId);
      try {
        await api.recordTopicAccess({
          'subject_id': widget.subjectId,
          'minutes': 1,
        });
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _topic = topic;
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

  Widget _artFallback() {
    return Container(
      color: const Color(0xFFE7F6F1),
      child: const Center(
        child: Icon(Icons.science_rounded, size: 96, color: MelonColors.brand),
      ),
    );
  }

  void _openHtml(String url) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _HtmlViewer(url: url, title: 'Interactive'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _topic == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(_error ?? 'Not found')),
      );
    }

    final t = _topic!;
    final title = (t['name'] ?? t['title'] ?? 'Lesson').toString();
    final summary = (t['summary'] ?? '').toString();
    final image = (t['image_url'] ?? '').toString();
    final video = (t['explainer_video_url'] ?? '').toString();
    final html = (t['html_url'] ?? t['interactive_html_url'] ?? '').toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Science'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: MelonColors.brandDark,
                ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: image.isNotEmpty
                  ? Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => _artFallback(),
                    )
                  : _artFallback(),
            ),
          ),
          if (summary.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              summary,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF334155),
                  ),
            ),
          ],
          const SizedBox(height: 18),
          if (video.isNotEmpty)
            FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Open video: $video')),
                );
              },
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(Icons.play_arrow_rounded, color: MelonColors.brand),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Watch explainer', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                        Text('Explainer video', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          if (html.isNotEmpty) ...[
            const SizedBox(height: 12),
            MelonSurface(
              padding: EdgeInsets.zero,
              child: ListTile(
                onTap: () => _openHtml(html),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFCCFBF1),
                  child: Icon(Icons.science_rounded, color: MelonColors.brand),
                ),
                title: const Text('Open interactive activity', style: TextStyle(fontWeight: FontWeight.w900)),
                subtitle: const Text('Explore and experiment!'),
                trailing: const Icon(Icons.chevron_right_rounded, color: MelonColors.brand),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HtmlViewer extends StatefulWidget {
  const _HtmlViewer({required this.url, required this.title});
  final String url;
  final String title;

  @override
  State<_HtmlViewer> createState() => _HtmlViewerState();
}

class _HtmlViewerState extends State<_HtmlViewer> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: WebViewWidget(controller: _controller),
    );
  }
}
