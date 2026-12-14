import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../data/local_profile_repository.dart';
import '../domain/profile_repository.dart';
import '../domain/user_profile.dart';
import 'profile_controller.dart';
import 'profile_form_state.dart';

final profileRepositoryProvider = Provider<ProfileRepository?>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return null;
  return LocalProfileRepository(uid: uid);
});

final profileProvider = StreamProvider<UserProfile?>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  if (repository == null) return const Stream.empty();
  return repository.watchProfile();
});

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, UserProfile?>(
      ProfileController.new,
    );

final onboardingFormProvider =
    NotifierProvider<OnboardingFormNotifier, ProfileFormState>(
      OnboardingFormNotifier.new,
    );

class OnboardingFormNotifier extends Notifier<ProfileFormState> {
  @override
  ProfileFormState build() => const ProfileFormState();

  void update(ProfileFormState value) {
    state = value;
  }
}
