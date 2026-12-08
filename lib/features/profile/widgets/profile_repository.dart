import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ProfileRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String? get currentUserId {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) return null;
    return uid;
  }

  String? get currentUserDisplayName => _auth.currentUser?.displayName;

  DocumentReference? userDocRef() {
    final uid = currentUserId;
    if (uid == null) return null;
    return _firestore.collection('users').doc(uid);
  }

  Future<void> updateUserFields(Map<String, dynamic> fields) async {
    final ref = userDocRef();
    if (ref == null) {
      throw StateError('User is not signed in');
    }
    await ref.set(fields, SetOptions(merge: true));
  }
}