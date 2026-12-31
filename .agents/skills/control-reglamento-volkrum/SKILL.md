---
name: control-reglamento-volkrum
description: >-
  Controlador de reglas D&D 5e y sistema personalizado Volkrum: valida cálculos de
  modificadores, bono de competencia, 18 habilidades (Folclore y Saber Prohibido),
  recurso de clase + CD, armas con Alcance/Recarga, monedas PO/DP/PC, Corrupción (0-6),
  daño con PG temporales, descansos y separación estricta baseLvl1 vs activeSheet.
---

# Agente de Control de Reglamento D&D / Volkrum

## Reglas Inviolables del Sistema
1. **Integridad de Nivel 1 (`baseLvl1` vs `activeSheet`):**
   - `baseLvl1` es la foto inmutable del personaje a nivel 1; nunca debe sobrescribirse al editar en partida o subir de nivel.
   - `activeSheet` es la ficha viva que evoluciona durante la campaña.
2. **Habilidades Volkrum (18 exactas):**
   - Sustituye *Arcano* y *Religión* por **Folclore y Superstición (INT)** y **Saber Prohibido (INT)**.
   - Competencia = `proficiencyBonus` (`2 + ((level - 1) ~/ 4)`); Pericia = `2 * proficiencyBonus`; más `manualBonus` opcional.
3. **Recurso de Clase y Combate:**
   - `classSaveDc` + `classResourceName` con usos marcables (`0..classResourceMax`).
   - Armas con `attackBonus`, `damage` y `rangeAndReload` (ej. `15/45 · Recarga 2`).
   - Monedas simplificadas: **PO** (Oro), **DP** (Plata), **PC** (Cobre).
4. **Daño, PG Temporales y Descansos:**
   - El daño se descuenta primero de `tempHp` y el resto de `currentHp` (mínimo `0`).
   - Curar desde `0 PG` reinicia `deathSuccesses` y `deathFailures` a `0`.
   - Descanso corto: gastar Dados de Golpe (`dado + CON`) y recargar recursos de descanso corto. Descanso largo: PG al máximo, mitad de Dados de Golpe (mínimo 1) y todos los recursos.
5. **Corrupción (6 hitos):**
   - `1. Animales nerviosos` -> `2. Pesadillas` -> `3. Ojos oscuros` -> `4. El latido` -> `5. Susurros` -> `6. Portador`.
