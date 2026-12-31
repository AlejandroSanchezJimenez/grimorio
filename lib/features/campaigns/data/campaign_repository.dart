import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/firebase/firebase_bootstrap.dart';
import '../../auth/data/auth_repository.dart';
import '../../characters/domain/volkrum_character.dart';
import '../domain/campaign.dart';

class CampaignRepository {
  CampaignRepository();

  static const _uuid = Uuid();
  final Map<String, Campaign> _localCampaigns = {};
  final Map<String, Map<String, CharacterSheet>> _localSheets = {};
  final Map<String, List<SharedRoll>> _localRolls = {};
  final _localController = StreamController<void>.broadcast();

  CollectionReference<Map<String, dynamic>> get _campaignsRef =>
      FirebaseFirestore.instance.collection('campaigns');

  String _generateInviteCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  Stream<List<Campaign>> watchUserCampaigns(String uid) {
    if (!FirebaseBootstrap.isReady || uid.startsWith('local-')) {
      return _localStream(() => _localCampaigns.values
          .where((c) => c.memberUids.contains(uid))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)));
    }

    return _campaignsRef
        .where('memberUids', arrayContains: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => Campaign.fromMap(d.data()))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return list;
    });
  }

  Stream<Campaign?> watchCampaign(String campaignId) {
    if (!FirebaseBootstrap.isReady) {
      return _localStream(() => _localCampaigns[campaignId]);
    }
    return _campaignsRef.doc(campaignId).snapshots().map(
          (doc) => doc.exists && doc.data() != null
              ? Campaign.fromMap(doc.data()!)
              : null,
        );
  }

  Stream<List<SharedRoll>> watchRolls(String campaignId) {
    if (!FirebaseBootstrap.isReady) {
      return _localStream(
        () => List.unmodifiable(_localRolls[campaignId] ?? const []),
      );
    }

    return _campaignsRef
        .doc(campaignId)
        .collection('rolls')
        .orderBy('createdAt', descending: true)
        .limit(30)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => SharedRoll.fromMap(d.data())).toList(),
        );
  }

  Stream<CharacterSheet?> watchMemberSheet({
    required String campaignId,
    required String memberUid,
  }) {
    if (!FirebaseBootstrap.isReady) {
      return _localStream(() => _localSheets[campaignId]?[memberUid]);
    }

    return _campaignsRef
        .doc(campaignId)
        .collection('sheets')
        .doc(memberUid)
        .snapshots()
        .map(
          (doc) => doc.exists && doc.data() != null
              ? CharacterSheet.fromMap(doc.data()!)
              : null,
        );
  }

  Stream<T> _localStream<T>(T Function() getter) async* {
    yield getter();
    await for (final _ in _localController.stream) {
      yield getter();
    }
  }

  Future<Campaign> createCampaign({
    required String name,
    required String description,
    required AppUser creator,
    required bool sheetsPublicToAll,
    VolkrumCharacter? initialCharacter,
  }) async {
    final now = DateTime.now();
    final id = _uuid.v4();
    final member = CampaignMember(
      uid: creator.uid,
      displayName: creator.displayName ?? creator.email,
      characterId: initialCharacter?.id ?? 'master',
      characterName: initialCharacter?.activeSheet.survivorName ?? 'Master',
      characterClass: initialCharacter?.activeSheet.characterClass ?? 'DM',
      characterLevel: initialCharacter?.activeSheet.level ?? 1,
      portraitUrl: initialCharacter?.activeSheet.portraitUrl ?? '',
      armorClass: initialCharacter?.activeSheet.armorClass ?? 10,
      currentHp: initialCharacter?.activeSheet.currentHp ?? 10,
      maxHp: initialCharacter?.activeSheet.maxHp ?? 10,
      joinedAt: now,
    );

    final campaign = Campaign(
      id: id,
      name: name.trim(),
      description: description.trim(),
      inviteCode: _generateInviteCode(),
      masterUid: creator.uid,
      masterName: creator.displayName ?? creator.email,
      sheetsPublicToAll: sheetsPublicToAll,
      memberUids: [creator.uid],
      members: {creator.uid: member},
      createdAt: now,
      updatedAt: now,
    );

    if (!FirebaseBootstrap.isReady || creator.uid.startsWith('local-')) {
      _localCampaigns[id] = campaign;
      if (initialCharacter != null) {
        _localSheets.putIfAbsent(id, () => {})[creator.uid] =
            initialCharacter.activeSheet;
      }
      _localController.add(null);
      return campaign;
    }

    await _campaignsRef.doc(id).set(campaign.toMap());
    if (initialCharacter != null) {
      await _campaignsRef
          .doc(id)
          .collection('sheets')
          .doc(creator.uid)
          .set(initialCharacter.activeSheet.toMap());
    }
    return campaign;
  }

  Future<Campaign> joinCampaignByCode({
    required String inviteCode,
    required AppUser user,
    required VolkrumCharacter character,
  }) async {
    final code = inviteCode.trim().toUpperCase();
    Campaign? target;

    if (!FirebaseBootstrap.isReady || user.uid.startsWith('local-')) {
      target = _localCampaigns.values
          .where((c) => c.inviteCode == code)
          .firstOrNull;
    } else {
      final snap = await _campaignsRef
          .where('inviteCode', isEqualTo: code)
          .limit(1)
          .get();
      if (snap.docs.isNotEmpty) {
        target = Campaign.fromMap(snap.docs.first.data());
      }
    }

    if (target == null) {
      throw StateError('No existe ninguna campaña con el código "$code".');
    }

    final now = DateTime.now();
    final sheet = character.activeSheet;
    final member = CampaignMember(
      uid: user.uid,
      displayName: user.displayName ?? user.email,
      characterId: character.id,
      characterName: sheet.survivorName,
      characterClass: sheet.characterClass,
      characterLevel: sheet.level,
      portraitUrl: sheet.portraitUrl,
      armorClass: sheet.armorClass,
      currentHp: sheet.currentHp,
      maxHp: sheet.maxHp,
      joinedAt: now,
    );

    final nextUids = Set<String>.from(target.memberUids)..add(user.uid);
    final nextMembers = Map<String, CampaignMember>.from(target.members)
      ..[user.uid] = member;

    final updated = target.copyWith(
      memberUids: nextUids.toList(),
      members: nextMembers,
      updatedAt: now,
    );

    if (!FirebaseBootstrap.isReady || user.uid.startsWith('local-')) {
      _localCampaigns[updated.id] = updated;
      _localSheets.putIfAbsent(updated.id, () => {})[user.uid] = sheet;
      _localController.add(null);
      return updated;
    }

    await _campaignsRef.doc(updated.id).set(updated.toMap());
    await _campaignsRef
        .doc(updated.id)
        .collection('sheets')
        .doc(user.uid)
        .set(sheet.toMap());
    return updated;
  }

  Future<void> updateCampaignSettings({
    required Campaign campaign,
    String? masterUid,
    String? masterName,
    bool? sheetsPublicToAll,
  }) async {
    final updated = campaign.copyWith(
      masterUid: masterUid,
      masterName: masterName,
      sheetsPublicToAll: sheetsPublicToAll,
      updatedAt: DateTime.now(),
    );

    if (!FirebaseBootstrap.isReady || campaign.masterUid.startsWith('local-')) {
      _localCampaigns[updated.id] = updated;
      _localController.add(null);
      return;
    }

    await _campaignsRef.doc(updated.id).set(updated.toMap());
  }

  Future<void> syncMemberSheet({
    required Campaign campaign,
    required String uid,
    required CharacterSheet sheet,
  }) async {
    final existing = campaign.members[uid];
    if (existing != null) {
      final updatedMember = CampaignMember(
        uid: uid,
        displayName: existing.displayName,
        characterId: existing.characterId,
        characterName: sheet.survivorName,
        characterClass: sheet.characterClass,
        characterLevel: sheet.level,
        portraitUrl: sheet.portraitUrl,
        armorClass: sheet.armorClass,
        currentHp: sheet.currentHp,
        maxHp: sheet.maxHp,
        joinedAt: existing.joinedAt,
      );
      final nextMembers = Map<String, CampaignMember>.from(campaign.members)
        ..[uid] = updatedMember;
      final updatedCampaign = campaign.copyWith(
        members: nextMembers,
        updatedAt: DateTime.now(),
      );

      if (!FirebaseBootstrap.isReady || uid.startsWith('local-')) {
        _localCampaigns[campaign.id] = updatedCampaign;
        _localSheets.putIfAbsent(campaign.id, () => {})[uid] = sheet;
        _localController.add(null);
        return;
      }

      await _campaignsRef.doc(campaign.id).set(updatedCampaign.toMap());
      await _campaignsRef
          .doc(campaign.id)
          .collection('sheets')
          .doc(uid)
          .set(sheet.toMap());
    }
  }

  Future<void> broadcastRoll({
    required String campaignId,
    required SharedRoll roll,
  }) async {
    if (!FirebaseBootstrap.isReady || roll.uid.startsWith('local-')) {
      final list = _localRolls.putIfAbsent(campaignId, () => []);
      list.insert(0, roll);
      if (list.length > 30) list.removeLast();
      _localController.add(null);
      return;
    }

    await _campaignsRef
        .doc(campaignId)
        .collection('rolls')
        .doc(roll.id)
        .set(roll.toMap());
  }

  Future<void> clearRolls(String campaignId) async {
    if (!FirebaseBootstrap.isReady || campaignId.startsWith('local-')) {
      _localRolls[campaignId] = [];
      _localController.add(null);
      return;
    }

    final snap =
        await _campaignsRef.doc(campaignId).collection('rolls').get();
    for (final doc in snap.docs) {
      await doc.reference.delete();
    }
  }
}

final campaignRepositoryProvider = Provider<CampaignRepository>((ref) {
  return CampaignRepository();
});

final userCampaignsProvider = StreamProvider<List<Campaign>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return const Stream.empty();
  return ref.watch(campaignRepositoryProvider).watchUserCampaigns(user.uid);
});
