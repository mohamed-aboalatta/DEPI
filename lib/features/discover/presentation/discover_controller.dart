import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/presentation/ai_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/snack_alternative.dart';

class DiscoverController extends AsyncNotifier<List<SnackAlternative>> {
  int _requestId = 0;

  @override
  Future<List<SnackAlternative>> build() async => const [];

  Future<void> search(String snack) async {
    final id = ++_requestId;
    state = const AsyncLoading();
    try {
      final profile = await ref.read(profileProvider.future);
      if (profile == null) throw StateError('Profile is required.');
      final alternatives = await ref
          .read(aiServiceProvider)
          .findHealthyAlternatives(snack: snack, profile: profile);
      if (id == _requestId) state = AsyncData(alternatives);
    } on Object catch (error, stack) {
      if (id == _requestId) state = AsyncError(error, stack);
    }
  }
}
