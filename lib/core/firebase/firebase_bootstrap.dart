import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../firebase_options.dart';

/// Estado global de inicialización de Firebase.
/// Si aún no se ha ejecutado `flutterfire configure`, la app funciona en modo local.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool isReady = false;
  static String? initError;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
      );
      isReady = true;
      initError = null;
    } catch (e) {
      isReady = false;
      initError = e.toString();
      debugPrint(
        'Firebase no configurado todavía ($e). Usando modo local/demo.',
      );
    }
  }
}
