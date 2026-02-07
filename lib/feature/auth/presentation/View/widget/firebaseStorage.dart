import 'package:chatty/feature/auth/data/models/UserModels.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => FirebaseAuth.instance.currentUser;

  // Get all users from Firestore
  Stream<List<UserModel>> getAllUsersStream() {
    return _firestore
        .collection('users')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserModel.fromMap(doc.data()))
            .toList());
  }

  // Get specific user stream
  Stream<UserModel?> getUserStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        return UserModel.fromMap(snapshot.data()!);
      }
      return null;
    });
  }

  // Update user status (online/offline)
  Future<void> updateUserStatus({
    required String userId,
    required bool isOnline,
    DateTime? lastSeen,
  }) async {
    await _firestore.collection('users').doc(userId).update({
      'isOnline': isOnline,
      'lastSeen': lastSeen ?? FieldValue.serverTimestamp(),
    });
  }

  // Update user profile
  Future<void> updateUserProfile({
    required String userId,
    String? name,
    String? profileImageUrl,
    String? status,
  }) async {
    final updateData = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (name != null) updateData['name'] = name;
    if (profileImageUrl != null) updateData['profileImageUrl'] = profileImageUrl;
    if (status != null) updateData['status'] = status;

    await _firestore.collection('users').doc(userId).update(updateData);
  }

  // Search users by name or email
  Future<List<UserModel>> searchUsers(String query) async {
    final usersSnapshot = await _firestore
        .collection('users')
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThan: query + 'z')
        .get();

    final emailSnapshot = await _firestore
        .collection('users')
        .where('email', isGreaterThanOrEqualTo: query)
        .where('email', isLessThan: query + 'z')
        .get();

    final allUsers = {
      ...usersSnapshot.docs,
      ...emailSnapshot.docs,
    };

    return allUsers
        .map((doc) => UserModel.fromMap(doc.data()))
        .where((user) => user.uid != currentUser?.uid)
        .toList();
  }
}