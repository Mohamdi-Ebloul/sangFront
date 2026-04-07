import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Service to handle Firebase Phone OTP verification.
class PhoneAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? _verificationId;
  int? _resendToken;

  /// Send OTP to [phoneNumber] (E.164 format, e.g. "+22212345678").
  ///
  /// Returns a [Future] that completes when the code is sent.
  /// Throws on error.
  Future<void> sendOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
    void Function()? onAutoVerified,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {
        // Auto-verification (Android only)
        debugPrint('[PhoneAuthService] Auto-verified');
        onAutoVerified?.call();
      },
      verificationFailed: (FirebaseAuthException e) {
        debugPrint('[PhoneAuthService] Verification failed: ${e.message}');
        onError(e.message ?? 'La vérification a échoué');
      },
      codeSent: (String verificationId, int? resendToken) {
        debugPrint('[PhoneAuthService] Code sent to $phoneNumber');
        _verificationId = verificationId;
        _resendToken = resendToken;
        onCodeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
      forceResendingToken: _resendToken,
    );
  }

  /// Verify the [smsCode] entered by the user.
  ///
  /// Returns `true` if verification succeeds, `false` otherwise.
  Future<bool> verifyOtp(String smsCode) async {
    if (_verificationId == null) {
      debugPrint('[PhoneAuthService] No verification ID');
      return false;
    }

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: smsCode,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      // Sign out from Firebase Auth (we only use it for OTP, not auth)
      await _auth.signOut();

      return userCredential.user != null;
    } on FirebaseAuthException catch (e) {
      debugPrint('[PhoneAuthService] Verify OTP error: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('[PhoneAuthService] Verify OTP unexpected error: $e');
      return false;
    }
  }

  /// Resend OTP to the same number.
  Future<void> resendOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
  }) async {
    await sendOtp(
      phoneNumber: phoneNumber,
      onCodeSent: onCodeSent,
      onError: onError,
    );
  }

  void dispose() {
    _verificationId = null;
    _resendToken = null;
  }
}
