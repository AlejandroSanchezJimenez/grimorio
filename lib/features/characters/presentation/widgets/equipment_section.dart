import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/parchment_widgets.dart';
import '../../domain/volkrum_character.dart';

class EquipmentSection extends StatelessWidget {
  const EquipmentSection({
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
        // Monedas: PO, DP, PC
        ParchmentCard(
          title: 'Bolsa de Monedas',
          icon: Icons.monetization_on_outlined,
          child: Row(
            children: [
              Expanded(
                child: _CoinBox(
                  label: 'PO',
                  subtitle: 'Oro',
                  amount: sheet.currency.po,
                  editable: canEditPlay,
                  onChanged: (v) => onChanged(
                    sheet.copyWith(currency: sheet.currency.copyWith(po: v)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CoinBox(
                  label: 'DP',
                  subtitle: 'Plata',
                  amount: sheet.currency.dp,
                  editable: canEditPlay,
                  onChanged: (v) => onChanged(
                    sheet.copyWith(currency: sheet.currency.copyWith(dp: v)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CoinBox(
                  label: 'PC',
                  subtitle: 'Cobre',
                  amount: sheet.currency.pc,
                  editable: canEditPlay,
                  onChanged: (v) => onChanged(
                    sheet.copyWith(currency: sheet.currency.copyWith(pc: v)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Inventario
        ParchmentCard(
          title: 'Equipo e Inventario',
          icon: Icons.backpack_outlined,
          trailing: canEditPlay
              ? IconButton(
                  icon: const Icon(
                    Icons.add,
                    color: AppColors.parchmentLight,
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _addItemDialog(context),
                )
              : null,
          child: sheet.inventory.isEmpty
              ? const Text('Mochila vacía.')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Toca el estado de un objeto para marcar si lo llevas equipado/en mano o guardado en la mochila.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(sheet.inventory.length, (i) {
                      final item = sheet.inventory[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.parchmentBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: item.equipped
                                ? AppColors.terracotta
                                : AppColors.parchmentBorder,
                          ),
                        ),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: canEditPlay
                                  ? () {
                                      final next = List<InventoryItem>.from(
                                        sheet.inventory,
                                      );
                                      next[i] = item.copyWith(
                                        equipped: !item.equipped,
                                      );
                                      onChanged(
                                        sheet.copyWith(inventory: next),
                                      );
                                    }
                                  : null,
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: item.equipped
                                      ? AppColors.terracottaDark
                                      : AppColors.parchmentDark,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      item.equipped
                                          ? Icons.shield_outlined
                                          : Icons.backpack_outlined,
                                      size: 14,
                                      color: item.equipped
                                          ? AppColors.goldLight
                                          : AppColors.inkMuted,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      item.equipped ? 'Equipado' : 'Mochila',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: item.equipped
                                            ? AppColors.parchmentLight
                                            : AppColors.inkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${item.name} (x${item.quantity})',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (item.notes.isNotEmpty)
                                    Text(
                                      item.notes,
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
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
                                  final next = List<InventoryItem>.from(
                                    sheet.inventory,
                                  )..removeAt(i);
                                  onChanged(sheet.copyWith(inventory: next));
                                },
                              ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
        ),
        const SizedBox(height: 14),

        // Competencias e idiomas
        ParchmentCard(
          title: 'Competencias e Idiomas',
          trailing: canEditStructure
              ? IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.parchmentLight,
                    size: 18,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _editTextDialog(
                    context,
                    title: 'Competencias e Idiomas',
                    initial: sheet.proficienciesAndLanguages,
                    onSave: (v) => onChanged(
                      sheet.copyWith(proficienciesAndLanguages: v),
                    ),
                  ),
                )
              : null,
          child: Text(
            sheet.proficienciesAndLanguages.isEmpty
                ? 'Sin competencias o idiomas anotados.'
                : sheet.proficienciesAndLanguages,
          ),
        ),
      ],
    );
  }

  Future<void> _addItemDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final notesCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: const Text('Añadir Objeto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Objeto'),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Cantidad'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: notesCtrl,
              decoration: const InputDecoration(labelText: 'Notas (opcional)'),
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
            child: const Text('Añadir'),
          ),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      final next = List<InventoryItem>.from(sheet.inventory)
        ..add(
          InventoryItem(
            name: nameCtrl.text.trim(),
            quantity: (int.tryParse(qtyCtrl.text.trim()) ?? 1).clamp(1, 999),
            notes: notesCtrl.text.trim(),
          ),
        );
      onChanged(sheet.copyWith(inventory: next));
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
        content: TextField(
          controller: ctrl,
          maxLines: 6,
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
    if (ok == true) onSave(ctrl.text.trim());
  }
}

class _CoinBox extends StatelessWidget {
  const _CoinBox({
    required this.label,
    required this.subtitle,
    required this.amount,
    required this.editable,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final int amount;
  final bool editable;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.parchmentBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.goldBronze),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.terracottaDark,
                  fontWeight: FontWeight.bold,
                ),
          ),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (editable)
                InkWell(
                  onTap: amount > 0 ? () => onChanged(amount - 1) : null,
                  child: const Icon(Icons.remove, size: 18),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '$amount',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
              ),
              if (editable)
                InkWell(
                  onTap: () => onChanged(amount + 1),
                  child: const Icon(Icons.add, size: 18),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
