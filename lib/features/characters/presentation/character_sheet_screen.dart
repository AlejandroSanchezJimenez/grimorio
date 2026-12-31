import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/grimorio_drawer.dart';
import '../../../core/widgets/parchment_widgets.dart';
import '../data/character_pdf_exporter.dart';
import '../data/character_repository.dart';
import '../data/portrait_storage_service.dart';
import '../domain/volkrum_character.dart';
import 'quick_reference_sheet.dart';
import 'widgets/combat_section.dart';
import 'widgets/equipment_section.dart';
import 'widgets/level_progression_section.dart';
import 'widgets/profile_corruption_section.dart';
import 'widgets/roll_history_banner.dart';

enum SheetViewMode {
  play(
    'Jugando',
    Icons.sports_esports_outlined,
    'Solo cambia vida, dados, monedas y notas sin riesgo de borrar tus atributos.',
  ),
  edit(
    'Editar ficha',
    Icons.edit_note,
    'Todo desbloqueado para cambiar atributos, armas, habilidades o subir de nivel.',
  ),
  baseLvl1(
    'Copia Nivel 1',
    Icons.lock_outline,
    'Foto original de cuando creaste el personaje a nivel 1 (solo lectura).',
  );

  const SheetViewMode(this.label, this.icon, this.hint);
  final String label;
  final IconData icon;
  final String hint;
}

class CharacterSheetScreen extends ConsumerStatefulWidget {
  const CharacterSheetScreen({super.key, required this.characterId});

  final String characterId;

  @override
  ConsumerState<CharacterSheetScreen> createState() =>
      _CharacterSheetScreenState();
}

class _CharacterSheetScreenState extends ConsumerState<CharacterSheetScreen> {
  SheetViewMode _mode = SheetViewMode.play;
  bool _saving = false;

  final _combatKey = GlobalKey();
  final _equipmentKey = GlobalKey();
  final _progressionKey = GlobalKey();
  final _profileKey = GlobalKey();

