import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../shared/models/user_model.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _errorMessage;
  bool _hasResolvedInitialAuth = false;
  bool _isUserDataLoaded = false;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get hasResolvedInitialAuth => _hasResolvedInitialAuth;
  bool get isUserDataLoaded => _isUserDataLoaded;
  bool get hasPasswordProvider =>
      _auth.currentUser?.providerData.any((p) => p.providerId == 'password') ??
      false;
  bool get hasGoogleProvider =>
      _auth.currentUser?.providerData.any(
        (p) => p.providerId == 'google.com',
      ) ??
      false;

  AuthProvider() {
    _initializeGoogleSignIn();
    _initializeAuthListener();
  }

  void _initializeAuthListener() {
    // Listen to auth changes
    _auth.authStateChanges().listen(_onAuthStateChanged, onError: (e) {
      debugPrint('Auth state listener error: $e');
      _hasResolvedInitialAuth = true;
      notifyListeners();
    });

    // Failsafe timeout: ensure auth is resolved within 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (!_hasResolvedInitialAuth) {
        debugPrint(
            'Auth resolution timeout - proceeding with unauthenticated state');
        _hasResolvedInitialAuth = true;
        notifyListeners();
      }
    });
  }

  void _initializeGoogleSignIn() {
    try {
      unawaited(_googleSignIn.initialize().catchError((e) {
        debugPrint('GoogleSignIn initialization error: $e');
        return null;
      }));
    } catch (e) {
      debugPrint('GoogleSignIn initialization exception: $e');
    }
  }

  void _onAuthStateChanged(User? firebaseUser) {
    _hasResolvedInitialAuth = true;
    if (firebaseUser == null) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = null;
      _user = null;
      _isUserDataLoaded = true;
      notifyListeners();
      return;
    }

    _status = AuthStatus.authenticated;
    _errorMessage = null;
    _isUserDataLoaded = false;
    notifyListeners();
    unawaited(_loadUserData(firebaseUser.uid));
  }

  Future<void> _loadUserData(String uid) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(uid)
          .get()
          .timeout(const Duration(seconds: 4));
      if (doc.exists) {
        _user = UserModel.fromMap(doc.data()!, doc.id);
      }
    } on TimeoutException {
      // Keep auth state usable even if Firestore is temporarily unreachable.
    } catch (_) {}
    _isUserDataLoaded = true;
    notifyListeners();
  }

  Future<void> waitForUserData({
    Duration timeout = const Duration(milliseconds: 800),
  }) async {
    if (_isUserDataLoaded) return;

    final completer = Completer<void>();

    void listener() {
      if (_isUserDataLoaded && !completer.isCompleted) {
        completer.complete();
      }
    }

    addListener(listener);
    try {
      await completer.future.timeout(timeout);
    } catch (_) {
      // Ignore timeout; callers can continue with the best available auth state.
    } finally {
      removeListener(listener);
    }
  }

  Future<bool> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    _setLoading();
    final normalizedEmail = email.trim().toLowerCase();
    try {
      final credential = await _auth
          .createUserWithEmailAndPassword(
            email: normalizedEmail,
            password: password,
          )
          .timeout(const Duration(seconds: 20));

      _status = AuthStatus.authenticated;
      _isUserDataLoaded = false;
      unawaited(sendVerificationEmail());
      _clearError();
      notifyListeners();
      final uid = credential.user?.uid;
      if (uid != null) {
        unawaited(_loadUserData(uid));
      }
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_authErrorMessage(e.code));
      return false;
    } on TimeoutException {
      _setError(
        'Login is taking too long. Please check your internet connection and try again.',
      );
      return false;
    } catch (_) {
      _setError('Something went wrong. Please try again.');
      return false;
    }
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _setLoading();
    final normalizedEmail = email.trim().toLowerCase();
    try {
      final credential = await _auth
          .signInWithEmailAndPassword(
            email: normalizedEmail,
            password: password,
          )
          .timeout(const Duration(seconds: 20));

      final signedInEmail = credential.user?.email?.trim().toLowerCase() ?? '';
      if (signedInEmail.isNotEmpty && signedInEmail != normalizedEmail) {
        await signOut();
        _setError('Signed in account does not match the entered email.');
        return false;
      }

      _status = AuthStatus.authenticated;
      _isUserDataLoaded = false;
      _clearError();
      notifyListeners();
      final uid = credential.user?.uid;
      if (uid != null) {
        unawaited(_loadUserData(uid));
      }
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_authErrorMessage(e.code));
      return false;
    } on TimeoutException {
      _setError(
        'Login is taking too long. Please check your internet connection and try again.',
      );
      return false;
    } catch (_) {
      _setError('Something went wrong. Please try again.');
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    _setLoading();
    try {
      final lightweightAuth = _googleSignIn.attemptLightweightAuthentication();
      final googleUser = lightweightAuth == null
          ? await _googleSignIn.authenticate()
          : await lightweightAuth;
      if (googleUser == null) {
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return false;
      }
      final googleAuth = googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      final userCredential = await _auth
          .signInWithCredential(credential)
          .timeout(const Duration(seconds: 20));

      _status = AuthStatus.authenticated;
      _isUserDataLoaded = false;
      _clearError();
      notifyListeners();
      final uid = userCredential.user?.uid;
      if (uid != null) {
        unawaited(_loadUserData(uid));
      }
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_authErrorMessage(e.code));
      return false;
    } on TimeoutException {
      _setError(
        'Google sign-in is taking too long. Please check your internet connection and try again.',
      );
      return false;
    } catch (_) {
      _setError('Something went wrong. Please try again.');
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    _setLoading();
    try {
      await _auth
          .sendPasswordResetEmail(email: email)
          .timeout(const Duration(seconds: 20));
      _clearError();
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_authErrorMessage(e.code));
      return false;
    } on TimeoutException {
      _setError('Request is taking too long. Please try again.');
      return false;
    } catch (_) {
      _setError('Something went wrong. Please try again.');
      return false;
    }
  }

  Future<bool> confirmPasswordReset({
    required String code,
    required String newPassword,
  }) async {
    _setLoading();
    try {
      await _auth
          .confirmPasswordReset(code: code, newPassword: newPassword)
          .timeout(const Duration(seconds: 20));
      _clearError();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_authErrorMessage(e.code));
      return false;
    } on TimeoutException {
      _setError('Request is taking too long. Please try again.');
      return false;
    } catch (_) {
      _setError('Something went wrong. Please try again.');
      return false;
    }
  }

  Future<bool> changePassword({
    String? currentPassword,
    required String newPassword,
  }) async {
    var step = 'start';
    final user = _auth.currentUser;
    if (user == null) {
      _setError('You need to sign in again before changing password.');
      return false;
    }

    final userHasPasswordProvider = user.providerData.any(
      (p) => p.providerId == 'password',
    );
    final userHasGoogleProvider = user.providerData.any(
      (p) => p.providerId == 'google.com',
    );

    final email = user.email;
    if (email == null || email.isEmpty) {
      _setError('No email found for this account.');
      return false;
    }

    _setLoading();
    try {
      if (userHasPasswordProvider) {
        step = 'email_password_validation';
        if (currentPassword == null || currentPassword.isEmpty) {
          _setError('Current password is required.');
          return false;
        }

        step = 'email_password_prepare_credential';
        final trimmedCurrentPassword = currentPassword.trim();
        if (trimmedCurrentPassword.isEmpty) {
          _setError('Current password is required.');
          return false;
        }

        final trimmedNewPassword = newPassword.trim();
        if (trimmedNewPassword == trimmedCurrentPassword) {
          _setError('New password must be different from current password.');
          return false;
        }

        step = 'email_password_reauthenticate';
        final credential = EmailAuthProvider.credential(
          email: email,
          password: trimmedCurrentPassword,
        );

        await user
            .reauthenticateWithCredential(credential)
            .timeout(const Duration(seconds: 20));

        step = 'email_password_update';
        await user
            .updatePassword(newPassword)
            .timeout(const Duration(seconds: 20));
      } else if (userHasGoogleProvider) {
        step = 'google_sign_in';
        final lightweightAuth =
            _googleSignIn.attemptLightweightAuthentication();
        final googleUser = lightweightAuth == null
            ? await _googleSignIn.authenticate()
            : await lightweightAuth;
        if (googleUser == null) {
          _setError('Google re-authentication was cancelled.');
          return false;
        }

        final googleEmail = googleUser.email.trim();
        if (googleEmail.isEmpty ||
            googleEmail.toLowerCase() != email.toLowerCase()) {
          _setError('Please choose the same Google account to continue.');
          return false;
        }

        step = 'google_authentication';
        final googleAuth = googleUser.authentication;
        final googleCredential = GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
        );

        step = 'google_reauth';
        await user
            .reauthenticateWithCredential(googleCredential)
            .timeout(const Duration(seconds: 20));

        try {
          step = 'google_link_password_credential';
          final passwordCredential = EmailAuthProvider.credential(
            email: email,
            password: newPassword,
          );
          await user
              .linkWithCredential(passwordCredential)
              .timeout(const Duration(seconds: 20));
        } on FirebaseAuthException catch (e) {
          if (e.code == 'provider-already-linked') {
            step = 'google_update_password';
            await user
                .updatePassword(newPassword)
                .timeout(const Duration(seconds: 20));
          } else {
            rethrow;
          }
        }
      } else {
        _setError(
          'Unsupported account type. Please use email/password or Google sign-in.',
        );
        return false;
      }

      _status = AuthStatus.authenticated;
      _clearError();
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      final mapped = _authErrorMessage(e.code);
      final details = e.message == null || e.message!.trim().isEmpty
          ? ''
          : ' ${e.message!}';
      _setError('$mapped [${e.code}]$details');
      return false;
    } on TimeoutException {
      _setError('Request is taking too long at $step. Please try again.');
      return false;
    } on TypeError catch (e, stackTrace) {
      debugPrint('changePassword TypeError at step $step: $e');
      debugPrintStack(stackTrace: stackTrace);
      _setError(
        'Unexpected error at $step: ${e.runtimeType}. Please sign in again and retry.',
      );
      return false;
    } catch (e, stackTrace) {
      debugPrint('changePassword failed at step $step: $e');
      debugPrintStack(stackTrace: stackTrace);
      _setError(
        'Unexpected error at $step: ${e.runtimeType}. Please sign in again and retry.',
      );
      return false;
    }
  }

  Future<bool> saveProfile({
    required String name,
    required String gender,
    required int age,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;
    try {
      final userData = {
        'uid': uid,
        'email': _auth.currentUser!.email,
        'name': name,
        'gender': gender,
        'age': age,
        'createdAt': FieldValue.serverTimestamp(),
        'profileComplete': true,
      };
      await _firestore
          .collection('users')
          .doc(uid)
          .set(userData, SetOptions(merge: true))
          .timeout(const Duration(seconds: 20));
      await _auth.currentUser?.updateDisplayName(name);
      _user = UserModel(
        uid: uid,
        email: _auth.currentUser!.email ?? '',
        name: name,
        gender: gender,
        age: age,
        profileComplete: true,
      );
      notifyListeners();
      return true;
    } on TimeoutException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateUserName(String name) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      _setError('Please sign in again.');
      return false;
    }

    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      _setError('Name is required.');
      return false;
    }

    _setLoading();
    try {
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': _auth.currentUser?.email,
        'name': trimmedName,
        'updatedAt': FieldValue.serverTimestamp(),
        'profileComplete': true,
      }, SetOptions(merge: true)).timeout(const Duration(seconds: 20));

      await _auth.currentUser?.updateDisplayName(trimmedName);

      _user = UserModel(
        uid: uid,
        email: _auth.currentUser?.email ?? (_user?.email ?? ''),
        name: trimmedName,
        gender: _user?.gender ?? 'Not specified',
        age: _user?.age ?? 0,
        profileComplete: true,
      );

      _status = AuthStatus.authenticated;
      _clearError();
      notifyListeners();
      return true;
    } on TimeoutException {
      _setError('Request timed out. Please try again.');
      return false;
    } catch (_) {
      _setError('Could not update your name. Please try again.');
      return false;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }

  Future<bool> sendVerificationEmail() async {
    try {
      await _auth.currentUser?.sendEmailVerification().timeout(
            const Duration(seconds: 20),
          );
      return true;
    } catch (_) {
      return false;
    }
  }

  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
    notifyListeners();
  }

  void _setLoading() {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _status = AuthStatus.error;
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  String _authErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password. Please try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'expired-action-code':
        return 'Reset link has expired. Please request a new one.';
      case 'invalid-action-code':
        return 'Reset link is invalid. Please request a new one.';
      case 'missing-email':
        return 'Please enter an email address.';
      case 'requires-recent-login':
        return 'For security reasons, please sign in again and retry.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      case 'provider-already-linked':
        return 'This sign-in method is already linked to your account.';
      case 'credential-already-in-use':
        return 'This credential is already used by another account.';
      case 'account-exists-with-different-credential':
        return 'Account exists with a different sign-in method.';
      case 'operation-not-allowed':
        return 'This sign-in operation is not enabled in Firebase.';
      case 'user-token-expired':
        return 'Session expired. Please sign in again.';
      case 'invalid-user-token':
        return 'Invalid session. Please sign in again.';
      case 'null-check operator used on a null value':
        return 'Internal null value in password flow.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
