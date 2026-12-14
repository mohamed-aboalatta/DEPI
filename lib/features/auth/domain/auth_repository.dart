class LocalUser {
  const LocalUser({required this.uid, this.email});
  final String uid;
  final String? email;
}

class LocalAuthResult {
  const LocalAuthResult(this.user);
  final LocalUser user;
}

/// Authentication operations shared by presentation and providers.
abstract interface class AuthRepository {
  Stream<LocalUser?> authStateChanges();
  Future<LocalAuthResult> signInAnonymously();
  Future<LocalAuthResult> signUpWithEmail(String email, String password);
  Future<LocalAuthResult> signInWithEmail(String email, String password);
  Future<LocalAuthResult> linkAnonymousToEmail(String email, String password);
  Future<void> signOut();
  Future<void> sendPasswordReset(String email);
}
