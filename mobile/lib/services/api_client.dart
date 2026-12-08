import 'package:dio/dio.dart';

import '../config/stem_config.dart';
import 'auth_service.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.status});
  final String message;
  final int? status;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({
    required AuthService auth,
    StemConfig? config,
    Dio? dio,
  })  : _auth = auth,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: (config ?? StemConfig.current)
                    .apiUrl
                    .replaceAll(RegExp(r'/$'), ''),
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 45),
                headers: const {'Content-Type': 'application/json'},
              ),
            );

  final AuthService _auth;
  final Dio _dio;

  Future<dynamic> _request(
    String path, {
    String method = 'GET',
    Object? body,
    bool requireAuth = true,
  }) async {
    final headers = <String, dynamic>{};
    if (requireAuth) {
      final token = _auth.idToken;
      if (token == null || token.isEmpty) {
        throw ApiException('Not signed in', status: 401);
      }
      headers['Authorization'] = 'Bearer $token';
    }

    try {
      final res = await _dio.request(
        path,
        data: body,
        options: Options(method: method, headers: headers),
      );
      return res.data;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final data = e.response?.data;
      String detail = e.message ?? 'Request failed';
      if (data is Map) {
        detail = (data['error'] ?? data['message'] ?? detail).toString();
      } else if (data is String && data.isNotEmpty) {
        detail = data.length > 200 ? data.substring(0, 200) : data;
      }
      throw ApiException(
        status != null ? 'HTTP $status: $detail' : detail,
        status: status,
      );
    }
  }

  Future<Map<String, dynamic>> me({bool notices = false}) async {
    final data = await _request('/me?notices=${notices ? 1 : 0}');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> updateMe(Map<String, dynamic> body) async {
    final data = await _request('/me', method: 'PATCH', body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<List<dynamic>> leaderboard({int limit = 100}) async {
    final data = await _request('/leaderboard?limit=$limit');
    if (data is Map && data['entries'] is List) {
      return List<dynamic>.from(data['entries'] as List);
    }
    if (data is List) return data;
    return const [];
  }

  Future<Map<String, dynamic>> recommendations() async {
    final data = await _request('/recommendations');
    return Map<String, dynamic>.from(data as Map? ?? {});
  }

  Future<Map<String, dynamic>> categoryRecommendations(String category) async {
    final slug = category.trim().toLowerCase();
    final data = await _request('/recommendations/$slug');
    return Map<String, dynamic>.from(data as Map? ?? {});
  }

  Future<List<dynamic>> listSubjects() async {
    final data = await _request('/subjects');
    if (data is Map && data['subjects'] is List) {
      return List<dynamic>.from(data['subjects'] as List);
    }
    if (data is List) return data;
    return const [];
  }

  Future<Map<String, dynamic>> studyBootstrap({String? subjectId}) async {
    final q = subjectId == null || subjectId.isEmpty
        ? ''
        : '?subject_id=${Uri.encodeComponent(subjectId)}';
    final data = await _request('/study/bootstrap$q');
    return Map<String, dynamic>.from(data as Map? ?? {});
  }

  Future<Map<String, dynamic>> studyLanding(String subjectId) async {
    final data = await _request(
      '/study/landing?subject_id=${Uri.encodeComponent(subjectId)}',
    );
    return Map<String, dynamic>.from(data as Map? ?? {});
  }

  Future<Map<String, dynamic>> startSession(Map<String, dynamic> body) async {
    final data = await _request('/study/sessions', method: 'POST', body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> completeSession(
    String sessionId,
    Map<String, dynamic> body,
  ) async {
    final data = await _request(
      '/study/sessions/$sessionId/complete',
      method: 'POST',
      body: body,
    );
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> insights({String? subjectId}) async {
    final q = StringBuffer('notices=0');
    if (subjectId != null && subjectId.isNotEmpty) {
      q.write('&subject_id=${Uri.encodeComponent(subjectId)}');
    }
    final data = await _request('/insights?$q');
    return Map<String, dynamic>.from(data as Map? ?? {});
  }

  Future<List<dynamic>> listScienceTopics() async {
    final data = await _request('/science/topics');
    if (data is Map && data['topics'] is List) {
      return List<dynamic>.from(data['topics'] as List);
    }
    if (data is List) return data;
    return const [];
  }

  Future<Map<String, dynamic>> getScienceTopic(String id) async {
    final data = await _request('/science/topics/${Uri.encodeComponent(id)}');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<List<dynamic>> listTechnologyTopics() async {
    final data = await _request('/technology/topics');
    if (data is Map && data['topics'] is List) {
      return List<dynamic>.from(data['topics'] as List);
    }
    if (data is List) return data;
    return const [];
  }

  Future<Map<String, dynamic>> getTechnologyTopic(String id) async {
    final data = await _request('/technology/topics/${Uri.encodeComponent(id)}');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> recordTopicAccess(Map<String, dynamic> body) async {
    final data = await _request('/study/access', method: 'POST', body: body);
    return Map<String, dynamic>.from(data as Map? ?? {});
  }

  Future<List<dynamic>> listMastery() async {
    final data = await _request('/mastery');
    if (data is Map && data['collections'] is List) {
      return List<dynamic>.from(data['collections'] as List);
    }
    if (data is List) return data;
    return const [];
  }

  Future<Map<String, dynamic>> submitPayment(Map<String, dynamic> body) async {
    final data = await _request('/payments', method: 'POST', body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> claimFacebookFollow(Map<String, dynamic> body) async {
    final data = await _request('/me/facebook/follow', method: 'POST', body: body);
    return Map<String, dynamic>.from(data as Map? ?? {});
  }

  Future<Map<String, dynamic>> claimFacebookEngagement(
    Map<String, dynamic> body,
  ) async {
    final data =
        await _request('/me/facebook/engagement', method: 'POST', body: body);
    return Map<String, dynamic>.from(data as Map? ?? {});
  }

  Future<List<dynamic>> listSchools({bool requireAuth = false}) async {
    final data = await _request('/schools', requireAuth: requireAuth);
    if (data is Map && data['schools'] is List) {
      return List<dynamic>.from(data['schools'] as List);
    }
    if (data is List) return data;
    return const [];
  }

  Future<dynamic> health() => _request('/health', requireAuth: false);
}

