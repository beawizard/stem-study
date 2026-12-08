/// Stored covers often use the HTTP S3 website host. iOS will not load those.
String httpsMediaUrl(String raw) {
  var url = raw.trim();
  if (url.isEmpty) return '';
  if (url.startsWith('http://')) {
    url = url.replaceFirst('http://', 'https://');
  }
  return url.replaceFirst('.s3-website-', '.s3.');
}

/// Full watch page so like, comment, and share stay on the provider page.
String inAppVideoUrl(String raw) {
  final https = httpsMediaUrl(raw);
  final uri = Uri.tryParse(https);
  if (uri == null) return https;
  final host = uri.host.toLowerCase();
  if (host.contains('youtube.com') || host.contains('youtu.be')) {
    final id = _youtubeId(uri);
    if (id != null && id.isNotEmpty) {
      return 'https://m.youtube.com/watch?v=$id';
    }
  }
  if (host == 'www.facebook.com' || host == 'facebook.com' || host == 'web.facebook.com') {
    return uri.replace(host: 'm.facebook.com').toString();
  }
  return https;
}

String? _youtubeId(Uri uri) {
  final host = uri.host.toLowerCase();
  if (host.contains('youtu.be')) {
    return uri.pathSegments.isEmpty ? null : uri.pathSegments.first;
  }
  final watch = uri.queryParameters['v'];
  if (watch != null && watch.isNotEmpty) return watch;
  final parts = uri.pathSegments;
  for (final marker in ['embed', 'shorts', 'live']) {
    final index = parts.indexOf(marker);
    if (index >= 0 && index + 1 < parts.length) return parts[index + 1];
  }
  return null;
}
