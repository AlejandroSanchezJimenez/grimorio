import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Fondo de pergamino con marca de agua de dragón medieval.
class DragonBackground extends StatelessWidget {
  const DragonBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/dragon_bg.png',
          fit: BoxFit.cover,
          opacity: const AlwaysStoppedAnimation(0.35),
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
        child,
      ],
    );
  }
}

/// Tarjeta estilo pergamino ornamentado con doble marco dorado/terracota.
class ParchmentCard extends StatelessWidget {
  const ParchmentCard({
    super.key,
    required this.child,
    this.title,
    this.icon,
    this.trailing,
    this.padding = const EdgeInsets.all(14),
    this.accentColor,
  });

  final Widget child;
  final String? title;
  final IconData? icon;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final headerColor = accentColor ?? AppColors.terracottaDark;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.parchmentLight,
            Color(0xFFF3EBD8),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.goldBronze, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: AppColors.inkDark.withValues(alpha: 0.16),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.parchmentBorder.withValues(alpha: 0.6),
            width: 0.8,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      headerColor,
                      Color.lerp(headerColor, AppColors.inkDark, 0.22)!,
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(7),
                  ),
                  border: const Border(
                    bottom: BorderSide(color: AppColors.goldLight, width: 1.2),
                  ),
                ),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 16, color: AppColors.goldLight),
                      const SizedBox(width: 7),
                    ],
                    Expanded(
                      child: Text(
                        title!.toUpperCase(),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.parchmentLight,
                              fontSize: 12.5,
                              letterSpacing: 1.15,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    if (trailing != null) trailing!,
                  ],
                ),
              ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

/// Retrato del superviviente con marco dorado medieval (soporta imágenes y GIFs).
class CharacterPortrait extends StatelessWidget {
  const CharacterPortrait({
    super.key,
    required this.portraitUrl,
    this.size = 76,
    this.onTap,
    this.showEditBadge = false,
  });

  final String portraitUrl;
  final double size;
  final VoidCallback? onTap;
  final bool showEditBadge;

  @override
  Widget build(BuildContext context) {
    final hasUrl = portraitUrl.trim().isNotEmpty;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AppColors.parchmentDark,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.goldLight, width: 2.2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.inkDark.withValues(alpha: 0.35),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9.5),
              child: hasUrl
                  ? Image.network(
                      portraitUrl.trim(),
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      errorBuilder: (_, error, _) {
                        debugPrint('Error cargando retrato: $error');
                        return _fallbackCrest();
                      },
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.terracotta,
                          ),
                        );
                      },
                    )
                  : _fallbackCrest(),
            ),
          ),
          if (showEditBadge && onTap != null)
            Positioned(
              right: -4,
              bottom: -4,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.crimsonWax,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.goldLight, width: 1.2),
                ),
                child: const Icon(
                  Icons.image_outlined,
                  size: 13,
                  color: AppColors.parchmentLight,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _fallbackCrest() {
    return Container(
      color: AppColors.terracottaDark.withValues(alpha: 0.14),
      child: Icon(
        Icons.shield_moon_outlined,
        size: size * 0.48,
        color: AppColors.terracottaDark,
      ),
    );
  }
}

/// Caja de estadística característica de D&D (puntuación y modificador).
class StatBox extends StatelessWidget {
  const StatBox({
    super.key,
    required this.label,
    required this.score,
    required this.modifier,
    this.editable = false,
    this.onChanged,
  });

  final String label;
  final int score;
  final int modifier;
  final bool editable;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final modText = modifier >= 0 ? '+$modifier' : '$modifier';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.parchmentBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.terracotta, width: 1.2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.terracottaDark,
                  letterSpacing: 0.8,
                  fontSize: 11,
                ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.terracottaDark,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.goldBronze, width: 0.8),
            ),
            child: Text(
              modText,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.parchmentLight,
                    fontWeight: FontWeight.bold,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
          ),
          const SizedBox(height: 4),
          if (editable && onChanged != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                _MiniStepButton(
                  icon: Icons.remove,
                  onTap: score > 1 ? () => onChanged!(score - 1) : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    '$score',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ),
                _MiniStepButton(
                  icon: Icons.add,
                  onTap: score < 30 ? () => onChanged!(score + 1) : null,
                ),
              ],
            )
          else
            Text(
              '$score',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.inkMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
        ],
      ),
    );
  }
}

class _MiniStepButton extends StatelessWidget {
  const _MiniStepButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: AppColors.parchmentDark,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.parchmentBorder),
        ),
        child: Icon(icon, size: 14, color: AppColors.inkDark),
      ),
    );
  }
}

/// Indicador tipo escudo para CA, Iniciativa o Velocidad.
class ShieldBadge extends StatelessWidget {
  const ShieldBadge({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.parchmentBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.goldBronze, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.inkDark.withValues(alpha: 0.08),
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: AppColors.terracotta),
              const SizedBox(height: 2),
            ],
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.inkDark,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label.toUpperCase(),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
