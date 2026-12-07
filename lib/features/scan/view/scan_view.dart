import 'package:final_project/features/scan/view/scan_result_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/styling/app_colors.dart';
import '../cubit/scan_cubit.dart';
import '../cubit/scan_state.dart';
import '../widgets/food_analyzer_services.dart';
import '../widgets/scan_view_body.dart';

class ScanView extends StatelessWidget {
  const ScanView({super.key});

  static const String _webhookUrl =
      'https://mohamed27.app.n8n.cloud/webhook/analyze-food';

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ScanCubit>(
      create: (_) => ScanCubit(
        analyzerService: FoodAnalyzerService(webhookUrl: _webhookUrl),
      ),
      child: BlocConsumer<ScanCubit, ScanState>(
        listener: (context, state) {
          if (state is ScanNonFood) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            context.read<ScanCubit>().reset();
          } else if (state is ScanError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            context.read<ScanCubit>().reset();
          } else if (state is ScanSuccess) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ScanResultView(
                  result: state.result,
                  imagePath: state.imagePath,
                ),
              ),
            ).then((_) {
              if (context.mounted) {
                context.read<ScanCubit>().reset();
              }
            });
          }
        },
        builder: (context, state) {
          final isLoading = state is ScanLoading;
          final pickedImagePath =
          state is ScanLoading ? state.pickedImagePath : null;

          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: Stack(
              children: [
                ScanViewBody(pickedImagePath: pickedImagePath),
                if (isLoading)
                  Container(
                    color: Colors.black38,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}