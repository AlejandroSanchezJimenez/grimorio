import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/firebase/firebase_bootstrap.dart';

@immutable
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.isLocalDemo = false,
  });

  final String uid;
  final String email;
  final String? displayName;
  final bool isLocalDemo;
}

class AuthRepository {
  AuthRepository();

  final _localUserController = StreamController<AppUser?>.broadcast();
  AppUser? _localUser;

  Stream<AppUser?> authStateChanges() {
    if (!FirebaseBootstrap.isReady) {
      return _localStream();
    }
    return FirebaseAuth.instance.authStateChanges().map((user) {
      if (user == null) return null;
      return AppUser(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
      );
    });
  }

  Stream<AppUser?> _localStream() async* {
    yield _localUser;
    yield* _localUserController.stream;
  }

  AppUser? get currentUser {
    if (!FirebaseBootstrap.isReady) return _localUser;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
  }

  Future<AppUser> signInWithEmail(String email, String password) async {
    if (!FirebaseBootstrap.isReady) {
      _localUser = AppUser(
        uid: 'local-${email.hashCode}',
        email: email,
        displayName: email.split('@').first,
        isLocalDemo: true,
      );
      _localUserController.add(_localUser);
      return _localUser!;
    }

    final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    return AppUser(
      uid: user.uid,
      email: user.email ?? email,
      displayName: user.displayName,
    );
  }

  Future<AppUser> registerWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    if (!FirebaseBootstrap.isReady) {
      _localUser = AppUser(
        uid: 'local-${email.hashCode}',
        email: email,
        displayName: displayName.isEmpty ? email.split('@').first : displayName,
        isLocalDemo: true,
      );
      _localUserController.add(_localUser);
      return _localUser!;
    }

    final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (displayName.trim().isNotEmpty) {
      await cred.user!.updateDisplayName(displayName.trim());
    }
    final user = cred.user!;
    return AppUser(
      uid: user.uid,
      email: user.email ?? email,
      displayName: displayName.trim().isEmpty ? null : displayName.trim(),
    );
  }

  Future<AppUser> signInWithGoogle() async {
    if (!FirebaseBootstrap.isReady) {
      _localUser = const AppUser(
        uid: 'local-google-demo',
        email: 'aventurero@volkrum.local',
        displayName: 'Aventurero (Demo)',
        isLocalDemo: true,
      );
      _localUserController.add(_localUser);
      return _localUser!;
    }

    final provider = GoogleAuthProvider();
    final UserCredential cred;
    if (kIsWeb) {
      cred = await FirebaseAuth.instance.signInWithPopup(provider);
    } else {
      cred = await FirebaseAuth.instance.signInWithProvider(provider);
    }
    final user = cred.user!;
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
  }

  Future<void> signInAsGuestDemo() async {
    _localUser = const AppUser(
      uid: 'local-guest',
      email: 'invitado@volkrum.local',
      displayName: 'Superviviente Invitado',
      isLocalDemo: true,
    );
    _localUserController.add(_localUser);
  }

  Future<void> signOut() async {
    _localUser = null;
    _localUserController.add(null);
    if (FirebaseBootstrap.isReady) {
      await FirebaseAuth.instance.signOut();
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    if (!FirebaseBootstrap.isReady) return;
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> updateDisplayName(String displayName) async {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return;
    if (!FirebaseBootstrap.isReady) {
      if (_localUser != null) {
        _localUser = AppUser(
          uid: _localUser!.uid,
          email: _localUser!.email,
          displayName: trimmed,
          isLocalDemo: true,
        );
        _localUserController.add(_localUser);
      }
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await user.updateDisplayName(trimmed);
      await user.reload();
    }
  }

  /// Borra todas las fichas del usuario en Firestore y elimina su cuenta de Auth.
  Future<void> deleteAccount() async {
    if (!FirebaseBootstrap.isReady) {
      _localUser = null;
      _localUserController.add(null);
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final charsSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('characters')
        .get();
    for (final doc in charsSnap.docs) {
      await doc.reference.delete();
    }

    await user.delete();
    _localUser = null;
    _localUserController.add(null);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});
