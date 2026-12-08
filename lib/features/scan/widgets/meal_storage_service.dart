import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path_provider/path_provider.dart';

import '../widgets/food_analyzer_services.dart';

class MealStorageService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  MealStorageService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  Future<String> saveImageLocally(String sourcePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    final mealsDir = Directory('${appDir.path}/meal_images');
    if (!await mealsDir.exists()) {
      await mealsDir.create(recursive: true);
    }

    final extension = sourcePath.contains('.')
        ? '.${sourcePath.split('.').last.toLowerCase()}'
        : '.jpg';
    final fileName = 'meal_${DateTime.now().millisecondsSinceEpoch}$extension';
    final targetPath = '${mealsDir.path}/$fileName';

    final copiedFile = await File(sourcePath).copy(targetPath);
    return copiedFile.path;
  }

  Future<void> saveAnalyzedMeal({
    required FoodNutritionResult result,
    required String imagePath,
  }) async {
    final uid = _auth.currentUser?.uid;
    final savedImagePath = await saveImageLocally(imagePath);

    await _firestore.collection('meals').add({
      if (uid != null) 'userId': uid,
      'imagePath': savedImagePath,
      'mealName': result.mealName?.isNotEmpty == true
          ? result.mealName!
          : 'Analyzed Meal',
      'totalCalories': result.totalCalories,
      'totalProteinG': result.totalProteinG,
      'totalCarbsG': result.totalCarbsG,
      'totalFatG': result.totalFatG,
      'notes': result.notes,
      'items': result.items
          .map(
            (item) => {
          'name': item.name,
          'estimatedGrams': item.estimatedGrams,
          'calories': item.calories,
          'proteinG': item.proteinG,
        },
      )
          .toList(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}