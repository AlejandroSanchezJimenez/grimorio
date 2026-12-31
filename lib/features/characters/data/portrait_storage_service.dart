import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/firebase/firebase_bootstrap.dart';

class PortraitStorageService {
  PortraitStorageService._();

  static final _picker = ImagePicker();

  /// Selecciona una imagen o GIF de la galería/archivo y la sube a Firebase Storage.
  /// Devuelve la URL pública de descarga o null si se canceló.
  static Future<String?> pickAndUploadPortrait({
    required String userId,
    required String characterId,
  }) async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return null;

    if (!FirebaseBootstrap.isReady || userId.startsWith('local-')) {
      throw StateError(
        'Para subir archivos necesitas tener Firebase Storage activado en el proyecto.',
      );
    }

    final bytes = await file.readAsBytes();
    final lowerName = file.name.toLowerCase();
    final mime = (file.mimeType ?? '').toLowerCase();

    // Detectar GIF por cabecera binaria ('GIF'), mimeType o extensión.
    final isGifHeader = bytes.length >= 3 &&
        bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46;
    final isPngHeader = bytes.length >= 4 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47;

    final isGif = isGifHeader || mime == 'image/gif' || lowerName.endsWith('.gif');
    final isPng = isPngHeader || mime == 'image/png' || lowerName.endsWith('.png');

    final ext = isGif ? 'gif' : (isPng ? 'png' : 'jpg');
    final contentType =
        isGif ? 'image/gif' : (isPng ? 'image/png' : 'image/jpeg');

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ref = FirebaseStorage.instance
        .ref()
        .child('users/$userId/portraits/${characterId}_$timestamp.$ext');

    await ref.putData(
      bytes,
      SettableMetadata(contentType: contentType),
    );
    return ref.getDownloadURL();
  }
}
