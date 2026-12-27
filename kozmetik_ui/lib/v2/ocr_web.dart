import 'dart:convert';
import 'dart:js_interop';

import 'package:image_picker/image_picker.dart';

@JS('readCosmeticLabel')
external JSPromise<JSString> _recognize(
  JSUint8Array bytes,
  JSNumber turns,
  JSNumber inset,
);

Future<String?> readLabelImage(
  ImageSource source, {
  int turns = 0,
  double inset = 0,
  void Function(int)? onConfidence,
}) async {
  final image = await ImagePicker().pickImage(source: source);
  if (image == null) return null;
  if (await image.length() > 20 * 1024 * 1024) {
    throw const FormatException('The selected image exceeds 20 MB.');
  }
  final bytes = await image.readAsBytes();
  final result =
      jsonDecode(
            (await _recognize(
              bytes.toJS,
              turns.toJS,
              inset.toJS,
            ).toDart).toDart,
          )
          as Map<String, dynamic>;
  if (result['confidence'] case final num value) {
    onConfidence?.call(value.round());
  }
  return result['text'] as String;
}
