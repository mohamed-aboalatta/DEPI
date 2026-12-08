import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProfileData {
  final String name;
  final int goalCalories;
  final int goalProteinG;
  final int goalCarbsG;
  final int goalFatG;
  final String dietaryPreference;
  final bool remindersEnabled;
  final String units;

  const UserProfileData({
    required this.name,
    required this.goalCalories,
    required this.goalProteinG,
    required this.goalCarbsG,
    required this.goalFatG,
    required this.dietaryPreference,
    required this.remindersEnabled,
    required this.units,
  });

  factory UserProfileData.defaults({String? authDisplayName}) {
    final cleanAuthName = authDisplayName?.trim();
    return UserProfileData(
      name: (cleanAuthName != null && cleanAuthName.isNotEmpty)
          ? cleanAuthName
          : 'Alex',
      goalCalories: 2000,
      goalProteinG: 100,
      goalCarbsG: 250,
      goalFatG: 65,
      dietaryPreference: 'Balanced',
      remindersEnabled: true,
      units: 'Metric',
    );
  }

  factory UserProfileData.fromFirestore(
      DocumentSnapshot? doc, {
        String? authDisplayName,
      }) {
    final fallback = UserProfileData.defaults(authDisplayName: authDisplayName);
    final data = doc?.data() as Map<String, dynamic>?;
    if (data == null) return fallback;

    final rawName = (data['name'] as String?)?.trim();

    return UserProfileData(
      name: (rawName != null && rawName.isNotEmpty) ? rawName : fallback.name,
      goalCalories:
      (data['goalCalories'] as num?)?.toInt() ?? fallback.goalCalories,
      goalProteinG:
      (data['goalProteinG'] as num?)?.toInt() ?? fallback.goalProteinG,
      goalCarbsG: (data['goalCarbsG'] as num?)?.toInt() ?? fallback.goalCarbsG,
      goalFatG: (data['goalFatG'] as num?)?.toInt() ?? fallback.goalFatG,
      dietaryPreference:
      (data['dietaryPreference'] as String?) ?? fallback.dietaryPreference,
      remindersEnabled:
      (data['remindersEnabled'] as bool?) ?? fallback.remindersEnabled,
      units: (data['units'] as String?) ?? fallback.units,
    );
  }
}

class UserProfileStreamService {
  static Stream<DocumentSnapshot>? watchCurrentUserDoc() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid).snapshots();
  }
}