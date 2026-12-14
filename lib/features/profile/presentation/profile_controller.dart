import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../domain/user_profile.dart';
import 'profile_form_state.dart';
import 'profile_providers.dart';

/// Controller that persists profile form state locally.
class ProfileController extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async => null;

  Future<void> save(ProfileFormState form) async {
    final validation = form.validate();
    if (validation != null) throw validation;
    final uid = ref.read(currentUidProvider);
    if (uid == null) throw Exception('Sign in before saving a profile.');
    final profile = UserProfile(
      uid: uid,
      displayName: form.displayName.trim(),
      restrictions: form.restrictions,
      allergies: form.allergies,
      calorieGoal: form.calorieGoal,
      proteinGoalG: form.calorieGoal * form.proteinPercent / 100 / 4,
      carbsGoalG: form.calorieGoal * form.carbsPercent / 100 / 4,
      fatGoalG: form.calorieGoal * form.fatPercent / 100 / 9,
      age: form.age,
      sex: form.sex,
      heightCm: form.heightCm,
      weightKg: form.weightKg,
      activityLevel: form.activityLevel,
      createdAt: DateTime.now(),
    );
    final repository = ref.read(profileRepositoryProvider);
    if (repository == null) {
      throw Exception('Profile storage is unavailable.');
    }
    await repository.saveProfile(profile);
    state = AsyncData(profile);
  }
}
