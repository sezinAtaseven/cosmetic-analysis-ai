import 'package:image_picker/image_picker.dart';

Future<String?> readLabelImage(
  ImageSource source, {
  int turns = 0,
  double inset = 0,
  void Function(int)? onConfidence,
}) => Future.error(UnsupportedError('Mobile OCR only'));
