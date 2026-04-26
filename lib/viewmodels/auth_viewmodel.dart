import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/repositories/auth_repository.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';
import '../models/user_model.dart';

class AuthViewModel extends ChangeNotifier {
  final IAuthRepository _authRepository;
  final FirestoreService _firestoreService = FirestoreService();

  String? _currentFetchingUid;
  UserModel? _currentUserModel;
  
  bool _isLoading = false;
  bool _isRoleLoading = false;
  String? _errorMessage;
  StreamSubscription<User?>? _authSubscription;

  // Getters
  User? get user => _authRepository.currentUser;
  UserModel? get currentUserModel => _currentUserModel;
  bool get isAdmin => _currentUserModel?.isAdmin ?? false;
  String get cafeteria => _currentUserModel?.cafeteria ?? 'Oyibi';
  bool get isLoading => _isLoading;
  bool get isRoleLoading => _isRoleLoading;
  String? get errorMessage => _errorMessage;

  AuthViewModel({IAuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepositoryImpl() {
    init();
  }

  void init() {
    _authSubscription = _authRepository.authStateChanges.listen((User? user) async {
      if (user?.uid == _currentFetchingUid && user != null) return;
      
      _errorMessage = null;

      if (user != null) {
        _currentFetchingUid = user.uid;
        await _loadUserRole(user.uid);
      } else {
        _currentFetchingUid = null;
        _currentUserModel = null;
        _isLoading = false;
        notifyListeners();
      }
    });
  }

  Future<void> _loadUserRole(String uid) async {
    _isRoleLoading = true;
    notifyListeners();

    try {
      final userData = await _firestoreService.getUserData(uid);
      _currentUserModel = UserModel.fromMap(userData, uid);
      // Save FCM Token for notifications
      await NotificationService().saveTokenToDatabase(uid);
    } catch (e) {
      _errorMessage = e.toString();
      _currentUserModel = null;
      await _authRepository.signOut();
    } finally {
      _isRoleLoading = false;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _errorMessage = null;
    _setGeneralLoading(true);
    try {
      await _authRepository.signInWithEmailAndPassword(email, password);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setGeneralLoading(false);
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String cafeteria,
    bool isAdmin = false,
  }) async {
    _errorMessage = null;
    _setGeneralLoading(true);
    try {
      final credential = await _authRepository.createUserWithEmailAndPassword(email, password);
      
      if (credential.user != null) {
        final newUserModel = UserModel(
          uid: credential.user!.uid,
          email: email,
          isAdmin: isAdmin, // Should typically be false for generic sign-ups
          name: name,
          cafeteria: cafeteria,
        );

        await _firestoreService.createUserProfile(
          credential.user!.uid, 
          newUserModel.toMap()
        );
      }
      return true;
    } catch (e) {
      if (e.toString().contains('Firestore') || !e.toString().contains('FirebaseAuth')) {
        final currentUser = _authRepository.currentUser;
        if (currentUser != null) {
          await currentUser.delete();
        }
      }
      _errorMessage = e.toString();
      return false;
    } finally {
      _setGeneralLoading(false);
    }
  }

  Future<bool> resetPassword(String email) async {
    _errorMessage = null;
    _setGeneralLoading(true);
    try {
      await _authRepository.sendPasswordResetEmail(email);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setGeneralLoading(false);
    }
  }

  Future<void> logout() async {
    _errorMessage = null;
    try {
      if (user != null) {
        await NotificationService().deleteTokenFromDatabase(user!.uid);
      }
      await _authRepository.signOut();
      _resetState();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void _setGeneralLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _resetState() {
    _currentUserModel = null;
    _isLoading = false;
    _isRoleLoading = false;
    _errorMessage = null;
    _currentFetchingUid = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}

