import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../widgets/food_analyzer_services.dart';
import 'scan_state.dart';

class ScanCubit extends Cubit<ScanState> {
  final FoodAnalyzerService _analyzerService;
  final ImagePicker _picker;

  ScanCubit({
    required this._analyzerService,
    ImagePicker? picker,
  })  : _picker = picker ?? ImagePicker(),
        super(ScanInitial());

  Future<void> pickAndAnalyze(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (image == null) return;

      emit(ScanLoading(pickedImagePath: image.path));

      final result = await _analyzerService.analyzeImage(image.path);

      if (!result.isFood) {
        emit(
          ScanNonFood(
            result.message.isNotEmpty
                ? result.message
                : 'This image does not look like food or a drink.',
          ),
        );
        return;
      }

      emit(ScanSuccess(result: result, imagePath: image.path));
    } catch (e, st) {
      debugPrint('Pick/Analyze error: $e');
      debugPrint('$st');
      emit(ScanError('$e'));
    }
  }

  void reset() => emit(ScanInitial());
}