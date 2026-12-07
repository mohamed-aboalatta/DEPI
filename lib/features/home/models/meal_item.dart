import 'package:cloud_firestore/cloud_firestore.dart';

class MealItem {
  final String name;
  final String type;
  final String time;
  final int kcal;
  final String image;
  final String? imagePath;

  const MealItem({
    required this.name,
    required this.type,
    required this.time,
    required this.kcal,
    required this.image,
    this.imagePath,
  });

  factory MealItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final rawCalories = data['totalCalories'];
    final kcal = rawCalories is num ? rawCalories.round() : 0;

    final timestamp = data['createdAt'] as Timestamp?;
    final dateTime = timestamp?.toDate();
    final timeFormatted = dateTime != null ? _formatTime(dateTime) : 'Recently';
    final mealType = dateTime != null ? _inferMealType(dateTime) : 'Meal';

    final rawName = (data['mealName'] ?? '').toString().trim();
    final rawImagePath = (data['imagePath'] ?? '').toString().trim();

    return MealItem(
      name: rawName.isNotEmpty ? rawName : 'Analyzed Meal',
      type: mealType,
      time: timeFormatted,
      kcal: kcal,
      image: '',
      imagePath: rawImagePath.isNotEmpty ? rawImagePath : null,
    );
  }

  static String _formatTime(DateTime dt) {
    final hour12 = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $period';
  }

  static String _inferMealType(DateTime dt) {
    final hour = dt.hour;
    if (hour >= 5 && hour < 11) return 'Breakfast';
    if (hour >= 11 && hour < 16) return 'Lunch';
    if (hour >= 16 && hour < 18) return 'Snack';
    return 'Dinner';
  }
}
