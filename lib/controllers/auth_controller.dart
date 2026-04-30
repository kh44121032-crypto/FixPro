/// Auth Controller with Firebase Integration
///
/// Manages user authentication and state using Firebase Auth
/// - Login/Signup with email & password
/// - User type detection (customer vs worker)
/// - User session management with Firestore
/// - Auth state listener for automatic login
///
/// Uses GetX for simple state management

import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import 'worker_controller.dart';
import 'booking_controller.dart';

class AuthController extends GetxController {
  // Firebase instances
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Observable user (null = not logged in)
  final Rx<User?> currentUser = Rx<User?>(null);

  // Loading state
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Listen to Firebase Auth state changes
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  /// Handle Firebase Auth state changes
  Future<void> _onAuthStateChanged(firebase_auth.User? firebaseUser) async {
    if (firebaseUser != null) {
      // User is signed in, load from Firestore
      await _loadUserFromFirestore(firebaseUser.uid);
    } else {
      // User is signed out
      currentUser.value = null;
    }
  }

  /// Load user data from Firestore
  Future<bool> _loadUserFromFirestore(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        currentUser.value = User.fromJson({
          ...doc.data()!,
          'uid': uid,
        });
        return true;
      }
      return false;
    } catch (e) {
      // Error loading user from Firestore
      return false;
    }
  }

  /// Check if user is logged in
  bool get isLoggedIn => currentUser.value != null;

  /// Check if current user is a worker
  bool get isWorker => currentUser.value?.isWorker ?? false;

  /// Check if current user is a customer
  bool get isCustomer => currentUser.value?.isCustomer ?? false;

  /// Get current user name (or 'Guest' if not logged in)
  String get userName => currentUser.value?.name ?? 'Guest';

  /// Login function with Firebase Auth
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      // Sign in with Firebase Auth
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Wait for actual Firestore data load
      final loaded = await _loadUserFromFirestore(userCredential.user!.uid);

      if (!loaded) {
        throw Exception('Failed to load user data');
      }

      // Reinitialize booking listener after login
      Get.find<BookingController>().reinitializeListener();

      Get.snackbar(
        'Success',
        'Welcome!',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      String message = 'Login failed';

      switch (e.code) {
        case 'user-not-found':
          message = 'No user found with this email';
          break;
        case 'wrong-password':
          message = 'Incorrect password';
          break;
        case 'invalid-email':
          message = 'Invalid email address';
          break;
        case 'user-disabled':
          message = 'This account has been disabled';
          break;
        default:
          message = e.message ?? 'Login failed';
      }

      Get.snackbar(
        'Login Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Sign up function with Firebase Auth + Firestore
  Future<bool> signUp({
    required String name,
    required String email,
    required String phone,
    required String city,
    required String password,
    required UserType userType,
  }) async {
    try {
      isLoading.value = true;

      // Create user with Firebase Auth
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;

      // Create user document in Firestore
      final userData = User(
        uid: uid,
        name: name,
        email: email,
        phone: phone,
        userType: userType,
        location: city,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(uid).set(userData.toJson());

      // Update display name in Firebase Auth
      await credential.user!.updateDisplayName(name);

      // If worker, create worker profile
      if (userType == UserType.worker) {
        final workerController = Get.find<WorkerController>();
        await workerController.createWorkerProfile(
          userId: uid,
          name: name,
          email: email,
          phone: phone,
          location: city,
        );
      }

      // Wait for user data to load from Firestore
      await Future.delayed(const Duration(milliseconds: 500));

      // Reinitialize booking listener after signup
      Get.find<BookingController>().reinitializeListener();

      Get.snackbar(
        'Success',
        'Account created!',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      String message = 'Sign up failed';

      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email is already registered';
          break;
        case 'invalid-email':
          message = 'Invalid email address';
          break;
        case 'weak-password':
          message = 'Password is too weak';
          break;
        default:
          message = e.message ?? 'Sign up failed';
      }

      Get.snackbar(
        'Sign Up Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      isLoading.value = true;

      await _auth.sendPasswordResetEmail(email: email);

      Get.snackbar(
        'Success',
        'Link sent to $email',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      String message = 'Failed to send reset email';

      switch (e.code) {
        case 'user-not-found':
          message = 'No account found with this email';
          break;
        case 'invalid-email':
          message = 'Invalid email address';
          break;
        default:
          message = e.message ?? 'Failed to send reset email';
      }

      Get.snackbar(
        'Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Logout function
  Future<void> logout() async {
    try {
      await _auth.signOut();
      currentUser.value = null;

      Get.snackbar(
        'Success',
        'logged out',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to log out',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Update user profile in Firestore
  Future<void> updateProfile(User updatedUser) async {
    try {
      if (updatedUser.uid.isEmpty) return;

      final updateData = updatedUser.copyWith(
        updatedAt: DateTime.now(),
      ).toJson();

      await _firestore.collection('users').doc(updatedUser.uid).update(updateData);

      currentUser.value = updatedUser.copyWith(updatedAt: DateTime.now());

      Get.snackbar(
        'Success',
        'Profile updated',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
