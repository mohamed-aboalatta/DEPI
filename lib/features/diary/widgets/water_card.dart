import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../../../core/widgets/spacing_widget.dart';
import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';

class WaterCard extends StatelessWidget {
  final DateTime selectedDate;
  final int goalGlasses;
  final int glassMl;

  const WaterCard({
    super.key,
    required this.selectedDate,
    this.goalGlasses = 8,
    this.glassMl = 250,
  });

  String _dateDocId(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  DocumentReference? _waterDocRef() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) return null;

    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('water_logs')
        .doc(_dateDocId(selectedDate));
  }

  Future<void> _addGlass(BuildContext context) async {
    final ref = _waterDocRef();
    if (ref == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to track water.')),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final snapData = snap.data() as Map<String, dynamic>?;
        final current = (snapData?['glasses'] as num?)?.toInt() ?? 0;
        final next = (current + 1).clamp(0, 30);

        tx.set(
          ref,
          {
            'glasses': next,
            'glassMl': glassMl,
            'goalGlasses': goalGlasses,
            'date': _dateDocId(selectedDate),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      });
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update water: $e')),
      );
    }
  }

  String _formatMl(int ml) {
    final str = ml.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return '${buffer.toString()} ml';
  }

  @override
  Widget build(BuildContext context) {
    final ref = _waterDocRef();

    return StreamBuilder<DocumentSnapshot>(
      stream: ref?.snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() as Map<String, dynamic>?;
        final glasses = (data?['glasses'] as num?)?.toInt() ?? 0;
        final totalMl = glasses * glassMl;
        final progress =
        goalGlasses > 0 ? (glasses / goalGlasses).clamp(0.0, 1.0) : 0.0;

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.colorE8F8EF,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.colorDDE7E2),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    Icons.water_drop_outlined,
                    size: 20,
                    color: AppColors.color00A54C,
                  ),
                  const WidthSpace(10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Water', style: AppTextStyles.black12w500),
                        Text(
                          '$glasses of $goalGlasses glasses · ${_formatMl(totalMl)}',
                          style: AppTextStyles.grey10w400,
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => _addGlass(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.whiteColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.add,
                        size: 16,
                        color: AppColors.blackColor,
                      ),
                    ),
                  ),
                ],
              ),
              const HeightSpace(8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                  backgroundColor: AppColors.whiteColor,
                  color: AppColors.color00A54C,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}