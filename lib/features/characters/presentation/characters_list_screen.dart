import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/grimorio_drawer.dart';
import '../../../core/widgets/parchment_widgets.dart';
import '../../auth/data/auth_repository.dart';
import '../data/character_repository.dart';
import '../domain/volkrum_character.dart';

class CharactersListScreen extends ConsumerWidget {
  const CharactersListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final charactersAsync = ref.watch(charactersStreamProvider);

    final isDesktop = MediaQuery.sizeOf(context).width >= 1000;

    return Scaffold(
      drawer: isDesktop ? const GrimorioDrawer() : null,
      bottomNavigationBar:
          isDesktop ? null : const GrimorioBottomNav(currentIndex: 0),
      appBar: AppBar(
        title: const Text('Mis Personajes'),
        actions: [
          if (user != null)
            IconButton(
              tooltip: 'Mi Perfil',
              icon: const Icon(Icons.account_circle_outlined),
              onPressed: () => context.go('/profile'),
            ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
          if (user != null)
            PopupMenuButton<String>(
              tooltip: 'Más opciones',
              onSelected: (value) async {
                if (value == 'import_sample') {
                  await _importSampleToProfile(context, ref, user.uid);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'import_sample',
                  child: Row(
                    children: [
                      Icon(
                        Icons.auto_stories_outlined,
                        size: 18,
                        color: AppColors.terracottaDark,
                      ),
                      SizedBox(width: 8),
                      Text('Cargar ejemplo (Mira Valen)'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.crimsonWax,
        foregroundColor: AppColors.parchmentLight,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Lvl 1'),
        onPressed: user == null
            ? null
            : () => _showCreateDialog(context, ref, user.uid),
      ),
      body: DragonBackground(
        child: charactersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Error al cargar personajes: $err'),
          ),
        ),
        data: (characters) {
          if (characters.isEmpty) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ParchmentCard(
                    title: 'Posada Vacía',
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Todavía no has creado ningún superviviente en tu archivo.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: user == null
                              ? null
                              : () => _showCreateDialog(context, ref, user.uid),
                          icon: const Icon(Icons.person_add),
                          label: const Text('Crear personaje Nivel 1'),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: user == null
                              ? null
                              : () => _importSampleToProfile(
                                    context,
                                    ref,
                                    user.uid,
                                  ),
                          icon: const Icon(Icons.auto_stories_outlined),
                          label: const Text('Cargar ejemplo: Mira Valen'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 1000
                  ? 3
                  : (constraints.maxWidth > 650 ? 2 : 1);

              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  mainAxisExtent: 190,
                ),
                itemCount: characters.length,
                itemBuilder: (context, index) {
                  final char = characters[index];
                  return _CharacterSummaryCard(
                    character: char,
                    onTap: () => context.go('/character/${char.id}'),
                    onDelete: () => _confirmDelete(context, ref, char),
                  );
                },
              );
            },
          );
        },
      ),
      ),
    );
  }

  Future<void> _importSampleToProfile(
    BuildContext context,
    WidgetRef ref,
    String userId,
  ) async {
    try {
      final sample = VolkrumCharacter.sampleExample(userId: userId);
      await ref.read(characterRepositoryProvider).createCharacter(
            userId: userId,
            initialLvl1Sheet: sample.baseLvl1,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mira «Ceniza» Valen guardada en tu perfil.'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar en tu perfil: $e')),
        );
      }
    }
  }

  Future<void> _showCreateDialog(
    BuildContext context,
    WidgetRef ref,
    String userId,
  ) async {
    final nameCtrl = TextEditingController();
    final originCtrl = TextEditingController();
    final classCtrl = TextEditingController();
    final senderoCtrl = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: const Text('Nuevo Superviviente (Nivel 1)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre del superviviente *',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: originCtrl,
                decoration: const InputDecoration(
                  labelText: 'Origen (ej. Hijo de la Costa)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: classCtrl,
                decoration: const InputDecoration(
                  labelText: 'Clase (ej. Tahúr, Cazador)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: senderoCtrl,
                decoration: const InputDecoration(
                  labelText: 'Sendero (opcional)',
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
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: const Text('Crear Ficha'),
          ),
        ],
      ),
    );

    if (created == true && context.mounted) {
      final newChar = await ref
          .read(characterRepositoryProvider)
          .createCharacter(
            userId: userId,
            initialLvl1Sheet: CharacterSheet(
              survivorName: nameCtrl.text.trim(),
              origin: originCtrl.text.trim(),
              characterClass: classCtrl.text.trim(),
              sendero: senderoCtrl.text.trim(),
              level: 1,
            ),
          );
      if (context.mounted) {
        context.go('/character/${newChar.id}');
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    VolkrumCharacter character,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: const Text('Eliminar personaje'),
        content: Text(
          '¿Seguro que quieres borrar a ${character.activeSheet.survivorName}? Se perderán tanto la ficha actual como la versión Nivel 1.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.crimsonWax,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(characterRepositoryProvider).deleteCharacter(
            userId: character.userId,
            characterId: character.id,
          );
    }
  }
}

class _CharacterSummaryCard extends StatelessWidget {
  const _CharacterSummaryCard({
    required this.character,
    required this.onTap,
    required this.onDelete,
  });

  final VolkrumCharacter character;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final sheet = character.activeSheet;
    final hpRatio = sheet.maxHp > 0
        ? (sheet.currentHp / sheet.maxHp).clamp(0.0, 1.0)
        : 0.0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: ParchmentCard(
        title: sheet.survivorName,
        trailing: IconButton(
          icon: const Icon(
            Icons.delete_outline,
            color: AppColors.parchmentLight,
            size: 18,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          onPressed: onDelete,
        ),
        child: Row(
          children: [
            CharacterPortrait(portraitUrl: sheet.portraitUrl, size: 64),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    [
                      'Nivel ${sheet.level}',
                      if (sheet.characterClass.isNotEmpty) sheet.characterClass,
                      if (sheet.origin.isNotEmpty) sheet.origin,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.terracottaDark,
                        ),
                  ),
                  if (sheet.sendero.isNotEmpty)
                    Text(
                      sheet.sendero,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PG: ${sheet.currentHp} / ${sheet.maxHp}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.inkDark,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: hpRatio,
                                minHeight: 7,
                                backgroundColor: AppColors.parchmentDark,
                                color: AppColors.hpGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      _MiniChip(label: 'CA ${sheet.armorClass}'),
                      const SizedBox(width: 6),
                      _MiniChip(
                        label: 'Corr. ${sheet.corruptionLevel}/6',
                        color: AppColors.corruptionPurple,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (color ?? AppColors.terracotta).withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color ?? AppColors.terracotta, width: 0.8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color ?? AppColors.terracottaDark,
        ),
      ),
    );
  }
}
