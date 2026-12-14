import 'user_profile.dart';

abstract interface class ProfileRepository {
  Stream<UserProfile?> watchProfile();
  Future<void> saveProfile(UserProfile profile);
  Future<void> deleteAllUserData();
}
