import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/profile_repository.dart';
import '../domain/user_profile.dart';

/// SharedPreferences-backed local profile repository.
class LocalProfileRepository implements ProfileRepository {
  LocalProfileRepository({required this.uid}) {
    _load();
  }

  final String uid;
  final StreamController<UserProfile?> _controller =
      StreamController<UserProfile?>.broadcast();

  String get _key => 'nutrivision.$uid.profile';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    _controller.add(
      raw == null
          ? null
          : UserProfile.fromMap(
              Map<String, Object?>.from(jsonDecode(raw) as Map),
            ),
    );
  }

  @override
  Stream<UserProfile?> watchProfile() => _controller.stream;

  @override
  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(profile.toMap()));
    _controller.add(profile);
  }

  @override
  Future<void> deleteAllUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    await prefs.remove('nutrivision.$uid.meals');
    await prefs.remove('nutrivision.$uid.recipes');
    await prefs.remove('nutrivision.$uid.favoriteAlternatives');
    _controller.add(null);
  }
}
