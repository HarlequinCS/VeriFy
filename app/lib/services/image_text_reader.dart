import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

abstract class ImageTextReader {
  /// Returns the text found, '' if there is none, or null if the user cancels.
  Future<String?> read({required bool fromCamera});

  /// Reads an image that another app shared with VeriFy.
  Future<String> readFile(String path);
}

/// Reads text on the phone, so the image itself is never uploaded.
class MlKitImageTextReader implements ImageTextReader {
  final _picker = ImagePicker();

  @override
  Future<String?> read({required bool fromCamera}) async {
    final image = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
    );
    return image == null ? null : readFile(image.path);
  }

  @override
  Future<String> readFile(String path) async {
    if (path.isEmpty) throw const FormatException('Unreadable image');
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(
        InputImage.fromFilePath(path),
      );
      return result.text.trim();
    } finally {
      await recognizer.close();
      // Both the picker and the Share menu hand over a temporary copy.
      final copy = File(path);
      if (path.contains('/cache/') && copy.existsSync()) copy.deleteSync();
    }
  }
}
