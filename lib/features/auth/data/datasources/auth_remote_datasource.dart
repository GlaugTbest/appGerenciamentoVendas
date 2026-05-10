import 'dart:io' show Platform;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/errors/exceptions.dart';

abstract class AuthRemoteDatasource {
  Future<User> signInWithEmail(String email, String password);
  Future<User> signUpWithEmail(String email, String password, String displayName);
  Future<User> signInWithGoogle();
  Future<void> signOut();
  Future<void> sendPasswordReset(String email);
  User? get currentUser;
  Stream<User?> get authStateChanges;
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  AuthRemoteDatasourceImpl({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  @override
  Future<User> signInWithEmail(String email, String password) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user == null) {
        throw const AuthException(message: 'Usuário não encontrado');
      }
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _mapFirebaseError(e.code));
    } catch (e) {
      throw AuthException(message: 'Erro inesperado: ${e.toString()}');
    }
  }

  @override
  Future<User> signUpWithEmail(
      String email, String password, String displayName) async {
    try {
      final credential =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user == null) {
        throw const AuthException(message: 'Erro ao criar conta');
      }
      await credential.user!.updateDisplayName(displayName.trim());
      await credential.user!.reload();
      return _firebaseAuth.currentUser!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _mapFirebaseError(e.code));
    } catch (e) {
      throw AuthException(message: 'Erro inesperado: ${e.toString()}');
    }
  }

  @override
  Future<User> signInWithGoogle() async {
    // Google Sign-In só funciona nativamente no Android e iOS.
    // No Windows/Web, o plugin google_sign_in_web exige clientId configurado.
    if (kIsWeb) {
      throw const AuthException(
        message: 'Login com Google não disponível na versão web',
      );
    }
    if (!Platform.isAndroid && !Platform.isIOS) {
      throw const AuthException(
        message: 'Login com Google disponível apenas no aplicativo Android',
      );
    }

    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw const AuthException(message: 'Login cancelado');
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      if (userCredential.user == null) {
        throw const AuthException(message: 'Erro ao autenticar com Google');
      }
      return userCredential.user!;
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _mapFirebaseError(e.code));
    } catch (e) {
      throw AuthException(
        message: 'Erro ao autenticar com Google. Verifique sua conexão.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _mapFirebaseError(e.code));
    }
  }

  @override
  User? get currentUser => _firebaseAuth.currentUser;

  @override
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  String _mapFirebaseError(String code) {
    switch (code) {
      // Códigos legados (Firebase SDK < 5)
      case 'wrong-password':
        return 'Senha incorreta';
      // Código moderno (Firebase SDK >= 5) — unifica user-not-found + wrong-password
      case 'invalid-credential':
        return 'E-mail ou senha incorretos';
      case 'user-not-found':
        return 'Usuário não encontrado';
      case 'invalid-email':
        return 'E-mail inválido';
      case 'user-disabled':
        return 'Conta desativada. Entre em contato com o suporte';
      case 'too-many-requests':
        return 'Muitas tentativas. Aguarde alguns minutos e tente novamente';
      case 'network-request-failed':
        return 'Sem conexão. Verifique sua internet';
      case 'operation-not-allowed':
        return 'Método de login não habilitado. Contate o suporte';
      case 'account-exists-with-different-credential':
        return 'Já existe uma conta com este e-mail usando outro método de login';
      case 'email-already-in-use':
        return 'Este e-mail já está em uso';
      case 'weak-password':
        return 'Senha muito fraca. Use pelo menos 6 caracteres';
      case 'requires-recent-login':
        return 'Sessão expirada. Faça login novamente';
      default:
        return 'Erro de autenticação ($code). Tente novamente';
    }
  }
}
