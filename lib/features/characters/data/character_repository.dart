import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/firebase/firebase_bootstrap.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/volkrum_character.dart';

class CharacterRepository {
  CharacterRepository();

  static const _uuid = Uuid();
  final Map<String, List<VolkrumCharacter>> _localStore = {};
  final _localController =
      StreamController<List<VolkrumCharacter>>.broadcast();

  CollectionReference<Map<String, dynamic>> _userCharactersRef(String userId) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('characters');
  }

  Stream<List<VolkrumCharacter>> watchCharacters(String userId) {
    if (!FirebaseBootstrap.isReady || userId.startsWith('local-')) {
      _localStore.putIfAbsent(userId, () => []);
      return _localStream(userId);
    }

    return _userCharactersRef(userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => VolkrumCharacter.fromMap(doc.data()))
              .toList(),
        );
  }

  Stream<List<VolkrumCharacter>> _localStream(String userId) async* {
    yield List.unmodifiable(_localStore[userId] ?? const []);
    await for (final _ in _localController.stream) {
      yield List.unmodifiable(_localStore[userId] ?? const []);
    }
  }

  Future<VolkrumCharacter> createCharacter({
    required String userId,
    required CharacterSheet initialLvl1Sheet,
  }) async {
    final now = DateTime.now();
    final character = VolkrumCharacter(
      id: _uuid.v4(),
      userId: userId,
      baseLvl1: initialLvl1Sheet.copyWith(level: 1),
      activeSheet: initialLvl1Sheet.copyWith(level: 1),
      createdAt: now,
      updatedAt: now,
    );

    await saveCharacter(character);
    return character;
  }

  Future<void> saveCharacter(VolkrumCharacter character) async {
    final updated = character.copyWith(updatedAt: DateTime.now());
    if (!FirebaseBootstrap.isReady || character.userId.startsWith('local-')) {
      final list = _localStore.putIfAbsent(character.userId, () => []);
      final index = list.indexWhere((c) => c.id == updated.id);
      if (index >= 0) {
        list[index] = updated;
      } else {
        list.insert(0, updated);
      }
      _localController.add(list);
      return;
    }

    await _userCharactersRef(character.userId)
        .doc(updated.id)
        .set(updated.toMap());
  }

  Future<void> deleteCharacter({
    required String userId,
    required String characterId,
  }) async {
    if (!FirebaseBootstrap.isReady || userId.startsWith('local-')) {
      final list = _localStore[userId];
      if (list != null) {
        list.removeWhere((c) => c.id == characterId);
        _localController.add(list);
      }
      return;
    }

    await _userCharactersRef(userId).doc(characterId).delete();
  }
}

final characterRepositoryProvider = Provider<CharacterRepository>((ref) {
  return CharacterRepository();
});

final charactersStreamProvider = StreamProvider<List<VolkrumCharacter>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return const Stream.empty();
  return ref.watch(characterRepositoryProvider).watchCharacters(user.uid);
});
