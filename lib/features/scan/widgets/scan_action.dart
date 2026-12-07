import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:final_project/core/widgets/primary_outlined_button_widget.dart';
import '../../../core/styling/app_colors.dart';
import '../../../core/widgets/primary_button_widget.dart';
import '../../../core/widgets/spacing_widget.dart';
import '../cubit/scan_cubit.dart';
import '../cubit/scan_state.dart';

class ScanActions extends StatelessWidget {
  const ScanActions({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScanCubit, ScanState>(
      builder: (context, state) {
        final isLoading = state is ScanLoading;
        final cubit = context.read<ScanCubit>();

        return Column(
          children: [
            PrimaryButtonWidget(
              buttonText: isLoading ? 'Analyzing...' : 'Take a photo',
              prefixIcon: Icon(
                Icons.camera_alt_outlined,
                size: 18,
                color: AppColors.blackColor,
              ),
              onPressed: isLoading
                  ? null
                  : () => cubit.pickAndAnalyze(ImageSource.camera),
            ),
            const HeightSpace(10),
            PrimaryOutlinedButtonWidget(
              buttonText: 'Choose from gallery',
              onPressed: isLoading
                  ? null
                  : () => cubit.pickAndAnalyze(ImageSource.gallery),
              prefixIcon: Icon(
                Icons.photo_library_outlined,
                size: 18,
                color: AppColors.blackColor,
              ),
            ),
          ],
        );
      },
    );
  }
}