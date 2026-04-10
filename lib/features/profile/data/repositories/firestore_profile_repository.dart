import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<UserProfile?> fetchProfile(String userId) async {
    final snapshot = await _firestore.collection('profiles').doc(userId).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return UserProfile.fromJson(snapshot.data()!);
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    await _firestore
        .collection('profiles')
        .doc(profile.userId)
        .set(profile.toJson(), SetOptions(merge: true));
  }
}
