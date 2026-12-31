import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/grimorio_drawer.dart';
import '../../../core/widgets/parchment_widgets.dart';
import '../../characters/data/character_repository.dart';
import '../data/auth_repository.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    final characters = ref.watch(charactersStreamProvider).value ?? const [];

    final isDesktop = MediaQuery.sizeOf(context).width >= 1000;

    return Scaffold(
      drawer: isDesktop ? const GrimorioDrawer() : null,
      bottomNavigationBar:
          isDesktop ? null : const GrimorioBottomNav(currentIndex: 3),
      appBar: AppBar(
        leading: isDesktop
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/'),
              ),
        title: const Text('Perfil del Jugador'),
      ),
      body: DragonBackground(
        child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ParchmentCard(
                  title: 'Credenciales del Gremio',
                  icon: Icons.badge_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 28,
                            backgroundColor: AppColors.terracottaDark,
                            child: Icon(
                              Icons.person_outline,
                              size: 30,
                              color: AppColors.goldLight,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.displayName ?? 'Superviviente',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  user?.email ?? '',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Editar nombre',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: _busy || user == null
                                ? null
                                : () => _editNameDialog(
                                      context,
                                      user.displayName ?? '',
                                    ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Text(
                        'Supervivientes en tu Grimorio: ${characters.length}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'ID de cuenta: ${user?.uid ?? "—"}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () => ref.read(authRepositoryProvider).signOut(),
                        icon: const Icon(Icons.logout),
                        label: const Text('Cerrar sesión'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                ParchmentCard(
                  title: 'Pacto de Ceniza · Zona Peligrosa',
                  icon: Icons.warning_amber_rounded,
                  accentColor: AppColors.crimsonWax,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Eliminar tu cuenta borrará de forma permanente todas tus fichas y datos guardados en la nube, y cerrará tu acceso en Grimorio.',
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.crimsonWax,
                        ),
                        onPressed:
                            _busy ? null : () => _confirmDeleteAccount(context),
                        icon: const Icon(Icons.delete_forever_outlined),
                        label: Text(
                          _busy ? 'Eliminando...' : 'Eliminar cuenta y fichas',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  Future<void> _editNameDialog(BuildContext context, String current) async {
    final ctrl = TextEditingController(text: current);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: const Text('Nombre de Jugador'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nombre visible'),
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
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      await ref.read(authRepositoryProvider).updateDisplayName(ctrl.text);
      if (mounted) setState(() {});
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentLight,
        title: const Text('Confirmar eliminación de cuenta'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Esta acción es irreversible. Escribe ELIMINAR para confirmar:',
            ),
            const SizedBox(height: 10),
            TextField(
              controller: confirmCtrl,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'ELIMINAR'),
            ),
          ],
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
            onPressed: () {
              if (confirmCtrl.text.trim().toUpperCase() == 'ELIMINAR') {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Borrar todo'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).deleteAccount();
    } catch (e) {
      if (context.mounted) {
        final msg = e.toString().contains('requires-recent-login')
            ? 'Por seguridad de Firebase, cierra sesión y vuelve a iniciar sesión antes de eliminar tu cuenta.'
            : 'No se pudo eliminar la cuenta: $e';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
