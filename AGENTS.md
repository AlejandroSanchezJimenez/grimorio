# AGENTS.md · Guía de Agentes de Control de Grimorio

Este proyecto (**Grimorio**) es una aplicación Flutter (Web, Android e iOS) con backend Firebase para gestionar fichas de rol del sistema **Volkrum** (D&D 5e personalizado).

## Documentos de Referencia
- Plan de evolución y mejoras: [revision1.md](revision1.md)
- Modelo principal: [volkrum_character.dart](lib/features/characters/domain/volkrum_character.dart)
- Reglas de seguridad Firestore: [firestore.rules](firestore.rules)

## Agentes Especializados del Workspace (`.agents/skills/`)
1. **`control-flutter`**: Arquitectura Flutter, Riverpod 3, GoRouter, `AppTheme` medieval, diseño responsive y calidad (`flutter analyze` + `flutter test`).
2. **`control-firebase`**: Firebase Auth (Email/Google), Cloud Firestore (`users/{uid}/characters/{id}`), `firestore.rules` y configuración Android/Web/iOS (`grimorio-f9153`).
3. **`control-reglamento-volkrum`**: Reglas de D&D 5e y adaptaciones de *Volkrum* (18 habilidades, Folclore/Saber Prohibido, Recurso de Clase + CD, armas con Alcance/Recarga, `PO/DP/PC`, 6 hitos de Corrupción, `baseLvl1` inmutable vs `activeSheet`).
4. **`control-ux-campana`**: Comodidad en mesa durante partidas reales (Tap-to-Roll, acciones fijadas, edición rápida con mínima fricción).
