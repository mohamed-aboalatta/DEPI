/// Compile-time configuration for external services.
class AppConfig {
  const AppConfig._();

  static const String usdaApiKey = String.fromEnvironment(
    'USDA_API_KEY',
    defaultValue: 'fg9nw6gHgNFknCLTt6bbnzM7LcHLWwmMdDmb7Fcf',
  );

  static const bool useFakeAi = bool.fromEnvironment(
    'USE_FAKE_AI',
    defaultValue: false,
  );

  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  static const String aiModel = String.fromEnvironment(
    'AI_MODEL',
    defaultValue: 'gemini-3.1-flash-lite-preview',
  );
}
