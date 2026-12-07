import 'dart:js_interop';

import 'package:image_picker/image_picker.dart';

@JS('readCosmeticLabel')
external JSPromise<JSString> _recognize(JSUint8Array bytes);

Future<String?> readLabelImage(ImageSource source) async {
  final image = await ImagePicker().pickImage(source: source);
  if (image == null) return null;
  if (await image.length() > 20 * 1024 * 1024) {
    throw const FormatException('The selected image exceeds 20 MB.');
  }
  final bytes = await image.readAsBytes();
  return (await _recognize(bytes.toJS).toDart).toDart;
}
