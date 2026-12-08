import 'dart:convert';

import 'package:amazon_cognito_identity_dart_2/cognito.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/stem_config.dart';

class AuthSession {
  const AuthSession({
    required this.idToken,
    required this.accessToken,
    required this.refreshToken,
    required this.email,
  });

  final String idToken;
  final String accessToken;
  final String refreshToken;
  final String email;

  Map<String, dynamic> toJson() => {
        'idToken': idToken,
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'email': email,
      };

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        idToken: json['idToken'] as String? ?? '',
        accessToken: json['accessToken'] as String? ?? '',
        refreshToken: json['refreshToken'] as String? ?? '',
        email: json['email'] as String? ?? '',
      );
}

class AuthService {
  AuthService({StemConfig? config}) : _config = config ?? StemConfig.current;

  static const _storageKey = 'stem_session';

  final StemConfig _config;
  AuthSession? _session;

  CognitoUserPool get _pool => CognitoUserPool(
        _config.userPoolId,
        _config.userPoolClientId,
      );

  AuthSession? get session => _session;
  String? get idToken => _session?.idToken;
  bool get isLoggedIn => (_session?.idToken.isNotEmpty ?? false);

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      _session = AuthSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Auth restore failed: $e');
      await clear();
    }
  }

  Future<void> _persist(AuthSession session) async {
    _session = session;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(session.toJson()));
  }

  Future<void> clear() async {
    _session = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  Future<void> signUp(String email, String password, {String? nickname}) async {
    final attrs = <AttributeArg>[
      AttributeArg(name: 'email', value: email.trim().toLowerCase()),
    ];
    final nick = nickname?.trim() ?? '';
    if (nick.isNotEmpty) {
      attrs.add(AttributeArg(name: 'nickname', value: nick));
      attrs.add(AttributeArg(name: 'name', value: nick));
    }
    await _pool.signUp(email.trim().toLowerCase(), password, userAttributes: attrs);
  }

  Future<void> confirm(String email, String code) async {
    final user = CognitoUser(email.trim().toLowerCase(), _pool);
    await user.confirmRegistration(code.trim());
  }

  Future<AuthSession> signIn(String email, String password) async {
    final user = CognitoUser(email.trim().toLowerCase(), _pool);
    final details = AuthenticationDetails(
      username: email.trim().toLowerCase(),
      password: password,
    );
    final cognitoSession = await user.authenticateUser(details);
    if (cognitoSession == null) {
      throw Exception('Sign-in failed');
    }
    final session = AuthSession(
      idToken: cognitoSession.getIdToken().getJwtToken()!,
      accessToken: cognitoSession.getAccessToken().getJwtToken()!,
      refreshToken: cognitoSession.getRefreshToken()?.getToken() ?? '',
      email: email.trim().toLowerCase(),
    );
    await _persist(session);
    return session;
  }

  Future<void> forgotPassword(String email) async {
    final user = CognitoUser(email.trim().toLowerCase(), _pool);
    await user.forgotPassword();
  }

  Future<void> confirmForgotPassword(
    String email,
    String code,
    String newPassword,
  ) async {
    final user = CognitoUser(email.trim().toLowerCase(), _pool);
    await user.confirmPassword(code.trim(), newPassword);
  }

  Future<void> signOut() async {
    try {
      final user = await _pool.getCurrentUser();
      user?.signOut();
    } catch (_) {}
    await clear();
  }

  Map<String, dynamic>? decodeJwtPayload(String? jwt) {
    if (jwt == null || jwt.isEmpty) return null;
    try {
      final part = jwt.split('.')[1];
      var b64 = part.replaceAll('-', '+').replaceAll('_', '/');
      switch (b64.length % 4) {
        case 2:
          b64 += '==';
          break;
        case 3:
          b64 += '=';
          break;
      }
      return jsonDecode(utf8.decode(base64Decode(b64))) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  List<String> get groups {
    final claims = decodeJwtPayload(idToken);
    if (claims == null) return const [];
    final g = claims['cognito:groups'] ?? claims['groups'];
    if (g is List) return g.map((e) => e.toString()).toList();
    if (g is String) {
      return g
          .replaceAll(RegExp(r'''[\[\]"]'''), '')
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return const [];
  }

  bool get isAdmin => groups.contains('admin') || groups.contains('admins');

  String get nickname {
    final claims = decodeJwtPayload(idToken);
    if (claims == null) return '';
    return (claims['nickname'] ??
            claims['name'] ??
            claims['preferred_username'] ??
            '')
        .toString()
        .trim();
  }
}
