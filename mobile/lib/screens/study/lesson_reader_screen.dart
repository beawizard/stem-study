import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../services/media_url.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/melon_art.dart';
import 'math_levels_screen.dart';
import 'technology_screen.dart';

/// Study lesson page: smaller topic carousel, topic picker, and the interactive
/// lesson itself, matching the web Study screen.
class LessonReaderScreen extends StatefulWidget {
  const LessonReaderScreen({
    super.key,
    required this.subjectId,
    required this.category,
  });

  final String subjectId;
  final String category;

  @override
  State<LessonReaderScreen> createState() => _LessonReaderScreenState();
}

class _LessonReaderScreenState extends State<LessonReaderScreen> {
  static const _cardWidth = 118.0; // 60% of the home carousel card
  static const _cardHeight = 149.0;
  static const _stemTabLabels = [
    'Science',
    'Technology',
    'Engineering',
    'Math',
  ];

  final _carousel = ScrollController();
  bool _loading = true;
  String? _error;
  late String _category;
  String? _subjectId;
  bool _mathSets = false;
  bool _slides = false;
  List<Map<String, String>> _topics = const [];
  Map<String, dynamic>? _detail;
  WebViewController? _html;

  @override
  void initState() {
    super.initState();
    _category = widget.category == 'Math' ? 'Mathematics' : widget.category;
    _subjectId = widget.subjectId;
    _load();
  }

  @override
  void dispose() {
    _carousel.dispose();
    super.dispose();
  }

  String get _tabLabel => _category == 'Mathematics' ? 'Math' : _category;

