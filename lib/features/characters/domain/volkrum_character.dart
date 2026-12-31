import 'dart:math' as math;
import 'package:flutter/foundation.dart';

enum VolkrumCondition {
  agarrado('Agarrado', 'Velocidad 0.'),
  asustado('Asustado', 'Desventaja si ves la fuente; no puedes acercarte.'),
  aturdido(
    'Aturdido',
    'Incapacitado; fallas salvaciones FUE/DES; te atacan con ventaja.',
  ),
  cegado('Cegado', 'Desventaja al atacar; te atacan con ventaja.'),
  envenenado('Envenenado', 'Desventaja en ataques y pruebas.'),
  neutralizado(
    'Neutralizado',
    'Velocidad 0; desventaja al atacar; te atacan con ventaja.',
  ),
  tumbado('Tumbado', 'Desventaja al atacar; ventaja contra ti a 5 pies.'),
  inconsciente(
    'Inconsciente',
    'Indefenso; impactos a 5 pies son críticos.',
  ),
  concentracion(
    'Concentración',
    'Manteniendo un efecto activo (tirada de CON al recibir daño).',
  );

  const VolkrumCondition(this.label, this.summary);
  final String label;
  final String summary;
}

enum Ability {
  strength('FUE', 'Fuerza'),
  dexterity('DES', 'Destreza'),
  constitution('CON', 'Constitución'),
  intelligence('INT', 'Inteligencia'),
  wisdom('SAB', 'Sabiduría'),
  charisma('CAR', 'Carisma');

  const Ability(this.shortLabel, this.fullName);
  final String shortLabel;
  final String fullName;
}

enum SkillProficiency {
  none,
  proficient,
  expertise;

  int multiplier() {
    switch (this) {
      case SkillProficiency.none:
        return 0;
      case SkillProficiency.proficient:
        return 1;
      case SkillProficiency.expertise:
        return 2;
    }
  }
}

class VolkrumSkillDef {
  const VolkrumSkillDef(this.id, this.name, this.ability);
  final String id;
  final String name;
  final Ability ability;
}

/// Las 18 habilidades del sistema Volkrum (sustituye Arcano/Religión por Folclore y Saber Prohibido).
const List<VolkrumSkillDef> volkrumSkills = [
  VolkrumSkillDef('acrobacias', 'Acrobacias', Ability.dexterity),
  VolkrumSkillDef('atletismo', 'Atletismo', Ability.strength),
  VolkrumSkillDef('engano', 'Engaño', Ability.charisma),
  VolkrumSkillDef('folclore', 'Folclore y Superstición', Ability.intelligence),
  VolkrumSkillDef('historia', 'Historia', Ability.intelligence),
  VolkrumSkillDef('interpretacion', 'Interpretación', Ability.charisma),
  VolkrumSkillDef('intimidacion', 'Intimidación', Ability.charisma),
  VolkrumSkillDef('investigacion', 'Investigación', Ability.intelligence),
  VolkrumSkillDef('juego_manos', 'Juego de Manos', Ability.dexterity),
  VolkrumSkillDef('medicina', 'Medicina', Ability.wisdom),
  VolkrumSkillDef('naturaleza', 'Naturaleza', Ability.intelligence),
  VolkrumSkillDef('percepcion', 'Percepción', Ability.wisdom),
  VolkrumSkillDef('perspicacia', 'Perspicacia', Ability.wisdom),
  VolkrumSkillDef('persuasion', 'Persuasión', Ability.charisma),
  VolkrumSkillDef('saber_prohibido', 'Saber Prohibido', Ability.intelligence),
  VolkrumSkillDef('sigilo', 'Sigilo', Ability.dexterity),
  VolkrumSkillDef('supervivencia', 'Supervivencia', Ability.wisdom),
  VolkrumSkillDef('trato_animales', 'Trato con Animales', Ability.wisdom),
];

/// Los 6 hitos progresivos de Corrupción en Volkrum.
const List<String> corruptionStages = [
  'Animales nerviosos',
  'Pesadillas',
  'Ojos oscuros',
  'El latido',
  'Susurros',
  'Portador',
];

class LevelMilestone {
  const LevelMilestone({
    required this.level,
    required this.title,
    required this.summary,
  });

  final int level;
  final String title;
  final String summary;

  int get proficiencyBonus => 2 + ((level - 1) ~/ 4);
}

