import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../../core/widgets/spacing_widget.dart';
import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';

class ScannerFrame extends StatelessWidget {
  final String? imagePath;

  const ScannerFrame({super.key, this.imagePath});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.1,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.blackColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            if (imagePath != null)
              Positioned.fill(
                child: Image.file(
                  File(imagePath!),
                  fit: BoxFit.cover,
                ),
              ),
            if (imagePath != null)
              Positioned.fill(
                child: Container(color: Colors.black26),
              ),
            Positioned(
              top: 14,
              left: 14,
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome,
                        size: 11, color: AppColors.greenColor),
                    const WidthSpace(4),
                    Text(
                      'AI meal scanner',
                      style: AppTextStyles.grey10w400
                          .copyWith(color: AppColors.whiteColor),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 14,
              right: 14,
              child: Icon(Icons.flash_on_rounded,
                  size: 18, color: AppColors.whiteColor),
            ),
            if (imagePath == null) ...[
              const Positioned(
                  top: 44, left: 24, child: _Corner(top: true, left: true)),
              const Positioned(
                  top: 44, right: 24, child: _Corner(top: true, left: false)),
              const Positioned(
                  bottom: 44, left: 24, child: _Corner(top: false, left: true)),
              const Positioned(
                  bottom: 44,
                  right: 24,
                  child: _Corner(top: false, left: false)),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.restaurant_rounded,
                        size: 26, color: Colors.white24),
                    const WidthSpace(14),
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white12,
                      child: Icon(Icons.camera_alt_outlined,
                          size: 26, color: AppColors.whiteColor),
                    ),
                    const WidthSpace(14),
                    const Icon(Icons.dinner_dining_rounded,
                        size: 26, color: Colors.white24),
                  ],
                ),
              ),
            ],
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Text(
                imagePath != null
                    ? 'Analyzing your meal...'
                    : 'Keep the whole plate in view.',
                textAlign: TextAlign.center,
                style: AppTextStyles.grey10w400
                    .copyWith(color: AppColors.colorC9EFDD),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  final bool top;
  final bool left;
  const _Corner({required this.top, required this.left});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scaleX: left ? 1 : -1,
      scaleY: top ? 1 : -1,
      child: CustomPaint(
        size: const Size(26, 26),
        painter: _CornerPainter(),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.greenColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, 10)
      ..quadraticBezierTo(0, 0, 10, 0)
      ..lineTo(size.width, 0);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}