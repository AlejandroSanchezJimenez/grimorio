import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/grimorio_drawer.dart';
import '../../../core/widgets/parchment_widgets.dart';
import '../../auth/data/auth_repository.dart';
import '../../characters/data/character_repository.dart';
import '../../characters/domain/volkrum_character.dart';
import '../data/campaign_repository.dart';

class CampaignsListScreen extends ConsumerWidget {
  const CampaignsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final campaignsAsync = ref.watch(userCampaignsProvider);
    final isDesktop = MediaQuery.sizeOf(context).width >= 1000;

    return Scaffold(
      drawer: isDesktop ? const GrimorioDrawer() : null,
      bottomNavigationBar:
          isDesktop ? null : const GrimorioBottomNav(currentIndex: 1),
      appBar: AppBar(
        title: const Text('Campañas y Mesas'),
        actions: [
          if (user != null)
            IconButton(
              tooltip: 'Unirse con código',
              icon: const Icon(Icons.group_add_outlined),
              onPressed: () => _showJoinDialog(context, ref, user),
            ),
        ],
      ),
      floatingActionButton: user == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: AppColors.crimsonWax,
              foregroundColor: AppColors.parchmentLight,
              icon: const Icon(Icons.add),
              label: const Text('Nueva Campaña'),
              onPressed: () => _showCreateDialog(context, ref, user),
            ),
      body: DragonBackground(
        child: campaignsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Error al cargar campañas: $err'),
            ),
          ),
          data: (campaigns) {
            if (campaigns.isEmpty) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: ParchmentCard(
                      title: 'Sin Campañas Activas',
                      icon: Icons.explore_outlined,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Crea una campaña como Master, invita a tu grupo con un código o únete a una mesa existente eligiendo tu personaje.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: user == null
                                ? null
                                : () => _showCreateDialog(context, ref, user),
                            icon: const Icon(Icons.add_circle_outline),
                            label: const Text('Crear Campaña'),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: user == null
                                ? null
                                : () => _showJoinDialog(context, ref, user),
                            icon: const Icon(Icons.vpn_key_outlined),
                            label: const Text('Unirme con Código'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: campaigns.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final c = campaigns[index];
                final isMaster = user?.uid == c.masterUid;
                return InkWell(
                  onTap: () => context.go('/campaign/${c.id}'),
                  borderRadius: BorderRadius.circular(10),
                  child: ParchmentCard(
                    title: c.name,
                    icon: isMaster
                        ? Icons.workspace_premium_outlined
                        : Icons.groups_outlined,
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.inkDark.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Código: ${c.inviteCode}',
                        style: const TextStyle(
                          color: AppColors.goldLight,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (c.description.isNotEmpty) ...[
                          Text(
                            c.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                        ],
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text('Master: ${c.masterName}'),
                            ),
                            Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text(
                                '${c.members.length} miembros',
                              ),
                            ),
                            Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text(
                                c.sheetsPublicToAll
                                    ? 'Fichas públicas'
                                    : 'Fichas solo Master',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _showCreateDialog(
    BuildContext context,
    WidgetRef ref,
    AppUser user,
  ) async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final myChars = ref.read(charactersStreamProvider).value ?? const [];
    VolkrumCharacter? selectedChar;
    bool sheetsPublicToAll = true;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: AppColors.parchmentLight,
          title: const Text('Crear Nueva Campaña'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de la campaña *',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Descripción (opcional)',
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.terracotta,
                  title: const Text('Fichas visibles para todos'),
                  subtitle: Text(
                    sheetsPublicToAll
                        ? 'Todos los jugadores pueden ver las fichas del grupo.'
                        : 'Solo el Master puede ver las fichas de los demás.',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  value: sheetsPublicToAll,
                  onChanged: (v) => setLocal(() => sheetsPublicToAll = v),
                ),
                if (myChars.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<VolkrumCharacter?>(
                    value: selectedChar,
                    decoration: const InputDecoration(
                      labelText: '¿Entras también con un personaje?',
                    ),
                    items: [
                      const DropdownMenuItem<VolkrumCharacter?>(
                        value: null,
                        child: Text('Solo como Master (sin ficha)'),
                      ),
                      ...myChars.map(
                        (c) => DropdownMenuItem<VolkrumCharacter?>(
                          value: c,
                          child: Text(
                            '${c.activeSheet.survivorName} (Nvl ${c.activeSheet.level})',
                          ),
                        ),
                      ),
                    ],
                    onChanged: (v) => setLocal(() => selectedChar = v),
                  ),
                ],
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
              child: const Text('Crear Campaña'),
            ),
          ],
        ),
      ),
    );

    if (ok == true && context.mounted) {
      final created = await ref.read(campaignRepositoryProvider).createCampaign(
            name: nameCtrl.text,
            description: descCtrl.text,
            creator: user,
            sheetsPublicToAll: sheetsPublicToAll,
            initialCharacter: selectedChar,
          );
      if (context.mounted) {
        context.go('/campaign/${created.id}');
      }
    }
  }

  Future<void> _showJoinDialog(
    BuildContext context,
    WidgetRef ref,
    AppUser user,
  ) async {
    final codeCtrl = TextEditingController();
    final myChars = ref.read(charactersStreamProvider).value ?? const [];
    if (myChars.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Crea primero un personaje en "Mis Personajes" para poder unirte a una campaña.',
          ),
        ),
      );
      return;
    }

    VolkrumCharacter selectedChar = myChars.first;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: AppColors.parchmentLight,
          title: const Text('Unirse a Campaña'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Código de invitación (6 caracteres)',
                  hintText: 'Ej. GRIM42',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<VolkrumCharacter>(
                value: selectedChar,
                decoration: const InputDecoration(
                  labelText: 'Selecciona tu personaje',
                ),
                items: myChars
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(
                          '${c.activeSheet.survivorName} (Nvl ${c.activeSheet.level})',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setLocal(() => selectedChar = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (codeCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx, true);
              },
              child: const Text('Entrar a la Mesa'),
            ),
          ],
        ),
      ),
    );

    if (ok == true && context.mounted) {
      try {
        final joined =
            await ref.read(campaignRepositoryProvider).joinCampaignByCode(
                  inviteCode: codeCtrl.text,
                  user: user,
                  character: selectedChar,
                );
        if (context.mounted) {
          context.go('/campaign/${joined.id}');
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$e')),
          );
        }
      }
    }
  }
}