/// Progresión estándar de niveles (1–20) adaptada a Volkrum / D&D 5e.
const List<LevelMilestone> volkrumLevelMilestones = [
  LevelMilestone(
    level: 1,
    title: 'Despertar del Superviviente',
    summary: 'Origen, Trasfondo, competencias iniciales y rasgos base de clase.',
  ),
  LevelMilestone(
    level: 2,
    title: 'Pulso de Clase',
    summary: 'Desbloquea mecánicas clave y uso completo del recurso de clase.',
  ),
  LevelMilestone(
    level: 3,
    title: 'Elección de Sendero',
    summary: 'Eliges tu Sendero (subclase) y obtienes sus primeros rasgos.',
  ),
  LevelMilestone(
    level: 4,
    title: 'Mejora de Característica / Dote',
    summary: 'Suma +2 a un atributo (o +1/+1) o elige una Dote.',
  ),
  LevelMilestone(
    level: 5,
    title: 'Salto de Veterano (Comp. +3)',
    summary: 'Bono de competencia +3 · Ataque Extra o mejora mayor de clase.',
  ),
  LevelMilestone(
    level: 6,
    title: 'Rasgo de Sendero',
    summary: 'Nueva capacidad de tu Sendero o mejora de recurso.',
  ),
  LevelMilestone(
    level: 7,
    title: 'Templanza',
    summary: 'Rasgo defensivo o de utilidad avanzada de clase.',
  ),
  LevelMilestone(
    level: 8,
    title: 'Mejora de Característica / Dote',
    summary: 'Suma +2 a un atributo (o +1/+1) o elige una Dote.',
  ),
  LevelMilestone(
    level: 9,
    title: 'Maestría (Comp. +4)',
    summary: 'Bono de competencia +4 · Acceso a rasgos superiores.',
  ),
  LevelMilestone(
    level: 10,
    title: 'Rasgo de Sendero',
    summary: 'Evolución intermedia de tu Sendero.',
  ),
  LevelMilestone(
    level: 11,
    title: 'Tier Heroico',
    summary: 'Salto de daño/impacto de clase o tercer uso de maniobras.',
  ),
  LevelMilestone(
    level: 12,
    title: 'Mejora de Característica / Dote',
    summary: 'Suma +2 a un atributo (o +1/+1) o elige una Dote.',
  ),
  LevelMilestone(
    level: 13,
    title: 'Leyenda Viva (Comp. +5)',
    summary: 'Bono de competencia +5 · Nuevo umbral de supervivencia.',
  ),
  LevelMilestone(
    level: 14,
    title: 'Rasgo de Sendero',
    summary: 'Capacidad culminante o penúltima de tu Sendero.',
  ),
  LevelMilestone(
    level: 15,
    title: 'Voluntad Férrea',
    summary: 'Rasgo de resistencia mental o recuperación en combate.',
  ),
  LevelMilestone(
    level: 16,
    title: 'Mejora de Característica / Dote',
    summary: 'Suma +2 a un atributo (o +1/+1) o elige una Dote.',
  ),
  LevelMilestone(
    level: 17,
    title: 'Cúspide (Comp. +6)',
    summary: 'Bono de competencia +6 · Máximo potencial de clase.',
  ),
  LevelMilestone(
    level: 18,
    title: 'Dominio Absoluto',
    summary: 'Maestría sobre tu recurso de clase o movilidad.',
  ),
  LevelMilestone(
    level: 19,
    title: 'Mejora de Característica / Dote',
    summary: 'Última mejora de atributo o Dote épica.',
  ),
  LevelMilestone(
    level: 20,
    title: 'Apoteosis en Volkrum',
    summary: 'Rasgo final de clase (nivel máximo).',
  ),
];

@immutable
class SkillEntry {
  const SkillEntry({
    this.proficiency = SkillProficiency.none,
    this.manualBonus = 0,
  });

  final SkillProficiency proficiency;
  final int manualBonus;

  SkillEntry copyWith({
    SkillProficiency? proficiency,
    int? manualBonus,
  }) {
    return SkillEntry(
      proficiency: proficiency ?? this.proficiency,
      manualBonus: manualBonus ?? this.manualBonus,
    );
  }

  Map<String, dynamic> toMap() => {
        'proficiency': proficiency.name,
        'manualBonus': manualBonus,
      };

  factory SkillEntry.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const SkillEntry();
    return SkillEntry(
      proficiency: SkillProficiency.values.firstWhere(
        (e) => e.name == map['proficiency'],
        orElse: () => SkillProficiency.none,
      ),
      manualBonus: (map['manualBonus'] as num?)?.toInt() ?? 0,
    );
  }
}

@immutable
class WeaponAttack {
  const WeaponAttack({
    required this.name,
    this.attackBonus = '+0',
    this.damage = '1d6',
    this.rangeAndReload = 'Cuerpo a cuerpo',
    this.notes = '',
  });

  final String name;
  final String attackBonus;
  final String damage;
  final String rangeAndReload;
  final String notes;

