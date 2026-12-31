import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/parchment_widgets.dart';

/// Modal de Referencia Rápida (Página 3 del manual Volkrum).
void showQuickReferenceModal(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.parchmentBg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.terracottaDark,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.menu_book_rounded,
                  color: AppColors.goldLight,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'REFERENCIA RÁPIDA · REGLAS',
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                          color: AppColors.parchmentLight,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.parchmentLight),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.all(16),
              children: const [
                _RefBlock(
                  title: 'En tu Turno',
                  items: [
                    '• Movimiento: hasta tu velocidad (puedes dividirlo antes y después de atacar).',
                    '• Acción: Atacar, Lanzar conjuro, Correr, Destrabarse, Esquivar, Ayudar, Esconderse, Preparar o Usar objeto.',
                    '• Acción adicional (Bonus): solo si un rasgo, conjuro o arma lo indica.',
                    '• Reacción (1 por ronda): Ataque de oportunidad u habilidad reactiva.',
                  ],
                ),
                SizedBox(height: 12),
                _RefBlock(
                  title: 'Cobertura',
                  items: [
                    '• Media cobertura: +2 a la CA y salvaciones de DES.',
                    '• Tres cuartos: +5 a la CA y salvaciones de DES.',
                    '• Cobertura total: no puede ser objetivo directo.',
                  ],
                ),
                SizedBox(height: 12),
                _RefBlock(
                  title: '0 Puntos de Golpe y Descansos',
                  items: [
                    '• Al llegar a 0 PG caes inconsciente. En cada turno tiras 1d20: 10+ es éxito, 9- es fallo (3 éxitos = estable; 3 fallos = muerte).',
                    '• 1 natural cuenta como 2 fallos; 20 natural recuperas 1 PG.',
                    '• Descanso corto (1 h): puedes gastar Dados de Golpe para curarte.',
                    '• Descanso largo (8 h): recuperas todos los PG, la mitad de Dados de Golpe y los recursos de clase.',
                  ],
                ),
                SizedBox(height: 12),
                _RefBlock(
                  title: 'Condiciones Comunes',
                  items: [
                    '• Agarrado: velocidad 0.',
                    '• Asustado: desventaja en pruebas/ataques mientras veas la fuente del miedo.',
                    '• Aturdido: incapacitado, falla salvaciones de FUE/DES, ataques contra ti tienen ventaja.',
                    '• Cegado: fallas pruebas de vista, ataques contra ti con ventaja, tus ataques con desventaja.',
                    '• Derribado: levantarte cuesta la mitad de movimiento; ataques cuerpo a cuerpo a 1,5 m con ventaja, a distancia con desventaja.',
                    '• Envenenado: desventaja en tiradas de ataque y pruebas de característica.',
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

class _RefBlock extends StatelessWidget {
  const _RefBlock({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return ParchmentCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items
            .map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(line, style: Theme.of(context).textTheme.bodyMedium),
              ),
            )
            .toList(),
      ),
    );
  }
}
