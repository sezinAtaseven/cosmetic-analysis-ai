/// Google ML Kit OCR entegrasyonu.
/// Kamera görüntüsünden metin tanıma.

import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  static final TextRecognizer _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  /// Dosya yolundan görüntüyü oku ve metin tanı.
  static Future<String> recognizeTextFromFile(String filePath) async {
    final inputImage = InputImage.fromFilePath(filePath);
    final recognizedText = await _textRecognizer.processImage(inputImage);
    return recognizedText.text;
  }

  /// File nesnesinden metin tanı.
  static Future<String> recognizeTextFromImage(File imageFile) async {
    return recognizeTextFromFile(imageFile.path);
  }

  /// Kaynakları serbest bırak.
  static void dispose() {
    _textRecognizer.close();
  }
}