  WeaponAttack copyWith({
    String? name,
    String? attackBonus,
    String? damage,
    String? rangeAndReload,
    String? notes,
  }) {
    return WeaponAttack(
      name: name ?? this.name,
      attackBonus: attackBonus ?? this.attackBonus,
      damage: damage ?? this.damage,
      rangeAndReload: rangeAndReload ?? this.rangeAndReload,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'attackBonus': attackBonus,
        'damage': damage,
        'rangeAndReload': rangeAndReload,
        'notes': notes,
      };

  factory WeaponAttack.fromMap(Map<String, dynamic> map) => WeaponAttack(
        name: map['name'] as String? ?? '',
        attackBonus: map['attackBonus'] as String? ?? '+0',
        damage: map['damage'] as String? ?? '',
        rangeAndReload: map['rangeAndReload'] as String? ?? '',
        notes: map['notes'] as String? ?? '',
      );
}

@immutable
class InventoryItem {
  const InventoryItem({
    required this.name,
    this.quantity = 1,
    this.notes = '',
    this.equipped = false,
  });

  final String name;
  final int quantity;
  final String notes;
  final bool equipped;

  InventoryItem copyWith({
    String? name,
    int? quantity,
    String? notes,
    bool? equipped,
  }) {
    return InventoryItem(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
      equipped: equipped ?? this.equipped,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'quantity': quantity,
        'notes': notes,
        'equipped': equipped,
      };

  factory InventoryItem.fromMap(Map<String, dynamic> map) => InventoryItem(
        name: map['name'] as String? ?? '',
        quantity: (map['quantity'] as num?)?.toInt() ?? 1,
        notes: map['notes'] as String? ?? '',
        equipped: map['equipped'] as bool? ?? false,
      );
}

@immutable
class SessionNote {
  const SessionNote({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String content;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SessionNote.fromMap(Map<String, dynamic> map) => SessionNote(
        id: map['id'] as String? ?? '',
        title: map['title'] as String? ?? 'Nota de sesión',
        content: map['content'] as String? ?? '',
        createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

@immutable
class CurrencyPurse {
  const CurrencyPurse({
    this.po = 0,
    this.dp = 0,
    this.pc = 0,
  });

  /// Piezas de Oro (PO), Doblones/Plata (DP), Piezas de Cobre (PC).
  final int po;
  final int dp;
  final int pc;

  CurrencyPurse copyWith({int? po, int? dp, int? pc}) => CurrencyPurse(
        po: po ?? this.po,
        dp: dp ?? this.dp,
        pc: pc ?? this.pc,
      );

  Map<String, dynamic> toMap() => {'po': po, 'dp': dp, 'pc': pc};

  factory CurrencyPurse.fromMap(Map<String, dynamic>? map) => CurrencyPurse(
        po: (map?['po'] as num?)?.toInt() ?? 0,
        dp: (map?['dp'] as num?)?.toInt() ?? 0,
        pc: (map?['pc'] as num?)?.toInt() ?? 0,
      );
}

@immutable
class CharacterSheet {
  const CharacterSheet({
    required this.survivorName,
    this.origin = '',
    this.characterClass = '',
    this.sendero = '',
    this.background = '',
    this.level = 1,
    this.xp = 0,
    this.portraitUrl = '',
    this.abilities = const {
      Ability.strength: 10,
      Ability.dexterity: 10,
      Ability.constitution: 10,
      Ability.intelligence: 10,
      Ability.wisdom: 10,
      Ability.charisma: 10,
    },
    this.savingThrowProficiencies = const {},
    this.savingThrowManualBonuses = const {},
    this.skills = const {},
    this.armorClass = 10,
    this.initiativeOverride,
    this.speed = '9 m',
    this.inspiration = false,
    this.maxHp = 10,
    this.currentHp = 10,
    this.tempHp = 0,
    this.hitDice = '1d8',
    this.hitDiceRemaining = 1,
    this.deathSuccesses = 0,
    this.deathFailures = 0,
    this.classSaveDc = 10,
    this.classResourceName = 'Recurso de clase',
    this.classResourceMax = 6,
    this.classResourceUsed = 0,
    this.attacks = const [],
    this.currency = const CurrencyPurse(),
    this.inventory = const [],
    this.proficienciesAndLanguages = '',
    this.age = '',
    this.height = '',
    this.weight = '',
    this.eyes = '',
    this.skin = '',
    this.hair = '',
    this.personalityTraits = '',
    this.ideals = '',
    this.bonds = '',
    this.flaws = '',
    this.featuresAndTraits = '',
    this.corruptionLevel = 0,
    this.allies = '',
    this.debts = '',
    this.enemies = '',
    this.backstory = '',
    this.sessionNotes = const [],
    this.activeConditions = const {},
    this.levelNotes = const {},
  });

  // Cabecera
  final String survivorName;
  final String origin;
  final String characterClass;
  final String sendero;
  final String background;
  final int level;
  final int xp;
  final String portraitUrl;

  // Atributos
  final Map<Ability, int> abilities;
  final Set<Ability> savingThrowProficiencies;
  final Map<Ability, int> savingThrowManualBonuses;
  final Map<String, SkillEntry> skills;

  // Combate y vitalidad
  final int armorClass;
  final int? initiativeOverride;
  final String speed;
  final bool inspiration;
  final int maxHp;
  final int currentHp;
  final int tempHp;
  final String hitDice;
  final int hitDiceRemaining;
  final int deathSuccesses;
  final int deathFailures;

  // Recurso de clase flexible (Volkrum)
  final int classSaveDc;
  final String classResourceName;
  final int classResourceMax;
  final int classResourceUsed;

  // Ataques y equipo
  final List<WeaponAttack> attacks;
  final CurrencyPurse currency;
  final List<InventoryItem> inventory;
  final String proficienciesAndLanguages;

  // Perfil físico y rasgos (Pág. 2)
  final String age;
  final String height;
  final String weight;
  final String eyes;
  final String skin;
  final String hair;
  final String personalityTraits;
  final String ideals;
  final String bonds;
  final String flaws;
  final String featuresAndTraits;

  // Corrupción y relaciones
  final int corruptionLevel;
  final String allies;
  final String debts;
  final String enemies;
  final String backstory;

  // Diario
  final List<SessionNote> sessionNotes;

  // Condiciones activas en combate
  final Set<VolkrumCondition> activeConditions;

  // Notas de progresión por nivel (1..20)
  final Map<int, String> levelNotes;

  int abilityScore(Ability ability) => abilities[ability] ?? 10;

  static int modifierForScore(int score) => ((score - 10) / 2).floor();

  int abilityModifier(Ability ability) =>
      modifierForScore(abilityScore(ability));

  int get proficiencyBonus => 2 + ((level.clamp(1, 20) - 1) ~/ 4);

  int get initiative =>
      initiativeOverride ?? abilityModifier(Ability.dexterity);

  int get passivePerception => 10 + skillBonus('percepcion');

  int savingThrowBonus(Ability ability) {
    final base = abilityModifier(ability);
    final prof = savingThrowProficiencies.contains(ability)
        ? proficiencyBonus
        : 0;
    final manual = savingThrowManualBonuses[ability] ?? 0;
    return base + prof + manual;
  }

  int skillBonus(String skillId) {
    final def = volkrumSkills.firstWhere(
      (s) => s.id == skillId,
      orElse: () => volkrumSkills.first,
    );
    final entry = skills[skillId] ?? const SkillEntry();
    final base = abilityModifier(def.ability);
    final prof = entry.proficiency.multiplier() * proficiencyBonus;
    return base + prof + entry.manualBonus;
  }

  /// Aplica daño absorbiendo primero los PG temporales (regla D&D 5e / Volkrum).
  CharacterSheet applyDamage(int amount) {
    if (amount <= 0) return this;
    final absorbedByTemp = math.min(tempHp, amount);
    final nextTemp = tempHp - absorbedByTemp;
    final remainingDamage = amount - absorbedByTemp;
    final nextHp = (currentHp - remainingDamage).clamp(0, maxHp);
    return copyWith(currentHp: nextHp, tempHp: nextTemp);
  }

  /// Aplica curación y limpia salvaciones de muerte si sale de 0 PG.
  CharacterSheet applyHealing(int amount) {
    if (amount <= 0) return this;
    final nextHp = (currentHp + amount).clamp(0, maxHp);
    final recoveredFromZero = currentHp == 0 && nextHp > 0;
    return copyWith(
      currentHp: nextHp,
      deathSuccesses: recoveredFromZero ? 0 : deathSuccesses,
      deathFailures: recoveredFromZero ? 0 : deathFailures,
    );
  }

  /// Descanso corto (1 h): gasta Dados de Golpe y restaura el recurso de clase.
  CharacterSheet shortRest({
    int hitDiceSpent = 0,
    int rolledHealing = 0,
  }) {
    final spent = hitDiceSpent.clamp(0, hitDiceRemaining);
    final base = rolledHealing > 0 ? applyHealing(rolledHealing) : this;
    return base.copyWith(
      hitDiceRemaining: hitDiceRemaining - spent,
      classResourceUsed: 0,
    );
  }

  /// Sube de nivel en la ficha activa sin tocar la versión baseLvl1.
  CharacterSheet levelUp({required int hpGain, String? note}) {
    if (level >= 20) return this;
    final nextLevel = level + 1;
    final safeGain = math.max(1, hpGain);
    final nextNotes = Map<int, String>.from(levelNotes);
    if (note != null && note.trim().isNotEmpty) {
      nextNotes[nextLevel] = note.trim();
    }
    return copyWith(
      level: nextLevel,
      maxHp: maxHp + safeGain,
      currentHp: currentHp + safeGain,
      hitDiceRemaining: (hitDiceRemaining + 1).clamp(0, nextLevel),
      levelNotes: nextNotes,
    );
  }

  /// Descanso largo (8 h): restaura PG máx, mitad de Dados de Golpe (mín. 1) y recursos.
  CharacterSheet longRest() {
    final recoveredDice = math.max(1, level ~/ 2);
    return copyWith(
      currentHp: maxHp,
      deathSuccesses: 0,
      deathFailures: 0,
      classResourceUsed: 0,
      hitDiceRemaining: (hitDiceRemaining + recoveredDice).clamp(0, level),
    );
  }

  CharacterSheet copyWith({
    String? survivorName,
    String? origin,
    String? characterClass,
    String? sendero,
    String? background,
    int? level,
    int? xp,
    String? portraitUrl,
    Map<Ability, int>? abilities,
    Set<Ability>? savingThrowProficiencies,
    Map<Ability, int>? savingThrowManualBonuses,
    Map<String, SkillEntry>? skills,
    int? armorClass,
    int? initiativeOverride,
    bool clearInitiativeOverride = false,
    String? speed,
    bool? inspiration,
    int? maxHp,
    int? currentHp,
    int? tempHp,
    String? hitDice,
    int? hitDiceRemaining,
    int? deathSuccesses,
    int? deathFailures,
    int? classSaveDc,
    String? classResourceName,
    int? classResourceMax,
    int? classResourceUsed,
    List<WeaponAttack>? attacks,
    CurrencyPurse? currency,
    List<InventoryItem>? inventory,
    String? proficienciesAndLanguages,
    String? age,
    String? height,
    String? weight,
    String? eyes,
    String? skin,
    String? hair,
    String? personalityTraits,
    String? ideals,
    String? bonds,
    String? flaws,
    String? featuresAndTraits,
    int? corruptionLevel,
    String? allies,
    String? debts,
    String? enemies,
    String? backstory,
    List<SessionNote>? sessionNotes,
    Set<VolkrumCondition>? activeConditions,
    Map<int, String>? levelNotes,
  }) {
    return CharacterSheet(
      survivorName: survivorName ?? this.survivorName,
      origin: origin ?? this.origin,
      characterClass: characterClass ?? this.characterClass,
      sendero: sendero ?? this.sendero,
      background: background ?? this.background,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      portraitUrl: portraitUrl ?? this.portraitUrl,
      abilities: abilities ?? this.abilities,
      savingThrowProficiencies:
          savingThrowProficiencies ?? this.savingThrowProficiencies,
      savingThrowManualBonuses:
          savingThrowManualBonuses ?? this.savingThrowManualBonuses,
      skills: skills ?? this.skills,
      armorClass: armorClass ?? this.armorClass,
      initiativeOverride: clearInitiativeOverride
          ? null
          : (initiativeOverride ?? this.initiativeOverride),
      speed: speed ?? this.speed,
      inspiration: inspiration ?? this.inspiration,
      maxHp: maxHp ?? this.maxHp,
      currentHp: currentHp ?? this.currentHp,
      tempHp: tempHp ?? this.tempHp,
      hitDice: hitDice ?? this.hitDice,
      hitDiceRemaining: hitDiceRemaining ?? this.hitDiceRemaining,
      deathSuccesses: deathSuccesses ?? this.deathSuccesses,
      deathFailures: deathFailures ?? this.deathFailures,
      classSaveDc: classSaveDc ?? this.classSaveDc,
      classResourceName: classResourceName ?? this.classResourceName,
      classResourceMax: classResourceMax ?? this.classResourceMax,
      classResourceUsed: classResourceUsed ?? this.classResourceUsed,
      attacks: attacks ?? this.attacks,
      currency: currency ?? this.currency,
      inventory: inventory ?? this.inventory,
      proficienciesAndLanguages:
          proficienciesAndLanguages ?? this.proficienciesAndLanguages,
      age: age ?? this.age,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      eyes: eyes ?? this.eyes,
      skin: skin ?? this.skin,
      hair: hair ?? this.hair,
      personalityTraits: personalityTraits ?? this.personalityTraits,
      ideals: ideals ?? this.ideals,
      bonds: bonds ?? this.bonds,
      flaws: flaws ?? this.flaws,
      featuresAndTraits: featuresAndTraits ?? this.featuresAndTraits,
      corruptionLevel: corruptionLevel ?? this.corruptionLevel,
      allies: allies ?? this.allies,
      debts: debts ?? this.debts,
      enemies: enemies ?? this.enemies,
      backstory: backstory ?? this.backstory,
      sessionNotes: sessionNotes ?? this.sessionNotes,
      activeConditions: activeConditions ?? this.activeConditions,
      levelNotes: levelNotes ?? this.levelNotes,
    );
  }

  Map<String, dynamic> toMap() => {
        'survivorName': survivorName,
        'origin': origin,
        'characterClass': characterClass,
        'sendero': sendero,
        'background': background,
        'level': level,
        'xp': xp,
        'portraitUrl': portraitUrl,
        'abilities': abilities.map((k, v) => MapEntry(k.name, v)),
        'savingThrowProficiencies':
            savingThrowProficiencies.map((e) => e.name).toList(),
        'savingThrowManualBonuses':
            savingThrowManualBonuses.map((k, v) => MapEntry(k.name, v)),
        'skills': skills.map((k, v) => MapEntry(k, v.toMap())),
        'armorClass': armorClass,
        'initiativeOverride': initiativeOverride,
        'speed': speed,
        'inspiration': inspiration,
        'maxHp': maxHp,
        'currentHp': currentHp,
        'tempHp': tempHp,
        'hitDice': hitDice,
        'hitDiceRemaining': hitDiceRemaining,
        'deathSuccesses': deathSuccesses,
        'deathFailures': deathFailures,
        'classSaveDc': classSaveDc,
        'classResourceName': classResourceName,
        'classResourceMax': classResourceMax,
        'classResourceUsed': classResourceUsed,
        'attacks': attacks.map((a) => a.toMap()).toList(),
        'currency': currency.toMap(),
        'inventory': inventory.map((i) => i.toMap()).toList(),
        'proficienciesAndLanguages': proficienciesAndLanguages,
        'age': age,
        'height': height,
        'weight': weight,
        'eyes': eyes,
        'skin': skin,
        'hair': hair,
        'personalityTraits': personalityTraits,
        'ideals': ideals,
        'bonds': bonds,
        'flaws': flaws,
        'featuresAndTraits': featuresAndTraits,
        'corruptionLevel': corruptionLevel,
        'allies': allies,
        'debts': debts,
        'enemies': enemies,
        'backstory': backstory,
        'sessionNotes': sessionNotes.map((n) => n.toMap()).toList(),
        'activeConditions': activeConditions.map((c) => c.name).toList(),
        'levelNotes': levelNotes.map((k, v) => MapEntry('$k', v)),
      };

  factory CharacterSheet.fromMap(Map<String, dynamic> map) {
    final rawAbilities = map['abilities'] as Map<String, dynamic>? ?? {};
    final parsedAbilities = <Ability, int>{};
    for (final ability in Ability.values) {
      parsedAbilities[ability] =
          (rawAbilities[ability.name] as num?)?.toInt() ?? 10;
    }

    final rawSaveProfs =
        map['savingThrowProficiencies'] as List<dynamic>? ?? const [];
    final parsedSaveProfs = rawSaveProfs
        .map(
          (e) => Ability.values.where((a) => a.name == e).firstOrNull,
        )
        .whereType<Ability>()
        .toSet();

    final rawSaveManual =
        map['savingThrowManualBonuses'] as Map<String, dynamic>? ?? {};
    final parsedSaveManual = <Ability, int>{};
    for (final entry in rawSaveManual.entries) {
      final ability =
          Ability.values.where((a) => a.name == entry.key).firstOrNull;
      if (ability != null) {
        parsedSaveManual[ability] = (entry.value as num?)?.toInt() ?? 0;
      }
    }

    final rawSkills = map['skills'] as Map<String, dynamic>? ?? {};
    final parsedSkills = <String, SkillEntry>{};
    for (final entry in rawSkills.entries) {
      parsedSkills[entry.key] =
          SkillEntry.fromMap(entry.value as Map<String, dynamic>?);
    }

    final rawLevelNotes = map['levelNotes'] as Map<String, dynamic>? ?? {};
    final parsedLevelNotes = <int, String>{};
    for (final entry in rawLevelNotes.entries) {
      final lvl = int.tryParse(entry.key);
      if (lvl != null && entry.value is String) {
        parsedLevelNotes[lvl] = entry.value as String;
      }
    }

    return CharacterSheet(
      survivorName: map['survivorName'] as String? ?? 'Sin nombre',
      origin: map['origin'] as String? ?? '',
      characterClass: map['characterClass'] as String? ?? '',
      sendero: map['sendero'] as String? ?? '',
      background: map['background'] as String? ?? '',
      level: (map['level'] as num?)?.toInt() ?? 1,
      xp: (map['xp'] as num?)?.toInt() ?? 0,
      portraitUrl: map['portraitUrl'] as String? ?? '',
      abilities: parsedAbilities,
      savingThrowProficiencies: parsedSaveProfs,
      savingThrowManualBonuses: parsedSaveManual,
      skills: parsedSkills,
      armorClass: (map['armorClass'] as num?)?.toInt() ?? 10,
      initiativeOverride: (map['initiativeOverride'] as num?)?.toInt(),
      speed: map['speed'] as String? ?? '9 m',
      inspiration: map['inspiration'] as bool? ?? false,
      maxHp: (map['maxHp'] as num?)?.toInt() ?? 10,
      currentHp: (map['currentHp'] as num?)?.toInt() ?? 10,
      tempHp: (map['tempHp'] as num?)?.toInt() ?? 0,
      hitDice: map['hitDice'] as String? ?? '1d8',
      hitDiceRemaining: (map['hitDiceRemaining'] as num?)?.toInt() ?? 1,
      deathSuccesses: (map['deathSuccesses'] as num?)?.toInt() ?? 0,
      deathFailures: (map['deathFailures'] as num?)?.toInt() ?? 0,
      classSaveDc: (map['classSaveDc'] as num?)?.toInt() ?? 10,
      classResourceName:
          map['classResourceName'] as String? ?? 'Recurso de clase',
      classResourceMax: (map['classResourceMax'] as num?)?.toInt() ?? 6,
      classResourceUsed: (map['classResourceUsed'] as num?)?.toInt() ?? 0,
      attacks: (map['attacks'] as List<dynamic>? ?? const [])
          .map((e) => WeaponAttack.fromMap(e as Map<String, dynamic>))
          .toList(),
      currency:
          CurrencyPurse.fromMap(map['currency'] as Map<String, dynamic>?),
      inventory: (map['inventory'] as List<dynamic>? ?? const [])
          .map((e) => InventoryItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      proficienciesAndLanguages:
          map['proficienciesAndLanguages'] as String? ?? '',
      age: map['age'] as String? ?? '',
      height: map['height'] as String? ?? '',
      weight: map['weight'] as String? ?? '',
      eyes: map['eyes'] as String? ?? '',
      skin: map['skin'] as String? ?? '',
      hair: map['hair'] as String? ?? '',
      personalityTraits: map['personalityTraits'] as String? ?? '',
      ideals: map['ideals'] as String? ?? '',
      bonds: map['bonds'] as String? ?? '',
      flaws: map['flaws'] as String? ?? '',
      featuresAndTraits: map['featuresAndTraits'] as String? ?? '',
      corruptionLevel: (map['corruptionLevel'] as num?)?.toInt() ?? 0,
      allies: map['allies'] as String? ?? '',
      debts: map['debts'] as String? ?? '',
      enemies: map['enemies'] as String? ?? '',
      backstory: map['backstory'] as String? ?? '',
      sessionNotes: (map['sessionNotes'] as List<dynamic>? ?? const [])
          .map((e) => SessionNote.fromMap(e as Map<String, dynamic>))
          .toList(),
      activeConditions: (map['activeConditions'] as List<dynamic>? ?? const [])
          .map(
            (e) => VolkrumCondition.values.where((c) => c.name == e).firstOrNull,
          )
          .whereType<VolkrumCondition>()
          .toSet(),
      levelNotes: parsedLevelNotes,
    );
  }
}

/// Personaje completo en Firestore: guarda la foto inmutable de Nivel 1 y la ficha viva.
@immutable
class VolkrumCharacter {
  const VolkrumCharacter({
    required this.id,
    required this.userId,
    required this.baseLvl1,
    required this.activeSheet,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final CharacterSheet baseLvl1;
  final CharacterSheet activeSheet;
  final DateTime createdAt;
  final DateTime updatedAt;

  VolkrumCharacter copyWith({
    CharacterSheet? baseLvl1,
    CharacterSheet? activeSheet,
    DateTime? updatedAt,
  }) {
    return VolkrumCharacter(
      id: id,
      userId: userId,
      baseLvl1: baseLvl1 ?? this.baseLvl1,
      activeSheet: activeSheet ?? this.activeSheet,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'baseLvl1': baseLvl1.toMap(),
        'activeSheet': activeSheet.toMap(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory VolkrumCharacter.fromMap(Map<String, dynamic> map) => VolkrumCharacter(
        id: map['id'] as String? ?? '',
        userId: map['userId'] as String? ?? '',
        baseLvl1: CharacterSheet.fromMap(
          map['baseLvl1'] as Map<String, dynamic>? ?? const {},
        ),
        activeSheet: CharacterSheet.fromMap(
          map['activeSheet'] as Map<String, dynamic>? ?? const {},
        ),
        createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
            DateTime.now(),
      );

  /// Personaje de ejemplo genérico inventado para probar la ficha (Volkrum).
  factory VolkrumCharacter.sampleExample({required String userId}) {
    final now = DateTime.now();
    const sheet = CharacterSheet(
      survivorName: 'Mira «Ceniza» Valen',
      origin: 'Hija de la Bruma',
      characterClass: 'Vigía',
      sendero: '',
      background: 'Guardiana de Faro',
      level: 1,
      xp: 0,
      abilities: {
        Ability.strength: 10,
        Ability.dexterity: 15,
        Ability.constitution: 14,
        Ability.intelligence: 12,
        Ability.wisdom: 16,
        Ability.charisma: 8,
      },
      savingThrowProficiencies: {Ability.dexterity, Ability.wisdom},
      skills: {
        'atletismo': SkillEntry(proficiency: SkillProficiency.proficient),
        'folclore': SkillEntry(proficiency: SkillProficiency.proficient),
        'naturaleza': SkillEntry(proficiency: SkillProficiency.proficient),
        'percepcion': SkillEntry(proficiency: SkillProficiency.proficient),
        'sigilo': SkillEntry(proficiency: SkillProficiency.proficient),
        'supervivencia': SkillEntry(proficiency: SkillProficiency.proficient),
      },
      armorClass: 14,
      speed: '30 pies',
      maxHp: 10,
      currentHp: 10,
      hitDice: '1d8',
      hitDiceRemaining: 1,
      classSaveDc: 13,
      classResourceName: 'Pulso de Vigía',
      classResourceMax: 2,
      classResourceUsed: 0,
      attacks: [
        WeaponAttack(
          name: 'Lanza de fresno',
          attackBonus: '+2',
          damage: '1d6 perf.',
          rangeAndReload: 'Cuerpo a cuerpo / 20/60',
        ),
        WeaponAttack(
          name: 'Ballesta de mano',
          attackBonus: '+4',
          damage: '1d6+2 perf.',
          rangeAndReload: '30/120 · Recarga 1',
        ),
      ],
      currency: CurrencyPurse(po: 1, dp: 15, pc: 8),
      inventory: [
        InventoryItem(
          name: 'Cota de cuero tachonado',
          quantity: 1,
          equipped: true,
        ),
        InventoryItem(
          name: 'Lanza de fresno',
          quantity: 1,
          equipped: true,
        ),
        InventoryItem(
          name: 'Ballesta de mano y 20 virotes',
          quantity: 1,
          equipped: true,
        ),
        InventoryItem(
          name: 'Farol sordo con aceite',
          quantity: 1,
          notes: 'Luz brillante 18 m (60 pies) en cono',
        ),
        InventoryItem(
          name: 'Catalejo de latón abollado',
          quantity: 1,
        ),
        InventoryItem(
          name: 'Mochila de explorador',
          quantity: 1,
          notes: 'Cuerda de cáñamo, pedernal, raciones (5 días) y odre',
        ),
      ],
      proficienciesAndLanguages:
          'Armadura: ligera\n'
          'Armas: sencillas, ballestas de mano, arcos cortos\n'
          'Herramientas: útiles de cartógrafo\n'
          'Idioma: español',
      age: '26 años',
      height: '1,71 m',
      weight: '64 kg',
      eyes: 'Grises',
      skin: 'Pálida por la niebla',
      hair: 'Castaño recogido',
      personalityTraits:
          'Habla poco y observa mucho; siempre comprueba las salidas de cualquier habitación antes de sentarse.',
      ideals:
          'Vigilancia: una sola luz encendida a tiempo evita cien naufragios.',
      bonds:
          'Busco al relevo que nunca llegó al faro de Cabo Gris la noche de la gran tormenta.',
      flaws:
          'Desconfío de quien promete soluciones fáciles y me cuesta pedir ayuda aunque esté agotada.',
      featuresAndTraits:
          '• Ojo de la Bruma (Hijo de la Bruma): ventaja en pruebas de Percepción basadas en la vista entre niebla o penumbra.\n'
          '• Pulso de Vigía: 2 usos por descanso corto o largo. Puedes gastar 1 para otorgar ventaja a la tirada de iniciativa de un aliado o detectar rastros recientes en 30 pies.\n'
          '• Guardiana de Faro: sabes orientarte por estrellas, mareas y señales costeras sin brújula.',
      corruptionLevel: 0,
      allies: 'Los pescadores del embarcadero sur de Cabo Gris.',
      debts: 'Debe un favor al viejo boticario que le curó la fiebre del pantano.',
      enemies: 'Los saqueadores de faros que operan en los escollos del norte.',
      backstory:
          'Durante seis años mantuvo encendida la lente de Cabo Gris frente a las galernas. Una noche de niebla cerrada, el barco de relevo no atracó y la señal de tierra firme dejó de responder. Mira bajó del torreón con su farol y su ballesta decidida a averiguar qué ocurrió en la costa.',
    );

    return VolkrumCharacter(
      id: 'sample-example-lvl1',
      userId: userId,
      baseLvl1: sheet,
      activeSheet: sheet,
      createdAt: now,
      updatedAt: now,
    );
  }
}
