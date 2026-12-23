import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

abstract class ImageTextReader {
  /// Returns the text found, '' if there is none, or null if the user cancels.
  Future<String?> read({required bool fromCamera});
}

/// Reads text on the phone, so the image itself is never uploaded.
class MlKitImageTextReader implements ImageTextReader {
  final _picker = ImagePicker();

  @override
  Future<String?> read({required bool fromCamera}) async {
    final image = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
    );
    if (image == null) return null;

    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(
        InputImage.fromFilePath(image.path),
      );
      return result.text.trim();
    } finally {
      await recognizer.close();
    }
  }
}