  void _scrollToSection(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _updateActiveSheet(
    VolkrumCharacter character,
    CharacterSheet nextSheet,
  ) async {
    setState(() => _saving = true);
    try {
      await ref.read(characterRepositoryProvider).saveCharacter(
            character.copyWith(activeSheet: nextSheet),
          );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editPortraitDialog(
    BuildContext context,
    VolkrumCharacter character,
    CharacterSheet sheet,
  ) async {
    final urlCtrl = TextEditingController(text: sheet.portraitUrl);
    bool uploading = false;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: AppColors.parchmentLight,
          title: const Text('Retrato del Personaje (Imagen o GIF)'),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CharacterPortrait(portraitUrl: urlCtrl.text, size: 110),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: uploading
                      ? null
                      : () async {
                          setLocal(() => uploading = true);
                          try {
                            final uploadedUrl = await PortraitStorageService
                                .pickAndUploadPortrait(
                              userId: character.userId,
                              characterId: character.id,
                            );
                            if (uploadedUrl != null) {
                              urlCtrl.text = uploadedUrl;
                              setLocal(() {});
                            }
                          } catch (e) {
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text('$e')),
                              );
                            }
                          } finally {
                            setLocal(() => uploading = false);
                          }
                        },
                  icon: uploading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.parchmentLight,
                          ),
                        )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: Text(
                    uploading
                        ? 'Subiendo a la nube...'
                        : 'Subir imagen o GIF desde dispositivo',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: urlCtrl,
                  onChanged: (_) => setLocal(() {}),
                  decoration: const InputDecoration(
                    labelText: 'O pega una URL (.gif, .png, .jpg)',
                    hintText: 'https://.../mi-personaje.gif',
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
              onPressed: uploading ? null : () => Navigator.pop(ctx, true),
              child: const Text('Guardar Retrato'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      await _updateActiveSheet(
        character,
        sheet.copyWith(portraitUrl: urlCtrl.text.trim()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final charsAsync = ref.watch(charactersStreamProvider);

    return charsAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('Error al cargar ficha: $err')),
      ),
      data: (characters) {
        final character = characters
            .where((c) => c.id == widget.characterId)
            .firstOrNull;

        if (character == null) {
          return Scaffold(
            appBar: AppBar(
              leading: BackButton(onPressed: () => context.go('/')),
              title: const Text('Personaje no encontrado'),
            ),
            body: const Center(
              child: Text('No se encontró la ficha solicitada.'),
            ),
          );
        }

        final isLvl1View = _mode == SheetViewMode.baseLvl1;
        final canEditStructure = _mode == SheetViewMode.edit;
        final canEditPlay =
            _mode == SheetViewMode.play || _mode == SheetViewMode.edit;
        final displayedSheet =
            isLvl1View ? character.baseLvl1 : character.activeSheet;

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isDesktop3Col = width >= 1150;
            final isTablet2Col = width >= 720 && width < 1150;
            final isMobile = width < 720;
            final isDesktopNav = width >= 1000;

            return Scaffold(
              drawer: isDesktopNav ? const GrimorioDrawer() : null,
              bottomNavigationBar: isDesktopNav
                  ? null
                  : const GrimorioBottomNav(currentIndex: 0),
              appBar: AppBar(
                leading: IconButton(
                  tooltip: 'Volver a Mis Personajes',
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.go('/'),
                ),
                title: Text(displayedSheet.survivorName),
                actions: [
                  if (_saving)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Center(
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.goldLight,
                          ),
                        ),
                      ),
                    ),
                  IconButton(
                    tooltip: 'Compartir / Exportar PDF',
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    onPressed: () =>
                        CharacterPdfExporter.shareCharacterPdf(displayedSheet),
                  ),
                  IconButton(
                    tooltip: 'Referencia Rápida (Reglas)',
                    icon: const Icon(Icons.menu_book_rounded),
                    onPressed: () => showQuickReferenceModal(context),
                  ),
                  if (isDesktopNav)
                    IconButton(
                      tooltip: 'Mi Perfil',
                      icon: const Icon(Icons.account_circle_outlined),
                      onPressed: () => context.go('/profile'),
                    ),
                ],
              ),
              body: DragonBackground(
                child: Column(
                children: [
                  // Cabecera Hero Medieval (siempre visible arriba)
                  _HeroSheetHeader(
                    sheet: displayedSheet,
                    mode: _mode,
                    canEditPortrait: canEditPlay,
                    onModeChanged: (m) => setState(() => _mode = m),
                    onEditPortrait: () => _editPortraitDialog(
                      context,
                      character,
                      displayedSheet,
                    ),
                  ),

                  // En móvil: barra de acceso rápido por scroll
                  if (isMobile)
                    Container(
                      color: AppColors.parchmentDark,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _JumpPill(
                              label: 'Combate',
                              icon: Icons.gavel,
                              onTap: () => _scrollToSection(_combatKey),
                            ),
                            _JumpPill(
                              label: 'Equipo',
                              icon: Icons.backpack_outlined,
                              onTap: () => _scrollToSection(_equipmentKey),
                            ),
                            _JumpPill(
                              label: 'Progresión',
                              icon: Icons.auto_graph_outlined,
                              onTap: () => _scrollToSection(_progressionKey),
                            ),
                            _JumpPill(
                              label: 'Perfil y Corr.',
                              icon: Icons.auto_stories_outlined,
                              onTap: () => _scrollToSection(_profileKey),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Cuerpo principal: 1 pantalla completa sin pestañas ocultas
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(14),
                      child: isDesktop3Col
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: CombatSection(
                                    sheet: displayedSheet,
                                    canEditStructure: canEditStructure,
                                    canEditPlay: canEditPlay,
                                    onChanged: (next) =>
                                        _updateActiveSheet(character, next),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  flex: 4,
                                  child: Column(
                                    children: [
                                      EquipmentSection(
                                        sheet: displayedSheet,
                                        canEditStructure: canEditStructure,
                                        canEditPlay: canEditPlay,
                                        onChanged: (next) =>
                                            _updateActiveSheet(character, next),
                                      ),
                                      const SizedBox(height: 14),
                                      LevelProgressionSection(
                                        sheet: displayedSheet,
                                        canEditStructure: canEditStructure,
                                        canEditPlay: canEditPlay,
                                        onChanged: (next) =>
                                            _updateActiveSheet(character, next),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  flex: 4,
                                  child: ProfileCorruptionSection(
                                    sheet: displayedSheet,
                                    canEditStructure: canEditStructure,
                                    canEditPlay: canEditPlay,
                                    onChanged: (next) =>
                                        _updateActiveSheet(character, next),
                                  ),
                                ),
                              ],
                            )
                          : (isTablet2Col
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: CombatSection(
                                        sheet: displayedSheet,
                                        canEditStructure: canEditStructure,
                                        canEditPlay: canEditPlay,
                                        onChanged: (next) =>
                                            _updateActiveSheet(character, next),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      flex: 5,
                                      child: Column(
                                        children: [
                                          EquipmentSection(
                                            sheet: displayedSheet,
                                            canEditStructure: canEditStructure,
                                            canEditPlay: canEditPlay,
                                            onChanged: (next) =>
                                                _updateActiveSheet(
                                                    character, next),
                                          ),
                                          const SizedBox(height: 14),
                                          LevelProgressionSection(
                                            sheet: displayedSheet,
                                            canEditStructure: canEditStructure,
                                            canEditPlay: canEditPlay,
                                            onChanged: (next) =>
                                                _updateActiveSheet(
                                                    character, next),
                                          ),
                                          const SizedBox(height: 14),
                                          ProfileCorruptionSection(
                                            sheet: displayedSheet,
                                            canEditStructure: canEditStructure,
                                            canEditPlay: canEditPlay,
                                            onChanged: (next) =>
                                                _updateActiveSheet(
                                                    character, next),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    KeyedSubtree(
                                      key: _combatKey,
                                      child: CombatSection(
                                        sheet: displayedSheet,
                                        canEditStructure: canEditStructure,
                                        canEditPlay: canEditPlay,
                                        onChanged: (next) =>
                                            _updateActiveSheet(character, next),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    KeyedSubtree(
                                      key: _equipmentKey,
                                      child: EquipmentSection(
                                        sheet: displayedSheet,
                                        canEditStructure: canEditStructure,
                                        canEditPlay: canEditPlay,
                                        onChanged: (next) =>
                                            _updateActiveSheet(character, next),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    KeyedSubtree(
                                      key: _progressionKey,
                                      child: LevelProgressionSection(
                                        sheet: displayedSheet,
                                        canEditStructure: canEditStructure,
                                        canEditPlay: canEditPlay,
                                        onChanged: (next) =>
                                            _updateActiveSheet(character, next),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    KeyedSubtree(
                                      key: _profileKey,
                                      child: ProfileCorruptionSection(
                                        sheet: displayedSheet,
                                        canEditStructure: canEditStructure,
                                        canEditPlay: canEditPlay,
                                        onChanged: (next) =>
                                            _updateActiveSheet(character, next),
                                      ),
                                    ),
                                  ],
                                )),
                    ),
                  ),
                  const RollHistoryBanner(),
                ],
              ),
              ),
            );
          },
        );
      },
    );
  }
}

class _HeroSheetHeader extends StatelessWidget {
  const _HeroSheetHeader({
    required this.sheet,
    required this.mode,
    required this.canEditPortrait,
    required this.onModeChanged,
    required this.onEditPortrait,
  });

  final CharacterSheet sheet;
  final SheetViewMode mode;
  final bool canEditPortrait;
  final ValueChanged<SheetViewMode> onModeChanged;
  final VoidCallback onEditPortrait;

  @override
  Widget build(BuildContext context) {
    final isLvl1 = mode == SheetViewMode.baseLvl1;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isLvl1
              ? [AppColors.lockedBlueGrey, const Color(0xFF36414C)]
              : [AppColors.terracottaDark, const Color(0xFF3D1A13)],
        ),
        border: const Border(
          bottom: BorderSide(color: AppColors.goldLight, width: 1.8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CharacterPortrait(
                portraitUrl: sheet.portraitUrl,
                size: 62,
                showEditBadge: canEditPortrait,
                onTap: canEditPortrait ? onEditPortrait : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        'Nivel ${sheet.level}',
                        if (sheet.characterClass.isNotEmpty)
                          sheet.characterClass,
                        if (sheet.sendero.isNotEmpty) sheet.sendero,
                      ].join(' · '),
                      style: const TextStyle(
                        color: AppColors.goldLight,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (sheet.origin.isNotEmpty) sheet.origin,
                        if (sheet.background.isNotEmpty) sheet.background,
                      ].join(' · '),
                      style: const TextStyle(
                        color: AppColors.parchmentDark,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: SheetViewMode.values.map((m) {
                          final selected = m == mode;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              selected: selected,
                              visualDensity: VisualDensity.compact,
                              backgroundColor:
                                  AppColors.inkDark.withValues(alpha: 0.3),
                              selectedColor: AppColors.goldLight,
                              labelStyle: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: selected
                                    ? AppColors.inkDark
                                    : AppColors.parchmentLight,
                              ),
                              label: Text(m.label),
                              onSelected: (_) => onModeChanged(m),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      mode.hint,
                      style: const TextStyle(
                        color: AppColors.parchmentDark,
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JumpPill extends StatelessWidget {
  const _JumpPill({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ActionChip(
        avatar: Icon(icon, size: 15, color: AppColors.terracottaDark),
        label: Text(label, style: const TextStyle(fontSize: 11.5)),
        visualDensity: VisualDensity.compact,
        onPressed: onTap,
      ),
    );
  }
}
