import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../../core/config/app_config.dart';
import '../../../core/errors/app_exception.dart';
import '../../discover/domain/snack_alternative.dart';
import '../../meals/domain/food_item.dart';
import '../../meals/domain/meal.dart';
import '../../nutrition/domain/nutrition_info.dart';
import '../../profile/domain/user_profile.dart';
import '../../recipes/domain/recipe.dart';
import '../domain/ai_models.dart';
import '../domain/ai_service.dart';
import '../prompts/analyze_meal_prompt.dart';
import '../prompts/alternatives_prompt.dart';
import '../prompts/insight_prompt.dart';
import '../prompts/recipe_prompt.dart';
import '../prompts/system_prompt.dart';
import 'ai_response_validator.dart';

/// Gemini-backed AI implementation using REST generateContent with model fallback.
class GeminiAiService implements AiService {
  GeminiAiService({
    AiResponseValidator? validator,
    HttpClient? httpClient,
  })  : _validator = validator ?? AiResponseValidator(),
        _httpClient = httpClient ?? HttpClient();

  final AiResponseValidator _validator;
  final HttpClient _httpClient;
  final Map _cache = {};

  List get _candidateModels {
    final configured = AppConfig.aiModel.trim();
    const fallbacks = [
      'gemini-2.5-flash',
      'gemini-2.0-flash',
      'gemini-1.5-flash',
    ];
    final result = [];
    if (configured.isNotEmpty) {
      result.add(configured);
    }
    for (final model in fallbacks) {
      if (model != configured) {
        result.add(model);
      }
    }
    return result;
  }

  List _stringListFromDynamic(dynamic raw) {
    final out = [];
    if (raw is List) {
      for (final item in raw) {
        if (item is String) {
          final trimmed = item.trim();
          if (trimmed.isNotEmpty) {
            out.add(trimmed);
          }
        }
      }
    }
    return out;
  }

  NutritionInfo _safeNutritionFromMap(dynamic rawMap) {
    if (rawMap is! Map) return NutritionInfo.zero;
    final map = Map.from(rawMap);
    try {
      return _validator.validateNutrition(map.cast());
    } on Object {
      double numVal(String key) {
        final v = map[key];
        if (v is num &&
            v == v &&
            v != double.infinity &&
            v != double.negativeInfinity &&
            v != -0.0) {
          return v.abs().toDouble();
        }
        return 0.0;
      }

      return NutritionInfo(
        calories: numVal('calories'),
        proteinG: numVal('proteinG'),
        carbsG: numVal('carbsG'),
        fatG: numVal('fatG'),
        fiberG: numVal('fiberG'),
        sugarG: numVal('sugarG'),
        sodiumMg: numVal('sodiumMg'),
      );
    }
  }

  Future _callModel({
    required String modelName,
    required String apiKey,
    required String prompt,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent',
    );
    final request = await _httpClient.postUrl(uri).timeout(
      const Duration(seconds: 25),
    );
    request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
    request.headers.set('x-goog-api-key', apiKey);

    final payload = jsonEncode({
      'systemInstruction': {
        'parts': [
          {'text': buildSystemPrompt()},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.7,
        'responseMimeType': 'application/json',
      },
    });

    request.add(utf8.encode(payload));
    final response = await request.close().timeout(const Duration(seconds: 25));
    final body = await response.transform(utf8.decoder).join();

    final statusOk = (response.statusCode >= 200) && (response.statusCode < 300);
    if (!statusOk) {
      var detail = body;
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map) {
          final err = decoded['error'];
          if (err is Map && err['message'] != null) {
            detail = err['message'].toString();
          }
        }
      } on Object {
        // Keep raw body if JSON parsing fails.
      }
      throw AiException('Model $modelName (${response.statusCode}): $detail');
    }

    final decoded = jsonDecode(body);
    if (decoded is! Map) {
      throw const ParseException('AI response was malformed.');
    }

    final candidates = decoded['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      throw const AiException('Gemini returned no candidates.');
    }

    final first = candidates.first;
    if (first is! Map || first['content'] is! Map) {
      throw const AiException('Gemini response content was empty.');
    }

    final parts = (first['content'] as Map)['parts'];
    if (parts is! List || parts.isEmpty) {
      throw const AiException('Gemini response parts were empty.');
    }

    final buffer = StringBuffer();
    for (final part in parts) {
      if (part is Map && part['text'] is String) {
        buffer.write(part['text']);
      }
    }

