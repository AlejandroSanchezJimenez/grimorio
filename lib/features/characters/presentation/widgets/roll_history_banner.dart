import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/dice_roller.dart';

class RollHistoryBanner extends ConsumerStatefulWidget {
  const RollHistoryBanner({super.key});

  @override
  ConsumerState<RollHistoryBanner> createState() => _RollHistoryBannerState();
}

class _RollHistoryBannerState extends ConsumerState<RollHistoryBanner> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(rollHistoryProvider);
    if (history.isEmpty) return const SizedBox.shrink();

    final latest = history.first;
    final totalColor = latest.isCrit
        ? AppColors.hpGreen
        : (latest.isFumble ? AppColors.crimsonWax : AppColors.goldLight);

    return Material(
      elevation: 8,
      color: AppColors.terracottaDark,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_expanded && history.length > 1)
              Container(
                constraints: const BoxConstraints(maxHeight: 160),
                color: AppColors.inkDark.withValues(alpha: 0.25),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  itemCount: history.length - 1,
                  separatorBuilder: (_, _) => Divider(
                    height: 8,
                    color: AppColors.parchmentBorder.withValues(alpha: 0.3),
                  ),
                  itemBuilder: (_, index) {
                    final item = history[index + 1];
                    return Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.label,
                            style: const TextStyle(
                              color: AppColors.parchmentLight,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          item.breakdown,
                          style: const TextStyle(
                            color: AppColors.parchmentDark,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${item.total}',
                          style: const TextStyle(
                            color: AppColors.goldLight,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.inkDark.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: totalColor, width: 1.4),
                    ),
                    child: Text(
                      '${latest.total}',
                      style: TextStyle(
                        color: totalColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${latest.label}${latest.mode != RollMode.normal ? ' (${latest.mode.label})' : ''}',
                          style: const TextStyle(
                            color: AppColors.parchmentLight,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${latest.expression} · ${latest.breakdown}'
                          '${latest.isCrit ? ' · ¡CRÍTICO!' : ''}'
                          '${latest.isFumble ? ' · ¡PIFIA!' : ''}',
                          style: const TextStyle(
                            color: AppColors.parchmentDark,
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (latest.damageExpression != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.goldLight,
                          side: const BorderSide(color: AppColors.goldLight),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () {
                          ref.read(rollHistoryProvider.notifier).rollExpression(
                                label: 'Daño · ${latest.label}',
                                expression: latest.damageExpression!,
                              );
                        },
                        child: const Text(
                          'Daño',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  if (history.length > 1)
                    IconButton(
                      tooltip: _expanded ? 'Ocultar historial' : 'Ver historial',
                      icon: Icon(
                        _expanded ? Icons.expand_more : Icons.expand_less,
                        color: AppColors.parchmentLight,
                        size: 20,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => setState(() => _expanded = !_expanded),
                    ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Limpiar tiradas',
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.parchmentDark,
                      size: 18,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () =>
                        ref.read(rollHistoryProvider.notifier).clear(),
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
