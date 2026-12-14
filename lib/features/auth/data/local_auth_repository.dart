import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/auth_repository.dart';

/// SharedPreferences-backed local authentication.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository() {
    SharedPreferences.getInstance().then((prefs) {
      _prefs = prefs;
      final userJson = prefs.getString(_sessionKey);
      if (userJson != null) {
        final map = jsonDecode(userJson) as Map<String, dynamic>;
        _user = LocalUser(
          uid: map['uid'] as String,
          email: map['email'] as String?,
        );
      }
      _controller.add(_user);
    });
  }

  static const _sessionKey = 'nutrivision.auth.session';
  static const _credentialsKey = 'nutrivision.auth.credentials';
  SharedPreferences? _prefs;
  LocalUser? _user;
  final StreamController<LocalUser?> _controller =
      StreamController<LocalUser?>.broadcast();

  @override
  Stream<LocalUser?> authStateChanges() => _controller.stream;

  Future<void> _setUser(LocalUser? user) async {
    _user = user;
    if (user == null) {
      await _prefs?.remove(_sessionKey);
    } else {
      await _prefs?.setString(
        _sessionKey,
        jsonEncode({'uid': user.uid, 'email': user.email}),
      );
    }
    _controller.add(user);
  }

  String _hash(String value) => sha256.convert(utf8.encode(value)).toString();

  @override
  Future<LocalAuthResult> signInAnonymously() async {
    final user = const LocalUser(uid: 'local-user');
    await _setUser(user);
    return const LocalAuthResult(LocalUser(uid: 'local-user'));
  }

  @override
  Future<LocalAuthResult> signUpWithEmail(String email, String password) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final credentials =
        jsonDecode(prefs.getString(_credentialsKey) ?? '{}')
            as Map<String, dynamic>;
    final normalized = email.trim().toLowerCase();
    if (credentials.containsKey(normalized)) {
      throw const ValidationException('That email is already used locally.');
    }
    credentials[normalized] = _hash(password);
    await prefs.setString(_credentialsKey, jsonEncode(credentials));
    final user = LocalUser(uid: 'local-$normalized', email: normalized);
    await _setUser(user);
    return LocalAuthResult(user);
  }

  @override
  Future<LocalAuthResult> signInWithEmail(String email, String password) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final credentials =
        jsonDecode(prefs.getString(_credentialsKey) ?? '{}')
            as Map<String, dynamic>;
    final normalized = email.trim().toLowerCase();
    if (credentials[normalized] != _hash(password)) {
      throw const UnauthorizedException('The email or password is incorrect.');
    }
    final user = LocalUser(uid: 'local-$normalized', email: normalized);
    await _setUser(user);
    return LocalAuthResult(user);
  }

  @override
  Future<LocalAuthResult> linkAnonymousToEmail(String email, String password) =>
      signUpWithEmail(email, password);

  @override
  Future<void> signOut() => _setUser(null);

  @override
  Future<void> sendPasswordReset(String email) async {
    // Local demo storage cannot send email; account remains usable offline.
  }
}
