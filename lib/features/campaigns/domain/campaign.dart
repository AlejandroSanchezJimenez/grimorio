import 'package:flutter/foundation.dart';
import '../../characters/domain/dice_roller.dart';

@immutable
class CampaignMember {
  const CampaignMember({
    required this.uid,
    required this.displayName,
    required this.characterId,
    required this.characterName,
    this.characterClass = '',
    this.characterLevel = 1,
    this.portraitUrl = '',
    this.armorClass = 10,
    this.currentHp = 10,
    this.maxHp = 10,
    required this.joinedAt,
  });

  final String uid;
  final String displayName;
  final String characterId;
  final String characterName;
  final String characterClass;
  final int characterLevel;
  final String portraitUrl;
  final int armorClass;
  final int currentHp;
  final int maxHp;
  final DateTime joinedAt;

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'displayName': displayName,
        'characterId': characterId,
        'characterName': characterName,
        'characterClass': characterClass,
        'characterLevel': characterLevel,
        'portraitUrl': portraitUrl,
        'armorClass': armorClass,
        'currentHp': currentHp,
        'maxHp': maxHp,
        'joinedAt': joinedAt.toIso8601String(),
      };

  factory CampaignMember.fromMap(Map<String, dynamic> map) => CampaignMember(
        uid: map['uid'] as String? ?? '',
        displayName: map['displayName'] as String? ?? 'Jugador',
        characterId: map['characterId'] as String? ?? '',
        characterName: map['characterName'] as String? ?? 'Sin personaje',
        characterClass: map['characterClass'] as String? ?? '',
        characterLevel: (map['characterLevel'] as num?)?.toInt() ?? 1,
        portraitUrl: map['portraitUrl'] as String? ?? '',
        armorClass: (map['armorClass'] as num?)?.toInt() ?? 10,
        currentHp: (map['currentHp'] as num?)?.toInt() ?? 10,
        maxHp: (map['maxHp'] as num?)?.toInt() ?? 10,
        joinedAt: DateTime.tryParse(map['joinedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

@immutable
class Campaign {
  const Campaign({
    required this.id,
    required this.name,
    this.description = '',
    required this.inviteCode,
    required this.masterUid,
    required this.masterName,
    this.sheetsPublicToAll = true,
    this.memberUids = const [],
    this.members = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final String inviteCode;
  final String masterUid;
  final String masterName;
  final bool sheetsPublicToAll;
  final List<String> memberUids;
  final Map<String, CampaignMember> members;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool canViewSheet(String viewerUid, String targetMemberUid) {
    if (viewerUid == targetMemberUid) return true;
    if (viewerUid == masterUid) return true;
    return sheetsPublicToAll && memberUids.contains(viewerUid);
  }

  Campaign copyWith({
    String? name,
    String? description,
    String? masterUid,
    String? masterName,
    bool? sheetsPublicToAll,
    List<String>? memberUids,
    Map<String, CampaignMember>? members,
    DateTime? updatedAt,
  }) {
    return Campaign(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      inviteCode: inviteCode,
      masterUid: masterUid ?? this.masterUid,
      masterName: masterName ?? this.masterName,
      sheetsPublicToAll: sheetsPublicToAll ?? this.sheetsPublicToAll,
      memberUids: memberUids ?? this.memberUids,
      members: members ?? this.members,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'inviteCode': inviteCode,
        'masterUid': masterUid,
        'masterName': masterName,
        'sheetsPublicToAll': sheetsPublicToAll,
        'memberUids': memberUids,
        'members': members.map((k, v) => MapEntry(k, v.toMap())),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Campaign.fromMap(Map<String, dynamic> map) {
    final rawMembers = map['members'] as Map<String, dynamic>? ?? {};
    final parsedMembers = <String, CampaignMember>{};
    for (final entry in rawMembers.entries) {
      if (entry.value is Map<String, dynamic>) {
        parsedMembers[entry.key] =
            CampaignMember.fromMap(entry.value as Map<String, dynamic>);
      }
    }

    return Campaign(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? 'Campaña',
      description: map['description'] as String? ?? '',
      inviteCode: map['inviteCode'] as String? ?? '',
      masterUid: map['masterUid'] as String? ?? '',
      masterName: map['masterName'] as String? ?? 'Master',
      sheetsPublicToAll: map['sheetsPublicToAll'] as bool? ?? true,
      memberUids: (map['memberUids'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      members: parsedMembers,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

@immutable
class SharedRoll {
  const SharedRoll({
    required this.id,
    required this.uid,
    required this.playerName,
    required this.characterName,
    required this.label,
    required this.expression,
    required this.rolls,
    required this.modifier,
    required this.total,
    this.isCrit = false,
    this.isFumble = false,
    this.mode = RollMode.normal,
    required this.createdAt,
  });

  final String id;
  final String uid;
  final String playerName;
  final String characterName;
  final String label;
  final String expression;
  final List<int> rolls;
  final int modifier;
  final int total;
  final bool isCrit;
  final bool isFumble;
  final RollMode mode;
  final DateTime createdAt;

  String get breakdown {
    final modText = modifier == 0
        ? ''
        : (modifier > 0 ? ' + $modifier' : ' - ${modifier.abs()}');
    return '[${rolls.join(', ')}]$modText';
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'playerName': playerName,
        'characterName': characterName,
        'label': label,
        'expression': expression,
        'rolls': rolls,
        'modifier': modifier,
        'total': total,
        'isCrit': isCrit,
        'isFumble': isFumble,
        'mode': mode.name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SharedRoll.fromMap(Map<String, dynamic> map) => SharedRoll(
        id: map['id'] as String? ?? '',
        uid: map['uid'] as String? ?? '',
        playerName: map['playerName'] as String? ?? 'Jugador',
        characterName: map['characterName'] as String? ?? '',
        label: map['label'] as String? ?? 'Tirada',
        expression: map['expression'] as String? ?? '1d20',
        rolls: (map['rolls'] as List<dynamic>? ?? const [])
            .map((e) => (e as num).toInt())
            .toList(),
        modifier: (map['modifier'] as num?)?.toInt() ?? 0,
        total: (map['total'] as num?)?.toInt() ?? 0,
        isCrit: map['isCrit'] as bool? ?? false,
        isFumble: map['isFumble'] as bool? ?? false,
        mode: RollMode.values.firstWhere(
          (m) => m.name == map['mode'],
          orElse: () => RollMode.normal,
        ),
        createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
