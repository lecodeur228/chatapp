import 'package:chat_app/data/models/user_model.dart';
import 'package:chat_app/data/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository();

  final AuthRepository _authRepository;

  User? _firebaseUser;
  UserModel? _currentUserProfile;
  bool _isLoading = false;
  String? _errorMessage;

  User? get firebaseUser => _firebaseUser;
  UserModel? get currentUserProfile => _currentUserProfile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _firebaseUser != null;

  Future<void> init() async {
    _firebaseUser = _authRepository.currentUser;
    if (_firebaseUser != null) {
      await _syncUserSession(_firebaseUser!);
    }
    notifyListeners();
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final credential = await _authRepository.signInWithEmail(
        email: email,
        password: password,
      );
      _firebaseUser = credential.user;
      await _syncUserSession(_firebaseUser!);
      _errorMessage = null;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String profileEmoji,
    required int profileEmojiColorIndex,
  }) async {
    _setLoading(true);
    try {
      final credential = await _authRepository.registerWithEmail(
        name: name,
        email: email,
        password: password,
        profileEmoji: profileEmoji,
        profileEmojiColorIndex: profileEmojiColorIndex,
      );
      _firebaseUser = credential.user;
      await _loadProfile(_firebaseUser!.uid);
      _errorMessage = null;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    _firebaseUser = null;
    _currentUserProfile = null;
    notifyListeners();
  }

  Future<void> togglePinChat(String chatId, {required bool pin}) async {
    final uid = _firebaseUser?.uid;
    if (uid == null) return;
    await _authRepository.togglePinChat(uid: uid, chatId: chatId, pin: pin);
    await _loadProfile(uid);
  }

  Future<void> _syncUserSession(User user) async {
    _currentUserProfile = await _authRepository.ensureUserProfile(user);
    await _authRepository.setOnlineStatus(uid: user.uid, isOnline: true);
    notifyListeners();
  }

  Future<void> _loadProfile(String uid) async {
    _currentUserProfile = await _authRepository.getUser(uid);
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Aucun compte trouvé avec cet email.';
      case 'wrong-password':
        return 'Mot de passe incorrect.';
      case 'email-already-in-use':
        return 'Cet email est déjà utilisé.';
      case 'weak-password':
        return 'Le mot de passe est trop faible (min. 6 caractères).';
      case 'invalid-email':
        return 'Adresse email invalide.';
      default:
        return e.message ?? 'Erreur d\'authentification.';
    }
  }
}
