import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class AuthResult {
  final bool success;
  final String? message;
  final bool isDemoMode;
  final User? user;

  const AuthResult({
    required this.success,
    this.message,
    this.isDemoMode = false,
    this.user,
  });
}

class FirebaseAuthService {
  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  FirebaseAuth? get _auth => isFirebaseReady ? FirebaseAuth.instance : null;

  User? get currentUser => _auth?.currentUser;

  Stream<User?> get authStateChanges =>
      _auth?.authStateChanges() ?? const Stream<User?>.empty();

  Future<AuthResult> signInWithGoogle() async {
    if (!isFirebaseReady) {
      return const AuthResult(
        success: true,
        isDemoMode: true,
        message: 'Firebase henüz bağlı değil. Demo Google hesabıyla giriş yapıldı.',
      );
    }

    try {
      final provider = GoogleAuthProvider()
        ..addScope('email')
        ..addScope('profile')
        ..setCustomParameters({'prompt': 'select_account'});

      final UserCredential credential;
      if (kIsWeb) {
        credential = await _auth!.signInWithPopup(provider);
      } else {
        credential = await _auth!.signInWithProvider(provider);
      }

      return AuthResult(
        success: true,
        user: credential.user,
        message: 'Google hesabıyla giriş yapıldı.',
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, message: _mapAuthError(e.code));
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Google ile giriş sırasında hata oluştu: $e',
      );
    }
  }

  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.isEmpty) {
      return const AuthResult(
        success: false,
        message: 'Lütfen e-posta ve şifre alanlarını doldurun.',
      );
    }

    if (!isFirebaseReady) {
      return const AuthResult(
        success: true,
        isDemoMode: true,
        message: 'Firebase henüz bağlı değil. Yerel demo oturumu açıldı.',
      );
    }

    try {
      final credential = await _auth!.signInWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      return AuthResult(
        success: true,
        user: credential.user,
        message: 'Giriş başarılı.',
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, message: _mapAuthError(e.code));
    } catch (e) {
      return AuthResult(success: false, message: 'Giriş yapılamadı: $e');
    }
  }

  Future<AuthResult> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    if (trimmedName.isEmpty || trimmedEmail.isEmpty || password.length < 6) {
      return const AuthResult(
        success: false,
        message: 'Ad soyad, geçerli bir e-posta ve en az 6 karakterli şifre girin.',
      );
    }

    if (!isFirebaseReady) {
      return const AuthResult(
        success: true,
        isDemoMode: true,
        message: 'Firebase henüz bağlı değil. Yerel demo hesabı oluşturuldu.',
      );
    }

    try {
      final credential = await _auth!.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      await credential.user?.updateDisplayName(trimmedName);
      await credential.user?.reload();

      return AuthResult(
        success: true,
        user: _auth!.currentUser,
        message: 'Hesabınız oluşturuldu ve buluta kaydedildi.',
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, message: _mapAuthError(e.code));
    } catch (e) {
      return AuthResult(success: false, message: 'Kayıt olunamadı: $e');
    }
  }

  Future<AuthResult> sendPasswordReset(String email) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || !trimmedEmail.contains('@')) {
      return const AuthResult(
        success: false,
        message: 'Şifre sıfırlama için geçerli bir e-posta adresi girin.',
      );
    }

    if (!isFirebaseReady) {
      return const AuthResult(
        success: true,
        isDemoMode: true,
        message: 'Demo modunda şifre sıfırlama bağlantısı simüle edildi.',
      );
    }

    try {
      await _auth!.sendPasswordResetEmail(email: trimmedEmail);
      return const AuthResult(
        success: true,
        message: 'Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.',
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, message: _mapAuthError(e.code));
    } catch (e) {
      return AuthResult(success: false, message: 'İşlem başarısız: $e');
    }
  }

  Future<void> signOut() async {
    if (isFirebaseReady) {
      await _auth!.signOut();
    }
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return 'Google giriş penceresi kapatıldı.';
      case 'popup-blocked':
        return 'Tarayıcı açılır pencereyi engelledi. Lütfen pop-up izni verin.';
      case 'user-not-found':
      case 'invalid-credential':
        return 'E-posta veya şifre hatalı.';
      case 'wrong-password':
        return 'Şifre hatalı.';
      case 'email-already-in-use':
        return 'Bu e-posta adresi zaten kayıtlı.';
      case 'weak-password':
        return 'Şifre çok zayıf (en az 6 karakter olmalı).';
      case 'invalid-email':
        return 'Geçersiz e-posta adresi.';
      case 'operation-not-allowed':
        return 'Bu giriş yöntemi Firebase Console üzerinde etkinleştirilmemiş.';
      case 'unauthorized-domain':
        return 'Bu alan adı Firebase Authentication yetkili domain listesinde değil.';
      default:
        return 'Kimlik doğrulama hatası ($code).';
    }
  }
}

final FirebaseAuthService authService = FirebaseAuthService();