    final text = buffer.toString().trim();
    if (text.isEmpty) {
      throw const AiException('Gemini returned an empty response.');
    }
    return text;
  }

  Future _generateImageBase64({
    required String description,
    required String apiKey,
  }) async {
    final cleanDesc = description.trim();
    if (cleanDesc.isEmpty) return null;

    const imageModels = [
      'gemini-2.5-flash-image',
      'imagen-3.0-generate-002',
    ];

    final imagePrompt =
        'Appetizing realistic food photography of: $cleanDesc. Clean natural lighting, overhead or 45-degree angle, plated neatly on a neutral background, no text or watermarks.';

    for (final modelName in imageModels) {
      try {
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent',
        );
        final request = await _httpClient.postUrl(uri).timeout(
          const Duration(seconds: 25),
        );
        request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
        request.headers.set('x-goog-api-key', apiKey);

        final payload = jsonEncode({
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': imagePrompt},
              ],
            },
          ],
          'generationConfig': {
            'responseModalities': ['IMAGE'],
          },
        });

        request.add(utf8.encode(payload));
        final response =
        await request.close().timeout(const Duration(seconds: 25));
        final body = await response.transform(utf8.decoder).join();

        if (response.statusCode < 200 || response.statusCode >= 300) {
          continue;
        }

        final decoded = jsonDecode(body);
        if (decoded is! Map) continue;

        final candidates = decoded['candidates'];
        if (candidates is! List || candidates.isEmpty) continue;

        final first = candidates.first;
        if (first is! Map || first['content'] is! Map) continue;

        final parts = (first['content'] as Map)['parts'];
        if (parts is! List) continue;

        for (final part in parts) {
          if (part is Map) {
            final inlineData = part['inlineData'] ?? part['inline_data'];
            if (inlineData is Map) {
              final data = inlineData['data'];
              if (data is String && data.trim().isNotEmpty) {
                return data.trim();
              }
            }
          }
        }
      } on Object {
        // Fallback to next model or null if image generation is unavailable.
      }
    }
    return null;
  }

  Future _generate(String prompt) async {
    final apiKey = AppConfig.geminiApiKey.trim();
    if (apiKey.isEmpty) {
      throw const AiException(
        'Set GEMINI_API_KEY or enable USE_FAKE_AI=true for local demo mode.',
      );
    }

    final cacheKey = '$apiKey|${AppConfig.aiModel}|$prompt';
    final cached = _cache[cacheKey];
    if (cached != null) return cached;

    Object? lastError;
    for (final model in _candidateModels) {
      try {
        final result = await _callModel(
          modelName: model,
          apiKey: apiKey,
          prompt: prompt,
        );
        _cache[cacheKey] = result;
        return result;
      } on TimeoutException {
        lastError = const RequestTimeoutException();
      } on Object catch (error) {
        lastError = error;
      }
    }

    throw AiException(
      lastError != null
          ? lastError.toString()
          : 'Gemini could not complete the request.',
      lastError,
    );
  }

  @override
  Future<MealAnalysis> analyzeMeal({
    required String description,
    required UserProfile profile,
    MealType? type,
    List<FoodItem> groundingData = const [],
  }) async {
    final prompt = buildAnalyzeMealPrompt(
      description: description,
      profile: profile,
      type: type,
      groundingData: groundingData,
    );
    final rawText = (await _generate(prompt)).toString();
    final json = _validator.parseObject(rawText);
    final rawItems = json['items'];
    final items = <FoodItem>[];
    if (rawItems is List) {
      for (final raw in rawItems) {
        if (raw is Map) {
          final map = Map.from(raw);
          final nutrition = _safeNutritionFromMap(map);
          final qtyRaw = map['quantity'];
          final qty = (qtyRaw is num) ? qtyRaw.toDouble() : 1.0;
          items.add(
            FoodItem(
              name: (map['name'] as String?) ?? '',
              quantity: qty,
              unit: (map['unit'] as String?) ?? 'g',
              nutrition: nutrition,
              source: FoodSource.aiEstimate,
            ),
          );
        }
      }
    }

    final scoreRaw = json['healthScore'];
    final healthScore = (scoreRaw is num) ? scoreRaw.toInt() : 5;

    final apiKey = AppConfig.geminiApiKey.trim();
    final generatedImageRaw = apiKey.isNotEmpty
        ? await _generateImageBase64(description: description, apiKey: apiKey)
        : null;
    final generatedImage =
    generatedImageRaw is String ? generatedImageRaw : null;

    return MealAnalysis(
      items: items,
      healthScore: healthScore,
      advice: (json['advice'] as String?) ?? '',
      flags: _stringListFromDynamic(json['flags']).cast(),
      imageBase64: generatedImage,
    );
  }

  @override
  Future<List<Recipe>> generateRecipes(
      RecipeRequest request,
      UserProfile profile,
      ) async {
    final prompt = buildRecipePrompt(request, profile);
    final rawText = (await _generate(prompt)).toString();
    final json = _validator.parseObject(rawText);
    final rawRecipes = json['recipes'];
    if (rawRecipes is! List) {
      throw const ParseException('Missing recipes list in AI response.');
    }

    final parsed = <Recipe>[];
    for (final raw in rawRecipes) {
      if (raw is Map) {
        final map = Map.from(raw);
        parsed.add(_recipeFromMap(map, request.servings));
      }
    }

    if (parsed.isEmpty) {
      throw const AiException('No recipes were returned by AI.');
    }

    final compliant = <Recipe>[];
    for (final recipe in parsed) {
      final ingredientNames = <String>[];
      for (final ing in recipe.ingredients) {
        ingredientNames.add(ing.name);
      }
      final isOk = _validator.recipeCompliant(
        {'ingredients': ingredientNames},
        profile,
      );
      if (isOk) {
        compliant.add(recipe);
      }
    }

    if (compliant.isNotEmpty) {
      return compliant;
    }
    return parsed;
  }

  Recipe _recipeFromMap(Map map, int requestedServings) {
    final rawIngredients = map['ingredients'];
    final ingredients = <RecipeIngredient>[];
    if (rawIngredients is List) {
      for (final raw in rawIngredients) {
        if (raw is Map) {
          final item = Map.from(raw);
          final name = ((item['name'] as String?) ?? '').trim();
          if (name.isEmpty) continue;
          final qtyRaw = item['quantity'];
          final quantity = (qtyRaw is num) ? qtyRaw.toDouble() : 100.0;
          final unitRaw = ((item['unit'] as String?) ?? '').trim();
          final unit = unitRaw.isNotEmpty ? unitRaw : 'g';
          ingredients.add(
            RecipeIngredient(
              name: name,
              quantity: quantity,
              unit: unit,
            ),
          );
        }
      }
    }

    final steps = _stringListFromDynamic(map['steps']).cast<String>();
    final tags = _stringListFromDynamic(map['tags']).cast<String>();

    final prepRaw = map['prepMinutes'];
    final prepMinutes = (prepRaw is num) ? prepRaw.toInt() : 10;

    final cookRaw = map['cookMinutes'];
    final cookMinutes = (cookRaw is num) ? cookRaw.toInt() : 20;

    final servRaw = map['servings'];
    final parsedServings = (servRaw is num) ? servRaw.toInt() : null;
    final servings = (parsedServings != null && parsedServings != 0)
        ? parsedServings
        : (requestedServings != 0 ? requestedServings : 2);

    final nutritionPerServing = _safeNutritionFromMap(map['nutritionPerServing']);

    final titleRaw = ((map['title'] as String?) ?? '').trim();
    final title = titleRaw.isNotEmpty ? titleRaw : 'Healthy Recipe';
    final description = ((map['description'] as String?) ?? '').trim();

    return Recipe(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      description: description,
      ingredients: ingredients,
      steps: steps,
      prepMinutes: prepMinutes,
      cookMinutes: cookMinutes,
      servings: servings,
      nutritionPerServing: nutritionPerServing,
      tags: tags,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<List<SnackAlternative>> findHealthyAlternatives({
    required String snack,
    FoodItem? snackData,
    required UserProfile profile,
  }) async {
    final prompt = buildAlternativesPrompt(
      snack: snack,
      snackData: snackData,
      profile: profile,
    );
    final rawText = (await _generate(prompt)).toString();
    final json = _validator.parseObject(rawText);
    final rawList = json['alternatives'];
    if (rawList is! List) return const [];

    final compliantList = <SnackAlternative>[];
    final fallbackList = <SnackAlternative>[];

    for (final rawItem in rawList) {
      if (rawItem is Map) {
        final map = Map.from(rawItem);
        final nutrition = _safeNutritionFromMap(map['nutritionPer100g']);
        final name = ((map['name'] as String?) ?? '').trim();
        if (name.isEmpty) continue;
        final whyBetterRaw = ((map['whyBetter'] as String?) ?? '').trim();
        final whyBetter = whyBetterRaw.isNotEmpty
            ? whyBetterRaw
            : 'Healthier nutrition profile per 100g.';
        final prepTipRaw = ((map['prepTip'] as String?) ?? '').trim();
        final prepTip = prepTipRaw.isNotEmpty
            ? prepTipRaw
            : ((map['whereToFind'] as String?) ?? '').trim();

        final item = SnackAlternative(
          originalName: snack,
          name: name,
          whyBetter: whyBetter,
          nutritionPer100g: nutrition,
          prepTip: prepTip,
        );
        fallbackList.add(item);

        final compliant = _validator.restrictionCompliant(
          text: '$name $prepTip',
          profile: profile,
        );
        if (compliant) {
          compliantList.add(item);
        }
      }
    }

    if (compliantList.isNotEmpty) {
      return compliantList;
    }
    return fallbackList;
  }

  @override
  Future<String> dailyInsight({
    required List<Meal> recentMeals,
    required UserProfile profile,
  }) async {
    final prompt = buildInsightPrompt(
      recentMeals: recentMeals,
      profile: profile,
    );
    final text = (await _generate(prompt)).toString();
    if (text.isNotEmpty &&
        text.runes.length == text.length &&
        text.length > 220) {
      return text.substring(0, 220);
    }
    return text;
  }
}