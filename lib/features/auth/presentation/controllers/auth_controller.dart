import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../domain/entities/user_entity.dart';

class AuthController extends AsyncNotifier<UserEntity?> {
  late AuthRemoteDatasource _datasource;

  @override
  Future<UserEntity?> build() async {
    _datasource = ref.read(authDatasourceProvider);
    final user = _datasource.currentUser;
    return user != null ? _mapUser(user) : null;
  }

  Future<String?> signInWithEmail(String email, String password) async {
    state = const AsyncLoading();
    try {
      final user = await _datasource.signInWithEmail(email, password);
      state = AsyncData(_mapUser(user));
      return null;
    } catch (e) {
      state = const AsyncData(null);
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<String?> signUpWithEmail(
      String email, String password, String displayName) async {
    state = const AsyncLoading();
    try {
      final user =
          await _datasource.signUpWithEmail(email, password, displayName);
      state = AsyncData(_mapUser(user));
      return null;
    } catch (e) {
      state = const AsyncData(null);
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<String?> signInWithGoogle() async {
    state = const AsyncLoading();
    try {
      final user = await _datasource.signInWithGoogle();
      state = AsyncData(_mapUser(user));
      return null;
    } catch (e) {
      state = const AsyncData(null);
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<void> signOut() async {
    await _datasource.signOut();
    state = const AsyncData(null);
  }

  Future<String?> sendPasswordReset(String email) async {
    try {
      await _datasource.sendPasswordReset(email);
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  UserEntity _mapUser(User user) => UserEntity(
        id: user.uid,
        email: user.email ?? '',
        name: user.displayName,
        photoUrl: user.photoURL,
        createdAt: user.metadata.creationTime ?? DateTime.now(),
      );
}

final authDatasourceProvider = Provider<AuthRemoteDatasource>((ref) {
  return AuthRemoteDatasourceImpl();
});

final authControllerProvider =
    AsyncNotifierProvider<AuthController, UserEntity?>(() {
  return AuthController();
});

final currentUserProvider = Provider<UserEntity?>((ref) {
  return ref.watch(authControllerProvider).valueOrNull;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider) != null;
});
