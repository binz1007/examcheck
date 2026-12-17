import 'dart:typed_data';

/// Ảnh người dùng vừa chọn: nội dung, loại ảnh (image/jpeg...) và tên tệp.
class PickedImage {
  final Uint8List bytes;
  final String mimeType;
  final String name;

  const PickedImage(this.bytes, this.mimeType, this.name);
}
