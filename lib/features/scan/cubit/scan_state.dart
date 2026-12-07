import '../widgets/food_analyzer_services.dart';

abstract class ScanState {}

class ScanInitial extends ScanState {}

class ScanLoading extends ScanState {
  final String? pickedImagePath;
  ScanLoading({this.pickedImagePath});
}

class ScanSuccess extends ScanState {
  final FoodNutritionResult result;
  final String imagePath;
  ScanSuccess({required this.result, required this.imagePath});
}

class ScanNonFood extends ScanState {
  final String message;
  ScanNonFood(this.message);
}

class ScanError extends ScanState {
  final String message;
  ScanError(this.message);
}