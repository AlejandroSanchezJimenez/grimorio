import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/parchment_widgets.dart';
import '../../domain/volkrum_character.dart';

class LevelProgressionSection extends StatefulWidget {
  const LevelProgressionSection({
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

  @override
  State<LevelProgressionSection> createState() =>
      _LevelProgressionSectionState();
}

class _LevelProgressionSectionState extends State<LevelProgressionSection> {
  bool _showAllLevels = false;

  @override
  Widget build(BuildContext context) {
    final sheet = widget.sheet;
    final visibleMilestones = _showAllLevels
        ? volkrumLevelMilestones
        : volkrumLevelMilestones.where((m) {
            return (m.level - sheet.level).abs() <= 2 ||
                m.level == 3 ||
                m.level == 4 ||
                m.level == 5;
          }).toList();

    return ParchmentCard(
      title: 'Progresión por Nivel (1–20)',
      icon: Icons.auto_graph_outlined,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.canEditPlay && sheet.level < 20)
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.goldLight,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () => _showLevelUpWizard(context),
              icon: const Icon(Icons.upgrade, size: 16),
              label: Text(
                'Subir a ${sheet.level + 1}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Nivel actual: ${sheet.level} · Comp. +${sheet.proficiencyBonus}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.terracottaDark,
                    ),
              ),
              TextButton(
                onPressed: () =>
                    setState(() => _showAllLevels = !_showAllLevels),
                child: Text(
                  _showAllLevels ? 'Ver cercanos' : 'Ver todos (20)',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...visibleMilestones.map((m) {
            final isCurrent = m.level == sheet.level;
            final isUnlocked = m.level <= sheet.level;
            final customNote = sheet.levelNotes[m.level] ?? '';

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isCurrent
                    ? AppColors.goldLight.withValues(alpha: 0.25)
                    : (isUnlocked
                        ? AppColors.parchmentBg
                        : AppColors.parchmentDark.withValues(alpha: 0.45)),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isCurrent
                      ? AppColors.terracotta
                      : AppColors.parchmentBorder,
                  width: isCurrent ? 1.5 : 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isUnlocked
                          ? AppColors.terracottaDark
                          : AppColors.parchmentDark,
                    ),
                    child: Text(
                      '${m.level}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isUnlocked
                            ? AppColors.parchmentLight
                            : AppColors.inkMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${m.title} (+${m.proficiencyBonus})',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: isUnlocked
                                      ? AppColors.inkDark
                                      : AppColors.inkMuted,
                                ),
                              ),
                            ),
                            if (widget.canEditPlay)
                              InkWell(
                                onTap: () =>
                                    _editLevelNote(context, m.level, customNote),
                                child: const Icon(
                                  Icons.edit_note,
                                  size: 18,
                                  color: AppColors.terracotta,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          m.summary,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (customNote.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Tu elección: $customNote',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.terracottaDark,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _editLevelNote(
    BuildContext context,
    int level,
    String current,
  ) async {
    final ctrl = TextEditingController(text: current);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: Text('Notas del Nivel $level'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Ej. Sendero elegido, dote, +2 DES, conjuros...',
          ),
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
      final next = Map<int, String>.from(widget.sheet.levelNotes);
      if (ctrl.text.trim().isEmpty) {
        next.remove(level);
      } else {
        next[level] = ctrl.text.trim();
      }
      widget.onChanged(widget.sheet.copyWith(levelNotes: next));
    }
  }

  Future<void> _showLevelUpWizard(BuildContext context) async {
    final sheet = widget.sheet;
    final nextLevel = sheet.level + 1;
    final conMod = sheet.abilityModifier(Ability.constitution);
    final dieSides =
        int.tryParse(sheet.hitDice.split('d').lastOrNull ?? '8') ?? 8;
    final averageHp = (dieSides ~/ 2) + 1 + conMod;

    final hpCtrl = TextEditingController(text: '${averageHp < 1 ? 1 : averageHp}');
    final noteCtrl = TextEditingController();
    final milestone = volkrumLevelMilestones.firstWhere(
      (m) => m.level == nextLevel,
      orElse: () => LevelMilestone(
        level: nextLevel,
        title: 'Nivel $nextLevel',
        summary: '',
      ),
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: Text('Subir a Nivel $nextLevel'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.goldLight.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.goldBronze),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      milestone.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      milestone.summary,
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: hpCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText:
                      'PG ganados (1d$dieSides + CON ${conMod >= 0 ? '+$conMod' : conMod})',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: '¿Qué has elegido en este nivel? (opcional)',
                  hintText: 'Ej. Sendero del Albur, +2 DES...',
                ),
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
            child: Text('Confirmar Nivel $nextLevel'),
          ),
        ],
      ),
    );

    if (ok == true) {
      final gain = int.tryParse(hpCtrl.text.trim()) ?? averageHp;
      widget.onChanged(
        sheet.levelUp(hpGain: gain, note: noteCtrl.text),
      );
    }
  }
}
