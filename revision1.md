# Revisión 1 · Hoja de Ruta de Mejoras para Grimorio (Volkrum)

Este documento recoge los pasos concretos para evolucionar **Grimorio** desde una ficha digital funcional hacia una herramienta rápida, cómoda y efectiva en mitad de una sesión de rol.

---

## Fase 1 · Comodidad Inmediata en Partida (Prioridad Alta)

### 1.1 Tirador de Dados Integrado (*Tap-to-Roll*)
- **Objetivo:** Evitar cálculos mentales o cambiar de app durante el combate y las pruebas.
- **Pasos:**
  1. Crear un `DiceRollerService` (con `dart:math` `Random`) que soporte expresiones estándar (`1d20+5`, `1d8+3`, `2d20kh1` para ventaja, `2d20kl1` para desventaja) y detecte críticos (`20` natural) y pifias (`1` natural).
  2. Hacer tocables las filas de **Habilidades**, **Tiradas de Salvación**, **Iniciativa** y **Ataques** en [combat_section.dart](lib/features/characters/presentation/widgets/combat_section.dart).
  3. Añadir pulsación larga (*long press*) para elegir **Normal / Ventaja / Desventaja**.
  4. Mostrar un banner/panel flotante no intrusivo en la parte inferior con el resultado de la tirada, desglose (`d20: 14 + 5 = 19`) e historial de las últimas 5-10 tiradas de la sesión.
  5. En ataques, incluir un botón rápido **"Tirar daño"** junto al resultado de impacto.

### 1.2 Daño y Curación Inteligente (Regla real de PG Temporales)
- **Objetivo:** Aplicar `17` de daño o `12` de curación en 2 toques, respetando las reglas de D&D/Volkrum.
- **Pasos:**
  1. Añadir un botón **"Daño / Curar"** en el bloque de Puntos de Golpe de [combat_section.dart](lib/features/characters/presentation/widgets/combat_section.dart).
  2. Implementar la lógica en `CharacterSheet` ([volkrum_character.dart](lib/features/characters/domain/volkrum_character.dart)):
     - `applyDamage(int amount)`: descuenta primero de `tempHp`; el sobrante se resta de `currentHp` (mínimo `0`).
     - `applyHealing(int amount)`: suma a `currentHp` (máximo `maxHp`) y reinicia `deathSuccesses` / `deathFailures` a `0` si el personaje estaba a `0 PG`.
  3. Si `currentHp` llega a `0`, resaltar automáticamente el bloque de **Salvaciones de Muerte**.

### 1.3 Botones de Descanso Corto y Descanso Largo
- **Objetivo:** Automatizar la recuperación entre combates y sesiones.
- **Pasos:**
  1. Añadir un menú o botones de **Descanso Corto (1 h)** y **Descanso Largo (8 h)** en la barra de combate.
  2. **Descanso Corto:** abrir un modal rápido que permita gastar `1..hitDiceRemaining` Dados de Golpe (tirando el dado + modificador de CON automáticamente) y restaurar el recurso de clase (`classResourceUsed = 0`).
  3. **Descanso Largo:** restaurar `currentHp = maxHp`, recuperar `max(1, level ~/ 2)` Dados de Golpe, resetear `classResourceUsed = 0` y limpiar `deathSuccesses` / `deathFailures`.

### 1.4 Tracker de Condiciones Activas
- **Objetivo:** Recordar al instante qué penalizaciones afectan al personaje en cada asalto.
- **Pasos:**
  1. Añadir `Set<VolkrumCondition> activeConditions` al modelo `CharacterSheet` (con serialización `toMap`/`fromMap`).
  2. Incluir las condiciones de la Página 3 del manual Volkrum: *Agarrado, Asustado, Aturdido, Cegado, Envenenado, Neutralizado, Tumbado, Inconsciente* + *Concentración*.
  3. Mostrar chips visibles en la parte superior de la ficha en **Modo Partida**; al tocar un chip se muestra su efecto resumido.

---

## Fase 2 · Fluidez Visual en Móvil y Web (Prioridad Media)

### 2.1 Bloque "En Mano / Favoritos" y Munición Rápida
- **Objetivo:** Reducir el scroll en móvil durante los combates.
- **Pasos:**
  1. Permitir marcar ataques o habilidades como **favoritas** (`Set<String> pinnedActions` en `CharacterSheet`).
  2. Mostrar una tarjeta compacta arriba del todo en la pestaña *Combate* con las acciones fijadas.
  3. Añadir soporte opcional de `ammoCount` / `ammoItemName` en `WeaponAttack` para restar `-1` bala o virote directamente desde la tarjeta de ataque.

### 2.2 Filtro de Habilidades y Edición Inline
- **Objetivo:** Encontrar rápido lo que usas y editar monedas/equipo sin fricción.
- **Pasos:**
  1. Añadir un selector **"Todas (18) | Competentes"** y un mini buscador en la tarjeta de Habilidades.
  2. En [equipment_section.dart](lib/features/characters/presentation/widgets/equipment_section.dart), permitir tocar el número de `PO / DP / PC` para sumar o restar una cantidad directa (ej. `+25 DP`, `-10 PO`).

---

## Fase 3 · Progresión y Extras de Campaña (Prioridad Baja / Evolución)

### 3.1 Asistente de Subida de Nivel (*Level Up Wizard*)
- **Objetivo:** Subir de nivel en `activeSheet` sin errores ni olvidar hitos de clase, manteniendo intacto `baseLvl1`.
- **Pasos:**
  1. Botón **"Subir a Nivel X"** visible en modo `Editar / Subir Nivel`.
  2. Paso 1: aumentar nivel, actualizar `hitDiceRemaining` y tirar o elegir media fija para los nuevos PG (`dado + CON`).
  3. Paso 2: recordar si corresponde elegir **Sendero** (nivel 3) o **Mejora de Característica / Dote** (niveles 4, 8, 12, 16, 19).
  4. Paso 3: guardar en `activeSheet` dejando `baseLvl1` intacto.

### 3.2 Retrato del Superviviente y Exportación
- **Objetivo:** Personalización visual y respaldo portátil.
- **Pasos:**
  1. Permitir subir retrato a Firebase Storage (o pegar URL) y mostrarlo en [characters_list_screen.dart](lib/features/characters/presentation/characters_list_screen.dart) y en la cabecera de la ficha.
  2. Botón de **Exportar a JSON** (copia de seguridad) y **Exportar a PDF** con la estética pergamino.

---

## Criterios de Validación por Cada Fase
1. `flutter analyze` sin errores ni warnings.
2. Tests unitarios en `test/` cubriendo toda nueva lógica de dominio (`applyDamage`, descansos, tiradas de dados, serialización).
3. Verificación en **Móvil** (pestañas) y **Web** (3 columnas) sin desbordamientos (*overflow*).
4. Reglas de Firestore (`users/{uid}/characters/{id}`) intactas y probadas.
