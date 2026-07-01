import 'package:chat_app/core/constants/firestore_constants.dart';
import 'package:chat_app/data/models/user_model.dart';
import 'package:chat_app/data/services/firebase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseService.auth;
  final FirebaseFirestore _firestore = FirebaseService.firestore;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> registerWithEmail({
    required String name,
    required String email,
    required String password,
    required String profileEmoji,
    required int profileEmojiColorIndex,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;
    await user.updateDisplayName(name.trim());

    final userModel = UserModel(
      uid: user.uid,
      name: name.trim(),
      email: email.trim(),
      profileEmoji: profileEmoji,
      profileEmojiColorIndex: profileEmojiColorIndex,
      isOnline: true,
      lastSeen: DateTime.now(),
    );

    await _firestore
        .collection(FirestoreConstants.usersCollection)
        .doc(user.uid)
        .set(userModel.toFirestore());

    return credential;
  }

  Future<void> signOut() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      await setOnlineStatus(uid: uid, isOnline: false);
    }
    await _auth.signOut();
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _firestore
        .collection(FirestoreConstants.usersCollection)
        .doc(uid)
        .get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Stream<UserModel?> watchUser(String uid) {
    return _firestore
        .collection(FirestoreConstants.usersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  Stream<List<UserModel>> watchAllUsersExcept(String currentUid) {
    return _firestore
        .collection(FirestoreConstants.usersCollection)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .where((doc) => doc.id != currentUid)
            .map(UserModel.fromFirestore)
            .toList());
  }

  Future<UserModel> ensureUserProfile(User firebaseUser) async {
    final ref = _firestore
        .collection(FirestoreConstants.usersCollection)
        .doc(firebaseUser.uid);

    final doc = await ref.get();
    if (doc.exists) {
      return UserModel.fromFirestore(doc);
    }

    final userModel = UserModel(
      uid: firebaseUser.uid,
      name: firebaseUser.displayName?.trim().isNotEmpty == true
          ? firebaseUser.displayName!.trim()
          : firebaseUser.email?.split('@').first ?? 'Utilisateur',
      email: firebaseUser.email ?? '',
      isOnline: true,
      lastSeen: DateTime.now(),
    );

    await ref.set(userModel.toFirestore());
    return userModel;
  }

  Future<void> setOnlineStatus({
    required String uid,
    required bool isOnline,
  }) async {
    final ref =
        _firestore.collection(FirestoreConstants.usersCollection).doc(uid);

    final doc = await ref.get();
    if (!doc.exists) return;

    await ref.update({
      'isOnline': isOnline,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  Future<void> togglePinChat({
    required String uid,
    required String chatId,
    required bool pin,
  }) async {
    final ref =
        _firestore.collection(FirestoreConstants.usersCollection).doc(uid);

    if (pin) {
      await ref.update({
        'pinnedChatIds': FieldValue.arrayUnion([chatId]),
      });
    } else {
      await ref.update({
        'pinnedChatIds': FieldValue.arrayRemove([chatId]),
      });
    }
  }
}
