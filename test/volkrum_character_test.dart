import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:roleamos/features/campaigns/domain/campaign.dart';
import 'package:roleamos/features/characters/domain/dice_roller.dart';
import 'package:roleamos/features/characters/domain/volkrum_character.dart';

void main() {
  group('VolkrumCharacter model', () {
    test('has 18 Volkrum skills including Folclore y Saber Prohibido', () {
      expect(volkrumSkills.length, 18);
      final ids = volkrumSkills.map((s) => s.id).toSet();
      expect(ids.contains('folclore'), isTrue);
      expect(ids.contains('saber_prohibido'), isTrue);
    });

    test('calculates modifiers and proficiency bonus accurately', () {
      const sheet = CharacterSheet(
        survivorName: 'Test',
        level: 5,
        abilities: {
          Ability.strength: 8,
          Ability.dexterity: 16,
          Ability.constitution: 13,
          Ability.intelligence: 12,
          Ability.wisdom: 10,
          Ability.charisma: 15,
        },
        skills: {
          'sigilo': SkillEntry(proficiency: SkillProficiency.proficient),
          'engano': SkillEntry(
            proficiency: SkillProficiency.expertise,
            manualBonus: 1,
          ),
        },
      );

      expect(sheet.proficiencyBonus, 3);
      expect(sheet.abilityModifier(Ability.strength), -1);
      expect(sheet.abilityModifier(Ability.dexterity), 3);
      expect(sheet.skillBonus('sigilo'), 6); // +3 DEX + 3 prof
      expect(sheet.skillBonus('engano'), 9); // +2 CAR + 6 exp + 1 manual
    });

    test('roundtrip serialization keeps baseLvl1 separate from activeSheet', () {
      final sample = VolkrumCharacter.sampleExample(userId: 'user-1');
      final leveled = sample.copyWith(
        activeSheet: sample.activeSheet.copyWith(
          level: 3,
          currentHp: 18,
          maxHp: 21,
          corruptionLevel: 3,
          activeConditions: {VolkrumCondition.envenenado},
        ),
      );

      final restored = VolkrumCharacter.fromMap(leveled.toMap());
      expect(restored.baseLvl1.level, 1);
      expect(restored.baseLvl1.maxHp, 10);
      expect(restored.baseLvl1.corruptionLevel, 0);
      expect(restored.baseLvl1.activeConditions, isEmpty);
      expect(restored.baseLvl1.skillBonus('percepcion'), 5);
      expect(restored.baseLvl1.skillBonus('sigilo'), 4);

      expect(restored.activeSheet.level, 3);
      expect(restored.activeSheet.maxHp, 21);
      expect(restored.activeSheet.currentHp, 18);
      expect(restored.activeSheet.corruptionLevel, 3);
      expect(
        restored.activeSheet.activeConditions,
        {VolkrumCondition.envenenado},
      );
    });

    test('applyDamage absorbs tempHp first and applyHealing resets death saves',
        () {
      const sheet = CharacterSheet(
        survivorName: 'Test',
        maxHp: 12,
        currentHp: 10,
        tempHp: 4,
        deathFailures: 2,
        deathSuccesses: 1,
      );

      final afterSmallHit = sheet.applyDamage(3);
      expect(afterSmallHit.tempHp, 1);
      expect(afterSmallHit.currentHp, 10);

      final afterBigHit = afterSmallHit.applyDamage(15);
      expect(afterBigHit.tempHp, 0);
      expect(afterBigHit.currentHp, 0);

      final downed = afterBigHit.copyWith(deathFailures: 2, deathSuccesses: 1);
      final healed = downed.applyHealing(5);
      expect(healed.currentHp, 5);
      expect(healed.deathFailures, 0);
      expect(healed.deathSuccesses, 0);
    });

    test('shortRest and longRest restore resources and hit dice properly', () {
      const sheet = CharacterSheet(
        survivorName: 'Test',
        level: 4,
        maxHp: 28,
        currentHp: 10,
        hitDiceRemaining: 3,
        classResourceMax: 4,
        classResourceUsed: 3,
        deathFailures: 1,
      );

      final afterShort = sheet.shortRest(hitDiceSpent: 2, rolledHealing: 9);
      expect(afterShort.currentHp, 19);
      expect(afterShort.hitDiceRemaining, 1);
      expect(afterShort.classResourceUsed, 0);

      final afterLong = afterShort.longRest();
      expect(afterLong.currentHp, 28);
      expect(afterLong.hitDiceRemaining, 3); // 1 + (4 ~/ 2) = 3
      expect(afterLong.classResourceUsed, 0);
      expect(afterLong.deathFailures, 0);
    });

    test('levelUp increments level, HP, hitDice and preserves levelNotes', () {
      const sheet = CharacterSheet(
        survivorName: 'Test',
        level: 2,
        maxHp: 16,
        currentHp: 14,
        hitDiceRemaining: 2,
      );

      final leveled = sheet.levelUp(hpGain: 6, note: 'Sendero del Albur');
      expect(leveled.level, 3);
      expect(leveled.maxHp, 22);
      expect(leveled.currentHp, 20);
      expect(leveled.hitDiceRemaining, 3);
      expect(leveled.levelNotes[3], 'Sendero del Albur');

      final roundtrip = CharacterSheet.fromMap(leveled.toMap());
      expect(roundtrip.levelNotes[3], 'Sendero del Albur');
    });
  });

  group('DiceRoller', () {
    test('rolls d20 with deterministic seed and parses damage expression', () {
      final roller = DiceRoller(Random(42));
      final atk = roller.rollD20(
        label: 'Estoque',
        modifier: 5,
        mode: RollMode.advantage,
        damageExpression: '1d8+3 perf.',
      );
      expect(atk.rolls.length, 2);
      expect(atk.chosenRoll, max(atk.rolls[0], atk.rolls[1]));
      expect(atk.total, atk.chosenRoll! + 5);

      final dmg = roller.rollExpression(
        label: 'Daño Estoque',
        expression: '1d8+3 perf.',
      );
      expect(dmg.expression, '1d8+3');
      expect(dmg.total, inInclusiveRange(4, 11));
    });
  });

  group('Campaign privacy & SharedRoll', () {
    test('enforces public vs master-only sheet visibility', () {
      final now = DateTime.now();
      final privateCampaign = Campaign(
        id: 'c1',
        name: 'Mesa Privada',
        inviteCode: 'ABC123',
        masterUid: 'master-1',
        masterName: 'Master',
        sheetsPublicToAll: false,
        memberUids: const ['master-1', 'p1', 'p2'],
        createdAt: now,
        updatedAt: now,
      );

      expect(privateCampaign.canViewSheet('master-1', 'p1'), isTrue);
      expect(privateCampaign.canViewSheet('p1', 'p1'), isTrue);
      expect(privateCampaign.canViewSheet('p1', 'p2'), isFalse);

      final publicCampaign = privateCampaign.copyWith(sheetsPublicToAll: true);
      expect(publicCampaign.canViewSheet('p1', 'p2'), isTrue);
    });
  });
}
