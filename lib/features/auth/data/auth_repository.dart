import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:donkey/features/auth/domain/models/user_profile.dart';
import 'package:donkey/core/constants/app_constants.dart';

class AuthRepository extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserProfile? _currentUser;
  bool _isLoading = true;
  String? _lastAuthError;

  AuthRepository({String? currentUserId}) {
    _initializeAuth();
  }

  UserProfile? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  String? get lastAuthError => _lastAuthError;

  Future<void> _initializeAuth() async {
    _isLoading = true;
    _lastAuthError = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final firebaseUser = _auth.currentUser;

      if (firebaseUser != null && !firebaseUser.isAnonymous) {
        final savedRole = prefs.getString(AppConstants.keyUserRole) ?? "companion";
        final savedMascot = prefs.getString(AppConstants.keySelectedMascot) ?? "donkey";
        final hasCompletedOnboarding = prefs.getBool(AppConstants.keyHasCompletedOnboarding) ?? true;

        try {
          final doc = await _firestore.collection("users").doc(firebaseUser.uid).get();
          if (doc.exists && doc.data() != null) {
            _currentUser = UserProfile.fromMap(doc.data()!);
          } else {
            _currentUser = UserProfile(
              id: firebaseUser.uid,
              displayName: firebaseUser.displayName ?? "Donkey Friend",
              email: firebaseUser.email,
              avatarMascotId: savedMascot,
              role: savedRole,
              isAnonymous: false,
              hasCompletedOnboarding: hasCompletedOnboarding,
            );
            await _initializeNewUserProfile(firebaseUser.uid, _currentUser!);
          }
        } catch (e) {
          debugPrint("Firestore fetch error on auth init: $e");
          _currentUser = UserProfile(
            id: firebaseUser.uid,
            displayName: firebaseUser.displayName ?? "Donkey Friend",
            email: firebaseUser.email,
            avatarMascotId: savedMascot,
            role: savedRole,
            isAnonymous: false,
            hasCompletedOnboarding: hasCompletedOnboarding,
          );
        }
      } else {
        _currentUser = null;
      }
    } catch (e) {
      debugPrint("Auth initialization error: $e");
      _currentUser = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _initializeNewUserProfile(String userId, UserProfile profile) async {
    try {
      await _firestore.collection("users").doc(userId).set(profile.toMap(), SetOptions(merge: true));

      // Initialize default notification preferences
      await _firestore
          .collection("users")
          .doc(userId)
          .collection("notificationPreferences")
          .doc("settings")
          .set({
        "remindersEnabled": true,
        "circleAlertsEnabled": true,
        "sosAlertsEnabled": true,
        "highPriorityAlarms": true,
        "soundEnabled": true,
        "vibrationEnabled": true,
        "createdAt": FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Initialize default safety preferences
      await _firestore
          .collection("users")
          .doc(userId)
          .collection("safetyPreferences")
          .doc("settings")
          .set({
        "shakeSosEnabled": false,
        "autoShareLocationOnSos": true,
        "locationDurationMinutes": 60,
        "createdAt": FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Initialize new user profile error: $e");
    }
  }

  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _lastAuthError = null;
    notifyListeners();

    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = userCredential.user;
      final cleanName = name.trim().isEmpty ? "Donkey Friend" : name.trim();
      if (firebaseUser != null) {
        await firebaseUser.updateDisplayName(cleanName);
      }

      final userId = firebaseUser?.uid ?? "user_${DateTime.now().millisecondsSinceEpoch}";
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.keyUserRole, "companion");
      await prefs.setString(AppConstants.keySelectedMascot, "donkey");
      await prefs.setBool(AppConstants.keyHasCompletedOnboarding, false);

      _currentUser = UserProfile(
        id: userId,
        displayName: cleanName,
        email: email.trim(),
        avatarMascotId: "donkey",
        role: "companion",
        isAnonymous: false,
        hasCompletedOnboarding: false,
      );

      await _initializeNewUserProfile(userId, _currentUser!);
    } catch (e) {
      _lastAuthError = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _lastAuthError = null;
    notifyListeners();

    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = userCredential.user;
      final userId = firebaseUser?.uid ?? "user_${DateTime.now().millisecondsSinceEpoch}";
      final prefs = await SharedPreferences.getInstance();

      try {
        final doc = await _firestore.collection("users").doc(userId).get();
        if (doc.exists && doc.data() != null) {
          _currentUser = UserProfile.fromMap(doc.data()!);
          await prefs.setString(AppConstants.keySelectedMascot, _currentUser!.avatarMascotId);
          await prefs.setBool(AppConstants.keyHasCompletedOnboarding, _currentUser!.hasCompletedOnboarding);
        } else {
          final hasCompletedOnboarding = prefs.getBool(AppConstants.keyHasCompletedOnboarding) ?? true;
          final savedMascot = prefs.getString(AppConstants.keySelectedMascot) ?? "donkey";
          _currentUser = UserProfile(
            id: userId,
            displayName: firebaseUser?.displayName ?? "Donkey Friend",
            email: firebaseUser?.email ?? email.trim(),
            avatarMascotId: savedMascot,
            role: "companion",
            isAnonymous: false,
            hasCompletedOnboarding: hasCompletedOnboarding,
          );
          await _initializeNewUserProfile(userId, _currentUser!);
        }
      } catch (e) {
        debugPrint("Firestore fetch error on login: $e");
        final hasCompletedOnboarding = prefs.getBool(AppConstants.keyHasCompletedOnboarding) ?? true;
        final savedMascot = prefs.getString(AppConstants.keySelectedMascot) ?? "donkey";
        _currentUser = UserProfile(
          id: userId,
          displayName: firebaseUser?.displayName ?? "Donkey Friend",
          email: firebaseUser?.email ?? email.trim(),
          avatarMascotId: savedMascot,
          role: "companion",
          isAnonymous: false,
          hasCompletedOnboarding: hasCompletedOnboarding,
        );
      }
    } catch (e) {
      _lastAuthError = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signInWithGoogle() async {
    _isLoading = true;
    _lastAuthError = null;
    notifyListeners();

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId: '77587363844-a2324rbtfefqqq82jvii5gbho0ld3mg6.apps.googleusercontent.com',
      );
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        // User cancelled login flow
        _isLoading = false;
        notifyListeners();
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      final firebaseUser = userCredential.user;
      final userId = firebaseUser?.uid ?? "google_user_${DateTime.now().millisecondsSinceEpoch}";
      final prefs = await SharedPreferences.getInstance();

      final displayName = firebaseUser?.displayName ?? googleUser.displayName ?? "Donkey Friend";
      final email = firebaseUser?.email ?? googleUser.email;

      try {
        final doc = await _firestore.collection("users").doc(userId).get();
        if (doc.exists && doc.data() != null) {
          _currentUser = UserProfile.fromMap(doc.data()!);
          await prefs.setString(AppConstants.keySelectedMascot, _currentUser!.avatarMascotId);
          await prefs.setBool(AppConstants.keyHasCompletedOnboarding, _currentUser!.hasCompletedOnboarding);
        } else {
          final savedMascot = prefs.getString(AppConstants.keySelectedMascot) ?? "donkey";
          _currentUser = UserProfile(
            id: userId,
            displayName: displayName,
            email: email,
            avatarMascotId: savedMascot,
            role: "companion",
            isAnonymous: false,
            hasCompletedOnboarding: false,
          );
          await _initializeNewUserProfile(userId, _currentUser!);
        }
      } catch (e) {
        debugPrint("Firestore Google sign in sync error: $e");
        final savedMascot = prefs.getString(AppConstants.keySelectedMascot) ?? "donkey";
        _currentUser = UserProfile(
          id: userId,
          displayName: displayName,
          email: email,
          avatarMascotId: savedMascot,
          role: "companion",
          isAnonymous: false,
          hasCompletedOnboarding: false,
        );
      }
    } catch (e) {
      debugPrint("Google sign in error: $e");
      _lastAuthError = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendPasswordReset({required String email}) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    _isLoading = true;
    _lastAuthError = null;
    notifyListeners();

    try {
      try {
        final GoogleSignIn googleSignIn = GoogleSignIn();
        await googleSignIn.signOut();
      } catch (_) {}
      await _auth.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.keyHasCompletedOnboarding);
      _currentUser = null;
    } catch (e) {
      debugPrint("Sign out error: $e");
      _currentUser = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> completeOnboarding({required String selectedMascotId}) async {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(
      avatarMascotId: selectedMascotId,
      hasCompletedOnboarding: true,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keySelectedMascot, selectedMascotId);
    await prefs.setBool(AppConstants.keyHasCompletedOnboarding, true);
    notifyListeners();

    try {
      await _firestore
          .collection("users")
          .doc(_currentUser!.id)
          .set(_currentUser!.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint("Firestore complete onboarding error: $e");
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
