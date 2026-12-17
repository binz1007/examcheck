import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'picked_image.dart';

/// Mở hộp chọn ảnh của trình duyệt. Trên điện thoại, hộp này cho chụp ảnh mới hoặc chọn ảnh có sẵn.
/// Trả về null nếu người dùng đóng hộp mà không chọn.
Future<PickedImage?> pickImage() {
  final completer = Completer<PickedImage?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/*';

  void finish(PickedImage? image) {
    if (!completer.isCompleted) completer.complete(image);
  }

  input.addEventListener(
    'change',
    ((web.Event _) {
      final file = input.files?.item(0);
      if (file == null) {
        finish(null);
        return;
      }
      file.arrayBuffer().toDart.then(
            (buffer) => finish(PickedImage(buffer.toDart.asUint8List(), file.type, file.name)),
            onError: (_) => finish(null),
          );
    }).toJS,
  );
  input.addEventListener('cancel', ((web.Event _) => finish(null)).toJS);
  input.click();
  return completer.future;
}
