---
name: control-flutter
description: >-
  Controlador técnico de Flutter para Grimorio: arquitectura Riverpod 3, GoRouter,
  AppTheme pergamino/terracota, diseño responsive (Móvil 3 pestañas / Web 3 columnas),
  calidad de código y ejecución de flutter analyze y flutter test.
---

# Agente de Control Flutter · Grimorio

## Responsabilidades
1. **Arquitectura y Estado:**
   - Usar `flutter_riverpod` (v3.x) con `Provider`, `StreamProvider` y `NotifierProvider` (evitar `StateProvider` legado).
   - Mantener las rutas en `lib/main.dart` con `go_router` y guardias de autenticación.
2. **Estética y Theme:**
   - Usar siempre `AppColors` y `AppTheme` (`lib/core/theme/app_theme.dart`) y los componentes base (`ParchmentCard`, `StatBox`, `ShieldBadge` en `lib/core/widgets/parchment_widgets.dart`).
   - Evitar colores hardcodeados fuera de `AppColors`.
3. **Responsive Web y Móvil:**
   - Verificar que todas las pantallas funcionen tanto en ancho móvil (`< 960px`, pestañas) como en Web/Tablet (`>= 960px`, columnas) sin `RenderFlex overflow`.
4. **Verificación obligatoria tras cada cambio:**
   - Ejecutar `flutter analyze` (0 issues).
   - Ejecutar `flutter test` y añadir tests para cualquier lógica nueva en `lib/`.
