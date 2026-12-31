---
name: control-firebase
description: >-
  Controlador de Firebase para Grimorio (proyecto grimorio-f9153): Firebase Auth
  (Email/Contraseña y Google), Cloud Firestore (users/{uid}/characters/{id}),
  despliegue de firestore.rules, persistencia offline y compatibilidad Gradle/Kotlin/NDK.
---

# Agente de Control Firebase · Grimorio

## Responsabilidades
1. **Proyecto y Configuración:**
   - Proyecto Firebase activo: `grimorio-f9153`.
   - Inicialización centralizada en `lib/core/firebase/firebase_bootstrap.dart` usando `DefaultFirebaseOptions.currentPlatform` (`lib/firebase_options.dart`), con fallback seguro a modo local si falla.
2. **Estructura de Datos y Seguridad:**
   - Todos los personajes viven estrictamente bajo `users/{userId}/characters/{characterId}`.
   - Nunca romper las reglas de `firestore.rules`:
     `allow read, write: if request.auth != null && request.auth.uid == userId;`
   - Si se modifican `firestore.rules`, desplegar con `firebase deploy --only firestore:rules --project grimorio-f9153`.
3. **Compatibilidad Android / Web:**
   - Mantener `minSdk = 24`, `ndkVersion = "27.0.12077973"` y Kotlin `2.4.0` con `compilerOptions` DSL en `android/app/build.gradle.kts`.
   - Asegurar que cualquier campo nuevo en `CharacterSheet` tenga valores por defecto seguros en `fromMap()` para retrocompatibilidad con documentos ya guardados en Firestore.
