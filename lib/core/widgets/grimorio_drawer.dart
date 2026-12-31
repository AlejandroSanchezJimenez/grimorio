import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/characters/presentation/quick_reference_sheet.dart';
import '../theme/app_theme.dart';

class GrimorioDrawer extends ConsumerWidget {
  const GrimorioDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;

    return Drawer(
      backgroundColor: AppColors.parchmentBg,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 44, 18, 18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.terracottaDark, AppColors.terracotta],
              ),
              border: Border(
                bottom: BorderSide(color: AppColors.goldLight, width: 2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.shield_moon_outlined,
                  size: 40,
                  color: AppColors.goldLight,
                ),
                const SizedBox(height: 10),
                Text(
                  'GRIMORIO · ROL',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.parchmentLight,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.displayName ?? user?.email ?? 'Aventurero',
                  style: const TextStyle(
                    color: AppColors.parchmentDark,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(
              Icons.groups_outlined,
              color: AppColors.terracottaDark,
            ),
            title: const Text('Mis Personajes'),
            onTap: () {
              Navigator.pop(context);
              context.go('/');
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.castle_outlined,
              color: AppColors.terracottaDark,
            ),
            title: const Text('Campañas y Mesas'),
            onTap: () {
              Navigator.pop(context);
              context.go('/campaigns');
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.person_outline,
              color: AppColors.terracottaDark,
            ),
            title: const Text('Mi Perfil y Cuenta'),
            onTap: () {
              Navigator.pop(context);
              context.go('/profile');
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.menu_book_rounded,
              color: AppColors.terracottaDark,
            ),
            title: const Text('Referencia Rápida'),
            onTap: () {
              Navigator.pop(context);
              showQuickReferenceModal(context);
            },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.crimsonWax),
            title: const Text(
              'Cerrar sesión',
              style: TextStyle(color: AppColors.crimsonWax),
            ),
            onTap: () {
              Navigator.pop(context);
              ref.read(authRepositoryProvider).signOut();
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

/// Barra de navegación inferior para móvil y tablet.
class GrimorioBottomNav extends StatelessWidget {
  const GrimorioBottomNav({super.key, required this.currentIndex});

  /// 0 = Personajes, 1 = Campañas, 2 = Reglas, 3 = Perfil
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      backgroundColor: AppColors.terracottaDark,
      indicatorColor: AppColors.goldLight.withValues(alpha: 0.28),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          color: selected ? AppColors.goldLight : AppColors.parchmentDark,
          fontSize: 11.5,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        );
      }),
      onDestinationSelected: (index) {
        if (index == 0) {
          context.go('/');
        } else if (index == 1) {
          context.go('/campaigns');
        } else if (index == 2) {
          showQuickReferenceModal(context);
        } else if (index == 3) {
          context.go('/profile');
        }
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.groups_outlined, color: AppColors.parchmentDark),
          selectedIcon: Icon(Icons.groups, color: AppColors.goldLight),
          label: 'Personajes',
        ),
        NavigationDestination(
          icon: Icon(Icons.castle_outlined, color: AppColors.parchmentDark),
          selectedIcon: Icon(Icons.castle, color: AppColors.goldLight),
          label: 'Campañas',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined, color: AppColors.parchmentDark),
          selectedIcon: Icon(Icons.menu_book, color: AppColors.goldLight),
          label: 'Reglas',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline, color: AppColors.parchmentDark),
          selectedIcon: Icon(Icons.person, color: AppColors.goldLight),
          label: 'Perfil',
        ),
      ],
    );
  }
}
