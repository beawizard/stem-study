import 'package:flutter/foundation.dart';

import '../services/api_client.dart';
import '../services/auth_service.dart';

class AppState extends ChangeNotifier {
  AppState({AuthService? auth, ApiClient? api})
      : auth = auth ?? AuthService(),
        _apiOverride = api;

  final AuthService auth;
  final ApiClient? _apiOverride;

  ApiClient get api => _apiOverride ?? ApiClient(auth: auth);

  bool ready = false;
  bool busy = false;
  String? error;
  Map<String, dynamic>? profile;

  Future<void> bootstrap() async {
    await auth.restore();
    ready = true;
    if (auth.isLoggedIn) {
      await refreshProfile();
    }
    notifyListeners();
  }

  Future<void> refreshProfile({bool notices = false}) async {
    if (!auth.isLoggedIn) {
      profile = null;
      notifyListeners();
      return;
    }
    try {
      profile = await api.me(notices: notices);
      error = null;
    } on ApiException catch (e) {
      if (e.status == 401) {
        await auth.clear();
        profile = null;
      }
      error = e.message;
    } catch (e) {
      error = e.toString();
    }
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await auth.signIn(email, password);
      await refreshProfile(notices: true);
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signUp(String email, String password, {String? nickname}) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await auth.signUp(email, password, nickname: nickname);
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> confirm(String email, String code) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await auth.confirm(email, code);
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await auth.signOut();
    profile = null;
    notifyListeners();
  }

  bool get accessExpired {
    final p = profile;
    if (p == null) return false;
    final until = p['access_until']?.toString();
    if (until == null || until.isEmpty) return false;
    try {
      return DateTime.parse(until).toUtc().isBefore(DateTime.now().toUtc());
    } catch (_) {
      return false;
    }
  }

  String get displayName {
    final p = profile;
    final fromProfile = (p?['nickname'] ?? p?['name'] ?? '').toString().trim();
    if (fromProfile.isNotEmpty) return fromProfile;
    final nick = auth.nickname;
    if (nick.isNotEmpty) return nick;
    return auth.session?.email.split('@').first ?? 'Learner';
  }
}
