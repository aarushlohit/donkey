import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:donkey/features/auth/domain/models/user_profile.dart';
import 'package:donkey/core/constants/app_constants.dart';

class AuthRepository extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  UserProfile? _currentUser;
  bool _isLoading = true;

  AuthRepository({String? currentUserId}) {
    _initializeAuth();
  }

  UserProfile? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  Future<void> _initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedRole = prefs.getString(AppConstants.keyUserRole) ?? "companion";
      final savedMascot = prefs.getString(AppConstants.keySelectedMascot) ?? "donkey";

      User? firebaseUser = _auth.currentUser;
      if (firebaseUser == null) {
        try {
          final userCredential = await _auth.signInAnonymously();
          firebaseUser = userCredential.user;
        } catch (e) {
          debugPrint("Anonymous sign-in fallback: $e");
        }
      }

      final userId = firebaseUser?.uid ?? "local_user_${const Uuid().v4().substring(0, 8)}";
      
      _currentUser = UserProfile(
        id: userId,
        displayName: firebaseUser?.displayName ?? "Little Companion",
        email: firebaseUser?.email,
        avatarMascotId: savedMascot,
        role: savedRole,
        isAnonymous: firebaseUser?.isAnonymous ?? true,
      );

      // Sync user profile to Firestore
      if (firebaseUser != null) {
        _firestore
            .collection("users")
            .doc(userId)
            .set(_currentUser!.toMap(), SetOptions(merge: true))
            .catchError((err) {
          debugPrint("Profile Firestore sync error: $err");
        });
      }
    } catch (e) {
      debugPrint("Auth init error: $e");
      _currentUser = UserProfile(
        id: "offline_user",
        displayName: "Little Companion",
        avatarMascotId: "donkey",
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> switchRole(String newRole) async {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(role: newRole);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyUserRole, newRole);
    notifyListeners();

    try {
      await _firestore
          .collection("users")
          .doc(_currentUser!.id)
          .update({"role": newRole, "lastActive": DateTime.now().toIso8601String()});
    } catch (_) {}
  }

  Future<void> updateProfile({
    String? displayName,
    String? avatarMascotId,
  }) async {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(
      displayName: displayName ?? _currentUser!.displayName,
      avatarMascotId: avatarMascotId ?? _currentUser!.avatarMascotId,
    );

    final prefs = await SharedPreferences.getInstance();
    if (avatarMascotId != null) {
      await prefs.setString(AppConstants.keySelectedMascot, avatarMascotId);
    }
    notifyListeners();

    try {
      await _firestore
          .collection("users")
          .doc(_currentUser!.id)
          .set(_currentUser!.toMap(), SetOptions(merge: true));
    } catch (_) {}
  }
}
