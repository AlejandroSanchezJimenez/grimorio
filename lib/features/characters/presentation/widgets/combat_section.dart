import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/parchment_widgets.dart';
import '../../domain/dice_roller.dart';
import '../../domain/volkrum_character.dart';

class CombatSection extends ConsumerWidget {
  const CombatSection({
    super.key,
    required this.sheet,
    required this.canEditStructure,
    required this.canEditPlay,
    required this.onChanged,
  });

  final CharacterSheet sheet;
  final bool canEditStructure;
  final bool canEditPlay;
  final ValueChanged<CharacterSheet> onChanged;

  String _fmtMod(int value) => value >= 0 ? '+$value' : '$value';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDowned = sheet.currentHp == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Condiciones activas (solo si hay activas o se puede editar en partida)
        if (sheet.activeConditions.isNotEmpty || canEditPlay) ...[
          ParchmentCard(
            title: 'Condiciones Activas',
            trailing: canEditPlay
                ? TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.goldLight,
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => _editConditionsDialog(context),
                    icon: const Icon(Icons.add_circle_outline, size: 16),
                    label: const Text(
                      'Gestionar',
                      style: TextStyle(fontSize: 12),
                    ),
                  )
                : null,
            child: sheet.activeConditions.isEmpty
                ? Text(
                    'Sin condiciones activas.',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                : Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: sheet.activeConditions.map((cond) {
                      return InputChip(
                        backgroundColor:
                            AppColors.crimsonWax.withValues(alpha: 0.14),
                        side: const BorderSide(color: AppColors.crimsonWax),
                        label: Text(
                          cond.label,
                          style: const TextStyle(
                            color: AppColors.crimsonWax,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${cond.label}: ${cond.summary}'),
                            ),
                          );
                        },
                        onDeleted: canEditPlay
                            ? () {
                                final next = Set<VolkrumCondition>.from(
                                  sheet.activeConditions,
                                )..remove(cond);
                                onChanged(
                                  sheet.copyWith(activeConditions: next),
                                );
                              }
                            : null,
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 14),
        ],

        // Atributos principales
        ParchmentCard(
          title: 'Atributos',
          trailing: Text(
            'Comp. ${_fmtMod(sheet.proficiencyBonus)}',
            style: const TextStyle(
              color: AppColors.goldLight,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceEvenly,
            children: Ability.values.map((ability) {
              final score = sheet.abilityScore(ability);
              final mod = sheet.abilityModifier(ability);
              return SizedBox(
                width: 92,
                child: StatBox(
                  label: ability.shortLabel,
                  score: score,
                  modifier: mod,
                  editable: canEditStructure,
                  onChanged: (newScore) {
                    final next = Map<Ability, int>.from(sheet.abilities);
                    next[ability] = newScore;
                    onChanged(sheet.copyWith(abilities: next));
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),

        // Vitalidad y Combate
        ParchmentCard(
          title: 'Combate y Vitalidad',
          trailing: InkWell(
            onTap: canEditPlay
                ? () => onChanged(
                      sheet.copyWith(inspiration: !sheet.inspiration),
                    )
                : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  sheet.inspiration ? Icons.star : Icons.star_border,
                  color: AppColors.goldLight,
                  size: 18,
                ),
                const SizedBox(width: 4),
                const Text(
                  'Inspiración',
                  style: TextStyle(
                    color: AppColors.parchmentLight,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ShieldBadge(
                      label: 'CA',
                      value: '${sheet.armorClass}',
                      icon: Icons.shield_outlined,
                      onTap: canEditStructure
                          ? () => _editIntDialog(
                                context,
                                title: 'Clase de Armadura (CA)',
                                initial: sheet.armorClass,
                                onSave: (v) =>
                                    onChanged(sheet.copyWith(armorClass: v)),
                              )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ShieldBadge(
                      label: 'Iniciativa',
                      value: _fmtMod(sheet.initiative),
                      icon: Icons.flash_on_outlined,
                      onTap: () => _rollD20(
                        ref,
                        label: 'Iniciativa',
                        modifier: sheet.initiative,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ShieldBadge(
                      label: 'Velocidad',
                      value: sheet.speed,
                      icon: Icons.directions_run,
                      onTap: canEditStructure
                          ? () => _editTextDialog(
                                context,
                                title: 'Velocidad',
                                initial: sheet.speed,
                                onSave: (v) =>
                                    onChanged(sheet.copyWith(speed: v)),
                              )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ShieldBadge(
                      label: 'Perc. Pasiva',
                      value: '${sheet.passivePerception}',
                      icon: Icons.visibility_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Puntos de Golpe + Daño / Curación inteligente
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.parchmentBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDowned
                        ? AppColors.crimsonWax
                        : AppColors.parchmentBorder,
                    width: isDowned ? 1.8 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'PG: ${sheet.currentHp} / ${sheet.maxHp}'
                            '${sheet.tempHp > 0 ? ' (+${sheet.tempHp} temp.)' : ''}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isDowned
                                      ? AppColors.crimsonWax
                                      : AppColors.inkDark,
                                ),
                          ),
                        ),
                        if (canEditPlay)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: () => _damageOrHealDialog(context),
                            icon: const Icon(Icons.favorite_border, size: 15),
                            label: const Text('Daño / Curar'),
                          ),
                        if (canEditStructure)
                          IconButton(
                            tooltip: 'Editar PG Máximos',
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            onPressed: () => _editIntDialog(
                              context,
                              title: 'PG Máximos',
                              initial: sheet.maxHp,
                              onSave: (v) => onChanged(
                                sheet.copyWith(
                                  maxHp: v,
                                  currentHp: sheet.currentHp > v
                                      ? v
                                      : sheet.currentHp,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: LinearProgressIndicator(
                        value: sheet.maxHp > 0
                            ? (sheet.currentHp / sheet.maxHp).clamp(0.0, 1.0)
                            : 0.0,
                        minHeight: 10,
                        backgroundColor: AppColors.parchmentDark,
                        color: sheet.currentHp <= (sheet.maxHp * 0.25)
                            ? AppColors.crimsonWax
                            : AppColors.hpGreen,
                      ),
                    ),
                    if (canEditPlay) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: [
                          _HpDeltaButton(
                            label: '-5',
                            onTap: () => onChanged(sheet.applyDamage(5)),
                            negative: true,
                          ),
                          _HpDeltaButton(
                            label: '-1',
                            onTap: () => onChanged(sheet.applyDamage(1)),
                            negative: true,
                          ),
                          _HpDeltaButton(
                            label: '+1',
                            onTap: () => onChanged(sheet.applyHealing(1)),
                          ),
                          _HpDeltaButton(
                            label: '+5',
                            onTap: () => onChanged(sheet.applyHealing(5)),
                          ),
                          OutlinedButton(
                            onPressed: () => _editIntDialog(
                              context,
                              title: 'PG Temporales',
                              initial: sheet.tempHp,
                              onSave: (v) =>
                                  onChanged(sheet.copyWith(tempHp: v)),
                            ),
                            child: Text('Temp: ${sheet.tempHp}'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Dados de golpe y Salvaciones de muerte
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.parchmentBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.parchmentBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dados de Golpe (${sheet.hitDice})',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                '${sheet.hitDiceRemaining} / ${sheet.level}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const Spacer(),
                              if (canEditPlay) ...[
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  iconSize: 20,
                                  onPressed: sheet.hitDiceRemaining > 0
                                      ? () => onChanged(
                                            sheet.copyWith(
                                              hitDiceRemaining:
                                                  sheet.hitDiceRemaining - 1,
                                            ),
                                          )
                                      : null,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  iconSize: 20,
                                  onPressed: sheet.hitDiceRemaining < sheet.level
                                      ? () => onChanged(
                                            sheet.copyWith(
                                              hitDiceRemaining:
                                                  sheet.hitDiceRemaining + 1,
                                            ),
                                          )
                                      : null,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDowned
                            ? AppColors.crimsonWax.withValues(alpha: 0.08)
                            : AppColors.parchmentBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDowned
                              ? AppColors.crimsonWax
                              : AppColors.parchmentBorder,
                          width: isDowned ? 1.6 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Salvaciones de Muerte',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          _DeathSaveRow(
                            label: 'Éxitos',
                            count: sheet.deathSuccesses,
                            color: AppColors.hpGreen,
                            editable: canEditPlay,
                            onTap: (v) =>
                                onChanged(sheet.copyWith(deathSuccesses: v)),
                          ),
                          const SizedBox(height: 4),
                          _DeathSaveRow(
                            label: 'Fallos',
                            count: sheet.deathFailures,
                            color: AppColors.crimsonWax,
                            editable: canEditPlay,
                            onTap: (v) =>
                                onChanged(sheet.copyWith(deathFailures: v)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (canEditPlay) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _shortRestDialog(context, ref),
                        icon: const Icon(Icons.local_cafe_outlined, size: 17),
                        label: const Text('Descanso Corto'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _longRestDialog(context),
                        icon: const Icon(Icons.nights_stay_outlined, size: 17),
                        label: const Text('Descanso Largo'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 18 Habilidades (prominentes y filtrables)
        _SkillsCard(
          sheet: sheet,
          canEditStructure: canEditStructure,
          onChanged: onChanged,
          onRoll: (skillName, bonus) =>
              _rollD20(ref, label: skillName, modifier: bonus),
          onRollMode: (skillName, bonus) => _rollWithModeMenu(
            context,
            ref,
            label: skillName,
            modifier: bonus,
          ),
        ),
        const SizedBox(height: 14),

        // Recurso de clase flexible
        ParchmentCard(
          title: 'Recurso de Clase · ${sheet.classResourceName}',
          trailing: Text(
            'CD ${sheet.classSaveDc}',
            style: const TextStyle(
              color: AppColors.goldLight,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(sheet.classResourceMax, (i) {
                        final used = i < sheet.classResourceUsed;
                        return InkWell(
                          onTap: canEditPlay
                              ? () {
                                  final nextUsed = used ? i : i + 1;
                                  onChanged(
                                    sheet.copyWith(
                                      classResourceUsed: nextUsed,
                                    ),
                                  );
                                }
                              : null,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: used
                                  ? AppColors.crimsonWax
                                  : AppColors.parchmentBg,
                              border: Border.all(
                                color: AppColors.terracottaDark,
                                width: 1.5,
                              ),
                            ),
                            child: used
                                ? const Icon(
                                    Icons.close,
                                    size: 16,
                                    color: AppColors.parchmentLight,
                                  )
                                : null,
                          ),
                        );
                      }),
                    ),
                  ),
                  if (canEditStructure)
                    IconButton(
                      tooltip: 'Configurar recurso de clase',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _editClassResourceDialog(context),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Disponibles: ${sheet.classResourceMax - sheet.classResourceUsed} de ${sheet.classResourceMax}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Ataques y armas (con Tap-to-Roll)
        ParchmentCard(
          title: 'Ataques y Armas (toca para tirar)',
          trailing: canEditStructure
              ? IconButton(
                  icon: const Icon(
                    Icons.add,
                    color: AppColors.parchmentLight,
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _addAttackDialog(context),
                )
              : null,
          child: sheet.attacks.isEmpty
              ? const Text('Sin armas registradas.')
              : Column(
                  children: List.generate(sheet.attacks.length, (index) {
                    final atk = sheet.attacks[index];
                    final bonus = DiceRoller.parseSignedInt(atk.attackBonus);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: AppColors.parchmentBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.parchmentBorder),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => _rollD20(
                          ref,
                          label: atk.name,
                          modifier: bonus,
                          damageExpression: atk.damage,
                        ),
                        onLongPress: () => _rollWithModeMenu(
                          context,
                          ref,
                          label: atk.name,
                          modifier: bonus,
                          damageExpression: atk.damage,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      atk.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${atk.attackBonus}  ·  ${atk.damage}  ·  ${atk.rangeAndReload}',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                    if (atk.notes.isNotEmpty)
                                      Text(
                                        atk.notes,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontStyle: FontStyle.italic,
                                            ),
                                      ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Tirar daño (${atk.damage})',
                                icon: const Icon(
                                  Icons.casino_outlined,
                                  size: 19,
                                  color: AppColors.terracotta,
                                ),
                                onPressed: () {
                                  ref
                                      .read(rollHistoryProvider.notifier)
                                      .rollExpression(
                                        label: 'Daño · ${atk.name}',
                                        expression: atk.damage,
                                      );
                                },
                              ),
                              if (canEditStructure)
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: AppColors.crimsonWax,
                                  ),
                                  onPressed: () {
                                    final next =
                                        List<WeaponAttack>.from(sheet.attacks)
                                          ..removeAt(index);
                                    onChanged(sheet.copyWith(attacks: next));
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
        ),
        const SizedBox(height: 14),

        // Tiradas de Salvación
        ParchmentCard(
          title: canEditStructure
              ? 'Tiradas de Salvación (toca para competencia)'
              : 'Tiradas de Salvación (toca para tirar)',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: Ability.values.map((ability) {
              final prof = sheet.savingThrowProficiencies.contains(ability);
              final bonus = sheet.savingThrowBonus(ability);
              return GestureDetector(
                onLongPress: !canEditStructure
                    ? () => _rollWithModeMenu(
                          context,
                          ref,
                          label: 'Salvación ${ability.shortLabel}',
                          modifier: bonus,
                        )
                    : null,
                child: FilterChip(
                  selected: prof,
                  label: Text('${ability.shortLabel} ${_fmtMod(bonus)}'),
                  onSelected: canEditStructure
                      ? (selected) {
                          final next = Set<Ability>.from(
                            sheet.savingThrowProficiencies,
                          );
                          if (selected) {
                            next.add(ability);
                          } else {
                            next.remove(ability);
                          }
                          onChanged(
                            sheet.copyWith(savingThrowProficiencies: next),
                          );
                        }
                      : (_) => _rollD20(
                            ref,
                            label: 'Salvación ${ability.shortLabel}',
                            modifier: bonus,
                          ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  void _rollD20(
    WidgetRef ref, {
    required String label,
    required int modifier,
    RollMode mode = RollMode.normal,
    String? damageExpression,
  }) {
    ref.read(rollHistoryProvider.notifier).rollD20(
          label: label,
          modifier: modifier,
          mode: mode,
          damageExpression: damageExpression,
        );
  }

  Future<void> _rollWithModeMenu(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required int modifier,
    String? damageExpression,
  }) async {
    final chosen = await showModalBottomSheet<RollMode>(
      context: context,
      backgroundColor: AppColors.parchmentLight,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Modificador: ${_fmtMod(modifier)}'),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.trending_up, color: AppColors.hpGreen),
              title: const Text('Tirar con Ventaja (2d20, el mayor)'),
              onTap: () => Navigator.pop(ctx, RollMode.advantage),
            ),
            ListTile(
              leading: const Icon(Icons.casino_outlined),
              title: const Text('Tirada Normal (1d20)'),
              onTap: () => Navigator.pop(ctx, RollMode.normal),
            ),
            ListTile(
              leading: const Icon(
                Icons.trending_down,
                color: AppColors.crimsonWax,
              ),
              title: const Text('Tirar con Desventaja (2d20, el menor)'),
              onTap: () => Navigator.pop(ctx, RollMode.disadvantage),
            ),
          ],
        ),
      ),
    );
    if (chosen != null) {
      _rollD20(
        ref,
        label: label,
        modifier: modifier,
        mode: chosen,
        damageExpression: damageExpression,
      );
    }
  }

  Future<void> _damageOrHealDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: const Text('Daño o Curación'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Cantidad de PG',
                hintText: 'Ej. 12',
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              children: [5, 10, 15, 20].map((val) {
                return ActionChip(
                  label: Text('$val'),
                  onPressed: () => ctrl.text = '$val',
                );
              }).toList(),
            ),
            if (sheet.tempHp > 0) ...[
              const SizedBox(height: 8),
              Text(
                'El daño descontará primero tus ${sheet.tempHp} PG temporales.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.hpGreen,
              side: const BorderSide(color: AppColors.hpGreen),
            ),
            onPressed: () => Navigator.pop(ctx, 'heal'),
            child: const Text('Curar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.crimsonWax,
            ),
            onPressed: () => Navigator.pop(ctx, 'damage'),
            child: const Text('Aplicar Daño'),
          ),
        ],
      ),
    );

    final amount = int.tryParse(ctrl.text.trim()) ?? 0;
    if (amount <= 0 || action == null) return;

    if (action == 'damage') {
      onChanged(sheet.applyDamage(amount));
    } else if (action == 'heal') {
      onChanged(sheet.applyHealing(amount));
    }
  }

  Future<void> _shortRestDialog(BuildContext context, WidgetRef ref) async {
    int diceToSpend = 0;
    final conMod = sheet.abilityModifier(Ability.constitution);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: AppColors.parchmentLight,
          title: const Text('Descanso Corto (1 h)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Restaura ${sheet.classResourceName} (${sheet.classResourceMax}/${sheet.classResourceMax}).',
              ),
              const SizedBox(height: 12),
              Text(
                'Dados de Golpe disponibles: ${sheet.hitDiceRemaining} (${sheet.hitDice}, CON ${_fmtMod(conMod)})',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Gastar Dados:'),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: diceToSpend > 0
                        ? () => setLocal(() => diceToSpend--)
                        : null,
                  ),
                  Text(
                    '$diceToSpend',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: diceToSpend < sheet.hitDiceRemaining
                        ? () => setLocal(() => diceToSpend++)
                        : null,
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Descansar'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;

    int totalHealing = 0;
    if (diceToSpend > 0) {
      final dieSides =
          int.tryParse(sheet.hitDice.split('d').lastOrNull ?? '8') ?? 8;
      final res = ref.read(rollHistoryProvider.notifier).rollExpression(
            label: 'Descanso Corto ($diceToSpend Dados)',
            expression: '${diceToSpend}d$dieSides${_fmtMod(conMod * diceToSpend)}',
          );
      totalHealing = res.total < 1 ? 1 : res.total;
    }
    onChanged(
      sheet.shortRest(hitDiceSpent: diceToSpend, rolledHealing: totalHealing),
    );
  }

  Future<void> _longRestDialog(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: const Text('Descanso Largo (8 h)'),
        content: Text(
          'Recuperarás todos los PG (${sheet.maxHp}), la mitad de tus Dados de Golpe, limpiarás salvaciones de muerte y recargarás ${sheet.classResourceName}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Descanso Largo'),
          ),
        ],
      ),
    );
    if (ok == true) {
      onChanged(sheet.longRest());
    }
  }

  Future<void> _editConditionsDialog(BuildContext context) async {
    final selected = Set<VolkrumCondition>.from(sheet.activeConditions);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: AppColors.parchmentLight,
          title: const Text('Condiciones Activas'),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: VolkrumCondition.values.map((cond) {
                  final active = selected.contains(cond);
                  return CheckboxListTile(
                    dense: true,
                    value: active,
                    activeColor: AppColors.crimsonWax,
                    title: Text(
                      cond.label,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(cond.summary),
                    onChanged: (v) {
                      setLocal(() {
                        if (v == true) {
                          selected.add(cond);
                        } else {
                          selected.remove(cond);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Aplicar'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      onChanged(sheet.copyWith(activeConditions: selected));
    }
  }

  Future<void> _editIntDialog(
    BuildContext context, {
    required String title,
    required int initial,
    required ValueChanged<int> onSave,
  }) async {
    final ctrl = TextEditingController(text: '$initial');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: Text(title),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final parsed = int.tryParse(ctrl.text.trim());
      if (parsed != null) onSave(parsed);
    }
  }

  Future<void> _editTextDialog(
    BuildContext context, {
    required String title,
    required String initial,
    required ValueChanged<String> onSave,
  }) async {
    final ctrl = TextEditingController(text: initial);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: Text(title),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (ok == true) onSave(ctrl.text.trim());
  }

  Future<void> _editClassResourceDialog(BuildContext context) async {
    final nameCtrl = TextEditingController(text: sheet.classResourceName);
    final maxCtrl = TextEditingController(text: '${sheet.classResourceMax}');
    final dcCtrl = TextEditingController(text: '${sheet.classSaveDc}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: const Text('Recurso de Clase'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nombre del recurso'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: maxCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Puntos máximos'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: dcCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'CD de clase'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final maxPts = (int.tryParse(maxCtrl.text.trim()) ?? 6).clamp(1, 20);
      final dc = int.tryParse(dcCtrl.text.trim()) ?? sheet.classSaveDc;
      onChanged(
        sheet.copyWith(
          classResourceName: nameCtrl.text.trim().isEmpty
              ? 'Recurso de clase'
              : nameCtrl.text.trim(),
          classResourceMax: maxPts,
          classResourceUsed: sheet.classResourceUsed.clamp(0, maxPts),
          classSaveDc: dc,
        ),
      );
    }
  }

  Future<void> _addAttackDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final bonusCtrl = TextEditingController(text: '+3');
    final dmgCtrl = TextEditingController(text: '1d8');
    final rangeCtrl = TextEditingController(text: '15/45 · Recarga 2');
    final notesCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: const Text('Añadir Ataque / Arma'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bonusCtrl,
                decoration: const InputDecoration(labelText: 'Bono ataque'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: dmgCtrl,
                decoration: const InputDecoration(labelText: 'Daño'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: rangeCtrl,
                decoration:
                    const InputDecoration(labelText: 'Alcance / Recarga'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(labelText: 'Notas'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Añadir'),
          ),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      final next = List<WeaponAttack>.from(sheet.attacks)
        ..add(
          WeaponAttack(
            name: nameCtrl.text.trim(),
            attackBonus: bonusCtrl.text.trim(),
            damage: dmgCtrl.text.trim(),
            rangeAndReload: rangeCtrl.text.trim(),
            notes: notesCtrl.text.trim(),
          ),
        );
      onChanged(sheet.copyWith(attacks: next));
    }
  }
}

class _SkillsCard extends StatefulWidget {
  const _SkillsCard({
    required this.sheet,
    required this.canEditStructure,
    required this.onChanged,
    required this.onRoll,
    required this.onRollMode,
  });

  final CharacterSheet sheet;
  final bool canEditStructure;
  final ValueChanged<CharacterSheet> onChanged;
  final void Function(String skillName, int bonus) onRoll;
  final void Function(String skillName, int bonus) onRollMode;

  @override
  State<_SkillsCard> createState() => _SkillsCardState();
}

class _SkillsCardState extends State<_SkillsCard> {
  bool _onlyProficient = false;

  String _fmtMod(int value) => value >= 0 ? '+$value' : '$value';

  @override
  Widget build(BuildContext context) {
    final sheet = widget.sheet;
    final filtered = _onlyProficient
        ? volkrumSkills.where((s) {
            final prof = sheet.skills[s.id]?.proficiency ?? SkillProficiency.none;
            return prof != SkillProficiency.none;
          }).toList()
        : volkrumSkills;

    return ParchmentCard(
      title: widget.canEditStructure
          ? 'Habilidades (toca para competencia)'
          : 'Habilidades (toca para tirar)',
      icon: Icons.auto_awesome_outlined,
      trailing: InkWell(
        onTap: () => setState(() => _onlyProficient = !_onlyProficient),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: _onlyProficient
                ? AppColors.goldLight
                : AppColors.inkDark.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _onlyProficient ? 'Competentes' : 'Todas (18)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: _onlyProficient
                  ? AppColors.inkDark
                  : AppColors.parchmentLight,
            ),
          ),
        ),
      ),
      child: filtered.isEmpty
          ? const Text('Sin habilidades competentes marcadas.')
          : Column(
              children: filtered.map((skill) {
                final entry = sheet.skills[skill.id] ?? const SkillEntry();
                final bonus = sheet.skillBonus(skill.id);
                return InkWell(
                  onTap: widget.canEditStructure
                      ? () {
                          final nextProf = SkillProficiency.values[
                              (entry.proficiency.index + 1) %
                                  SkillProficiency.values.length];
                          final nextSkills =
                              Map<String, SkillEntry>.from(sheet.skills);
                          nextSkills[skill.id] = entry.copyWith(
                            proficiency: nextProf,
                          );
                          widget.onChanged(sheet.copyWith(skills: nextSkills));
                        }
                      : () => widget.onRoll(skill.name, bonus),
                  onLongPress: !widget.canEditStructure
                      ? () => widget.onRollMode(skill.name, bonus)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Icon(
                          entry.proficiency == SkillProficiency.expertise
                              ? Icons.stars
                              : (entry.proficiency ==
                                      SkillProficiency.proficient
                                  ? Icons.circle
                                  : Icons.circle_outlined),
                          size: 16,
                          color: entry.proficiency == SkillProficiency.none
                              ? AppColors.inkFaint
                              : AppColors.terracotta,
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 34,
                          child: Text(
                            _fmtMod(bonus),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        Expanded(child: Text(skill.name)),
                        Text(
                          skill.ability.shortLabel,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
    );
  }
}

class _HpDeltaButton extends StatelessWidget {
  const _HpDeltaButton({
    required this.label,
    required this.onTap,
    this.negative = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool negative;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: negative
              ? AppColors.crimsonWax.withValues(alpha: 0.14)
              : AppColors.hpGreen.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: negative ? AppColors.crimsonWax : AppColors.hpGreen,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: negative ? AppColors.crimsonWax : AppColors.hpGreen,
          ),
        ),
      ),
    );
  }
}

class _DeathSaveRow extends StatelessWidget {
  const _DeathSaveRow({
    required this.label,
    required this.count,
    required this.color,
    required this.editable,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color color;
  final bool editable;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 48,
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
        ...List.generate(3, (i) {
          final filled = i < count;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              onTap: editable ? () => onTap(filled ? i : i + 1) : null,
              child: Icon(
                filled ? Icons.circle : Icons.circle_outlined,
                size: 16,
                color: color,
              ),
            ),
          );
        }),
      ],
    );
  }
}
