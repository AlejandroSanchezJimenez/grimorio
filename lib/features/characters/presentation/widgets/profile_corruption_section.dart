import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/parchment_widgets.dart';
import '../../domain/volkrum_character.dart';

class ProfileCorruptionSection extends StatelessWidget {
  const ProfileCorruptionSection({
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
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Cabecera y Nivel
        ParchmentCard(
          title: 'Identidad del Superviviente',
          trailing: canEditStructure
              ? IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.parchmentLight,
                    size: 18,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _editIdentityDialog(context),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoRow('Nombre', sheet.survivorName),
              _InfoRow('Origen', sheet.origin),
              _InfoRow('Clase', sheet.characterClass),
              _InfoRow('Sendero', sheet.sendero),
              _InfoRow('Trasfondo', sheet.background),
              _InfoRow('Nivel / XP', 'Nivel ${sheet.level} · ${sheet.xp} XP'),
              const Divider(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  if (sheet.age.isNotEmpty) Text('Edad: ${sheet.age}'),
                  if (sheet.height.isNotEmpty) Text('Altura: ${sheet.height}'),
                  if (sheet.weight.isNotEmpty) Text('Peso: ${sheet.weight}'),
                  if (sheet.eyes.isNotEmpty) Text('Ojos: ${sheet.eyes}'),
                  if (sheet.skin.isNotEmpty) Text('Piel: ${sheet.skin}'),
                  if (sheet.hair.isNotEmpty) Text('Pelo: ${sheet.hair}'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Mecánica de Corrupción (6 hitos de Volkrum)
        ParchmentCard(
          title: 'Medidor de Corrupción',
          accentColor: AppColors.corruptionPurple,
          trailing: Text(
            '${sheet.corruptionLevel} / 6',
            style: const TextStyle(
              color: AppColors.goldLight,
              fontWeight: FontWeight.bold,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(corruptionStages.length, (i) {
              final stageNum = i + 1;
              final active = stageNum <= sheet.corruptionLevel;
              return InkWell(
                onTap: canEditPlay
                    ? () {
                        final nextLevel = active ? i : stageNum;
                        onChanged(sheet.copyWith(corruptionLevel: nextLevel));
                      }
                    : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Icon(
                        active
                            ? Icons.warning_amber_rounded
                            : Icons.radio_button_unchecked,
                        size: 18,
                        color: active
                            ? AppColors.corruptionPurple
                            : AppColors.inkFaint,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '$stageNum. ${corruptionStages[i]}',
                          style: TextStyle(
                            fontWeight:
                                active ? FontWeight.bold : FontWeight.normal,
                            color: active
                                ? AppColors.corruptionPurple
                                : AppColors.inkDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 14),

        // Rasgos y Trasfondo
        ParchmentCard(
          title: 'Rasgos de Clase, Origen y Trasfondo',
          trailing: canEditStructure
              ? IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.parchmentLight,
                    size: 18,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _editLongTextDialog(
                    context,
                    title: 'Rasgos y Capacidades',
                    initial: sheet.featuresAndTraits,
                    onSave: (v) =>
                        onChanged(sheet.copyWith(featuresAndTraits: v)),
                  ),
                )
              : null,
          child: Text(
            sheet.featuresAndTraits.isEmpty
                ? 'Sin rasgos anotados.'
                : sheet.featuresAndTraits,
          ),
        ),
        const SizedBox(height: 14),

        // Aliados, Deudas y Enemigos
        ParchmentCard(
          title: 'Aliados, Deudas y Enemigos',
          trailing: canEditPlay
              ? IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.parchmentLight,
                    size: 18,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _editRelationsDialog(context),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _RelationBlock(
                label: 'Deudas',
                text: sheet.debts,
                highlight: true,
              ),
              const SizedBox(height: 8),
              _RelationBlock(label: 'Aliados', text: sheet.allies),
              const SizedBox(height: 8),
              _RelationBlock(label: 'Enemigos', text: sheet.enemies),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Personalidad e Historia
        ParchmentCard(
          title: 'Personalidad e Historia',
          trailing: canEditStructure
              ? IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.parchmentLight,
                    size: 18,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _editLongTextDialog(
                    context,
                    title: 'Historia del Superviviente',
                    initial: sheet.backstory,
                    onSave: (v) => onChanged(sheet.copyWith(backstory: v)),
                  ),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (sheet.personalityTraits.isNotEmpty)
                _InfoRow('Personalidad', sheet.personalityTraits),
              if (sheet.ideals.isNotEmpty) _InfoRow('Ideales', sheet.ideals),
              if (sheet.bonds.isNotEmpty) _InfoRow('Vínculos', sheet.bonds),
              if (sheet.flaws.isNotEmpty) _InfoRow('Defectos', sheet.flaws),
              if (sheet.backstory.isNotEmpty) ...[
                const Divider(height: 14),
                Text(sheet.backstory),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Diario de Campaña
        ParchmentCard(
          title: 'Notas y Diario de Campaña',
          trailing: canEditPlay
              ? IconButton(
                  icon: const Icon(
                    Icons.add,
                    color: AppColors.parchmentLight,
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _addNoteDialog(context),
                )
              : null,
          child: sheet.sessionNotes.isEmpty
              ? const Text('Sin notas de sesión todavía.')
              : Column(
                  children: List.generate(sheet.sessionNotes.length, (i) {
                    final note = sheet.sessionNotes[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.parchmentBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.parchmentBorder),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  note.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(note.content),
                              ],
                            ),
                          ),
                          if (canEditPlay)
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: AppColors.crimsonWax,
                              ),
                              onPressed: () {
                                final next = List<SessionNote>.from(
                                  sheet.sessionNotes,
                                )..removeAt(i);
                                onChanged(sheet.copyWith(sessionNotes: next));
                              },
                            ),
                        ],
                      ),
                    );
                  }),
                ),
        ),
      ],
    );
  }

  Future<void> _editIdentityDialog(BuildContext context) async {
    final nameCtrl = TextEditingController(text: sheet.survivorName);
    final originCtrl = TextEditingController(text: sheet.origin);
    final classCtrl = TextEditingController(text: sheet.characterClass);
    final senderoCtrl = TextEditingController(text: sheet.sendero);
    final bgCtrl = TextEditingController(text: sheet.background);
    final lvlCtrl = TextEditingController(text: '${sheet.level}');
    final xpCtrl = TextEditingController(text: '${sheet.xp}');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: const Text('Editar Identidad / Subir Nivel'),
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
                controller: originCtrl,
                decoration: const InputDecoration(labelText: 'Origen'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: classCtrl,
                decoration: const InputDecoration(labelText: 'Clase'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: senderoCtrl,
                decoration: const InputDecoration(labelText: 'Sendero'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bgCtrl,
                decoration: const InputDecoration(labelText: 'Trasfondo'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: lvlCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Nivel'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: xpCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'XP'),
                    ),
                  ),
                ],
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
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      onChanged(
        sheet.copyWith(
          survivorName: nameCtrl.text.trim(),
          origin: originCtrl.text.trim(),
          characterClass: classCtrl.text.trim(),
          sendero: senderoCtrl.text.trim(),
          background: bgCtrl.text.trim(),
          level: (int.tryParse(lvlCtrl.text.trim()) ?? sheet.level)
              .clamp(1, 20),
          xp: int.tryParse(xpCtrl.text.trim()) ?? sheet.xp,
        ),
      );
    }
  }

  Future<void> _editRelationsDialog(BuildContext context) async {
    final debtsCtrl = TextEditingController(text: sheet.debts);
    final alliesCtrl = TextEditingController(text: sheet.allies);
    final enemiesCtrl = TextEditingController(text: sheet.enemies);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: const Text('Aliados, Deudas y Enemigos'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: debtsCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Deudas'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: alliesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Aliados'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: enemiesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Enemigos'),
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
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      onChanged(
        sheet.copyWith(
          debts: debtsCtrl.text.trim(),
          allies: alliesCtrl.text.trim(),
          enemies: enemiesCtrl.text.trim(),
        ),
      );
    }
  }

  Future<void> _editLongTextDialog(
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
        content: TextField(controller: ctrl, maxLines: 7, autofocus: true),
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

  Future<void> _addNoteDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: const Text('Nueva Nota de Sesión'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Título / Sesión'),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: contentCtrl,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Anotaciones'),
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
    if (ok == true && titleCtrl.text.trim().isNotEmpty) {
      final next = List<SessionNote>.from(sheet.sessionNotes)
        ..insert(
          0,
          SessionNote(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: titleCtrl.text.trim(),
            content: contentCtrl.text.trim(),
            createdAt: DateTime.now(),
          ),
        );
      onChanged(sheet.copyWith(sessionNotes: next));
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.bodyMedium,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value.isEmpty ? '—' : value),
          ],
        ),
      ),
    );
  }
}

class _RelationBlock extends StatelessWidget {
  const _RelationBlock({
    required this.label,
    required this.text,
    this.highlight = false,
  });

  final String label;
  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.crimsonWax.withValues(alpha: 0.08)
            : AppColors.parchmentBg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: highlight
              ? AppColors.crimsonWax.withValues(alpha: 0.5)
              : AppColors.parchmentBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: highlight ? AppColors.crimsonWax : AppColors.terracottaDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(text.isEmpty ? '—' : text),
        ],
      ),
    );
  }
}
