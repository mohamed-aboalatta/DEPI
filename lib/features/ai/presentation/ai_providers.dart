import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../data/fake_ai_service.dart';
import '../data/gemini_ai_service.dart';
import '../domain/ai_service.dart';

final aiServiceProvider = Provider<AiService>((ref) {
  return AppConfig.useFakeAi ? FakeAiService() : GeminiAiService();
});
