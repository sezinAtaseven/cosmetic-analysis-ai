import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

Future<String?> readLabelImage(
  ImageSource source, {
  int turns = 0,
  double inset = 0,
  void Function(int)? onConfidence,
}) async {
  final image = await ImagePicker().pickImage(
    source: source,
    maxWidth: 3200,
    maxHeight: 3200,
    requestFullMetadata: false,
  );
  if (image == null) return null;
  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final result = await recognizer.processImage(
      InputImage.fromFilePath(image.path),
    );
    return result.text;
  } finally {
    await recognizer.close();
  }
}