  Future<void> _selectStem(String tab) async {
    final category = tab == 'Math' ? 'Mathematics' : tab;
    if (category == _category) return;
    setState(() {
      _category = category;
      _subjectId = null;
      _detail = null;
      _html = null;
      _mathSets = category == 'Mathematics';
      _slides = false;
      _loading = true;
      _error = null;
    });
    await _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final api = context.read<AppState>().api;
    final category = _category;
    try {
      List<dynamic> raw = const [];
      if (category != 'Mathematics') {
        try {
          final rec = await api.categoryRecommendations(category);
          raw = (rec['items'] ?? rec['lessons'] ?? []) as List? ?? const [];
        } catch (_) {}
      }
      if (raw.isEmpty) {
        raw = category == 'Mathematics'
            ? await api.listSubjects()
            : await api.listScienceTopics();
      }
      final topics = <Map<String, String>>[];
      for (final item in raw) {
        if (item is! Map) continue;
        final itemCategory = (item['category'] ?? category).toString();
        if (itemCategory.toLowerCase() != category.toLowerCase()) continue;
        final id = (item['subject_id'] ?? item['id'] ?? '').toString();
        if (id.isEmpty) continue;
        topics.add({
          'id': id,
          'title': (item['topic'] ?? item['name'] ?? item['title'] ?? 'Lesson')
              .toString(),
          'image': httpsMediaUrl((item['image_url'] ?? '').toString()),
          'category': itemCategory,
        });
      }
      if (!mounted) return;
      var subjectId = _subjectId;
      if (subjectId == null ||
          !topics.any((topic) => topic['id'] == subjectId)) {
        subjectId = topics.isEmpty ? null : topics.first['id'];
      }
      setState(() => _topics = topics);
      if (subjectId == null) {
        setState(() => _loading = false);
        return;
      }
      if (category == 'Mathematics') {
        setState(() {
          _subjectId = subjectId;
          _mathSets = true;
          _slides = false;
          _html = null;
          _loading = false;
        });
        return;
      }
      await _openTopic(subjectId);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _openTopic(String subjectId, {bool initial = false}) async {
    if (_category == 'Mathematics') {
      setState(() {
        _subjectId = subjectId;
        _mathSets = true;
        _slides = false;
        _html = null;
        _loading = false;
      });
      return;
    }
    final api = context.read<AppState>().api;
    try {
      final detail = await api.getScienceTopic(subjectId);
      try {
        await api.recordTopicAccess({'subject_id': subjectId, 'minutes': 1});
      } catch (_) {}
      final html = httpsMediaUrl(
        (detail['interactive_html_url'] ?? detail['html_url'] ?? '').toString(),
      );
      final controller = html.isEmpty ? null : _htmlController(html);
      final title = (detail['topic'] ?? detail['name'] ?? '').toString();
      if (!mounted) return;
      setState(() {
        _subjectId = subjectId;
        _detail = detail;
        _html = controller;
        _mathSets = false;
        _slides = false;
        _loading = false;
        _error = null;
        if (title.isNotEmpty) {
          _topics = [
            for (final topic in _topics)
              if (topic['id'] == subjectId)
                {...topic, 'title': title}
              else
                topic,
          ];
        }
      });
    } catch (e) {
      if (!mounted) return;
      if (_category == 'Technology') {
        setState(() {
          _subjectId = subjectId;
          _slides = true;
          _mathSets = false;
          _html = null;
          _detail = null;
          _loading = false;
          _error = null;
        });
        return;
      }
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
    if (!initial) return;
  }

  WebViewController _htmlController(String url) {
    final controller = _playerController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(url));
    return controller;
  }

  void _nudgeCarousel(int direction) {
    if (!_carousel.hasClients) return;
    final delta = _carousel.position.viewportDimension * 0.8 * direction;
    _carousel.animateTo(
      (_carousel.offset + delta).clamp(0, _carousel.position.maxScrollExtent),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  Future<void> _showVideo(String label, String url) async {
    final watch = inAppVideoUrl(url);
    if (watch.isEmpty || !mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.black,
      builder: (context) => _VideoSheet(title: label, url: watch),
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = _loading
        ? const Center(
            child: CircularProgressIndicator(color: MelonColors.brand),
          )
        : _error != null && _detail == null && !_mathSets && !_slides
        ? Center(child: Text(_error!))
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _stemTabs(),
              _carouselCard(),
              const SizedBox(height: 8),
              Expanded(child: _lowerPane()),
            ],
          );
    return ColoredBox(
      color: MelonColors.bg,
      child: SafeArea(bottom: false, child: body),
    );
  }

  Widget _stemTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 4),
      child: Row(
        children: [
          for (final tab in _stemTabLabels)
            Expanded(
              child: InkWell(
                onTap: () => _selectStem(tab),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      Text(
                        tab,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                          color: tab == _tabLabel
                              ? MelonColors.brandDark
                              : MelonColors.muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        height: 3,
                        width: tab == _tabLabel ? 28 : 0,
                        decoration: BoxDecoration(
                          color: MelonColors.brand,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _lowerPane() {
    if (_mathSets && _subjectId != null) {
      return MathLevelsScreen(key: ValueKey(_subjectId), subjectId: _subjectId);
    }
    if (_slides && _subjectId != null) {
      return TechnologyPlayerScreen(
        key: ValueKey(_subjectId),
        subjectId: _subjectId!,
      );
    }
    return _readerCard();
  }

  Widget _carouselCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: MelonSurface(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Topic',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
                const Spacer(),
                _chevron(Icons.chevron_left_rounded, () => _nudgeCarousel(-1)),
                const SizedBox(width: 6),
                _chevron(Icons.chevron_right_rounded, () => _nudgeCarousel(1)),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: _cardHeight,
              child: ListView.separated(
                controller: _carousel,
                scrollDirection: Axis.horizontal,
                // The scroll view's own clip squares off the leading card.
                clipBehavior: Clip.none,
                padding: EdgeInsets.zero,
                itemCount: _topics.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final topic = _topics[i];
                  final selected = topic['id'] == _subjectId;
                  const radius = BorderRadius.all(Radius.circular(12));
                  return SizedBox(
                    width: _cardWidth,
                    child: DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        borderRadius: radius,
                        border: selected
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                      ),
                      child: ClipRRect(
                        borderRadius: radius,
                        child: Material(
                          color: StemStyle.of(topic['category']).button,
                          child: InkWell(
                            onTap: () => _openTopic(topic['id']!),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if ((topic['image'] ?? '').isNotEmpty)
                                  Image.network(
                                    topic['image']!,
                                    fit: BoxFit.cover,
                                    alignment: const Alignment(0, -0.35),
                                    errorBuilder: (context, error, stack) =>
                                        const ColoredBox(
                                          color: MelonColors.brand,
                                        ),
                                  ),
                                const DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0x00000000),
                                        Color(0xCC061412),
                                      ],
                                      stops: [0.45, 1],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Spacer(),
                                      Text(
                                        topic['title'] ?? '',
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 11,
                                          height: 1.15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chevron(IconData icon, VoidCallback onTap) {
    return Material(
      color: const Color(0xFFF1F5F9),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(width: 32, height: 32, child: Icon(icon, size: 20)),
      ),
    );
  }

  Widget _readerCard() {
    final detail = _detail ?? const {};
    final title = (detail['topic'] ?? detail['name'] ?? 'Lesson').toString();
    final grade = (detail['grade_level'] ?? '').toString();
    final youtube = (detail['explainer_video_url'] ?? '').toString();
    final facebook = (detail['facebook_video_url'] ?? '').toString();
    final summary = (detail['summary'] ?? detail['description'] ?? '')
        .toString();

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: MelonSurface(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Topic',
                isDense: true,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _topics.any((t) => t['id'] == _subjectId)
                      ? _subjectId
                      : null,
                  items: [
                    for (final topic in _topics)
                      DropdownMenuItem(
                        value: topic['id'],
                        child: Text(
                          topic['title'] ?? '',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (id) {
                    if (id != null && id != _subjectId) _openTopic(id);
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (grade.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCCFBF1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      grade.startsWith('Grade') ? grade : 'Grade $grade',
                      style: const TextStyle(
                        color: MelonColors.brandDark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Interactive lesson',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                _videoButton(
                  color: const Color(0xFFFF0000),
                  icon: Icons.play_arrow_rounded,
                  enabled: youtube.trim().isNotEmpty,
                  onTap: () => _showVideo('YouTube', youtube),
                ),
                const SizedBox(width: 8),
                _videoButton(
                  color: const Color(0xFF1877F2),
                  icon: Icons.facebook_rounded,
                  enabled: facebook.trim().isNotEmpty,
                  onTap: () => _showVideo('Facebook', facebook),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: _html != null
                    ? WebViewWidget(controller: _html!)
                    : ColoredBox(
                        color: const Color(0xFFF8FAFC),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            summary.isEmpty
                                ? 'This topic has no interactive lesson yet.'
                                : summary,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _videoButton({
    required Color color,
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Material(
      color: enabled ? color : const Color(0xFFE2E8F0),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            color: enabled ? Colors.white : const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }
}

class _VideoSheet extends StatefulWidget {
  const _VideoSheet({required this.title, required this.url});

  final String title;
  final String url;

  @override
  State<_VideoSheet> createState() => _VideoSheetState();
}

class _VideoSheetState extends State<_VideoSheet> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = _playerController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(
        'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) '
        'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 '
        'Mobile/15E148 Safari/604.1',
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            if (uri == null) return NavigationDecision.prevent;
            if (uri.scheme == 'http' || uri.scheme == 'https') {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.92;
    return SizedBox(
      height: height,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Like, comment, and share stay in this screen. Sign in on the video page if it asks.',
              style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
            ),
          ),
          Expanded(child: WebViewWidget(controller: _controller)),
        ],
      ),
    );
  }
}

WebViewController _playerController() {
  final PlatformWebViewControllerCreationParams params;
  if (WebViewPlatform.instance is WebKitWebViewPlatform) {
    params = WebKitWebViewControllerCreationParams(
      allowsInlineMediaPlayback: true,
      mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
    );
  } else {
    params = const PlatformWebViewControllerCreationParams();
  }
  final controller = WebViewController.fromPlatformCreationParams(params);
  final platform = controller.platform;
  if (platform is AndroidWebViewController) {
    platform.setMediaPlaybackRequiresUserGesture(false);
  }
  return controller;
}
