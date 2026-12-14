import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// A photo the user picked, already decoded to bytes so it renders on the web
/// as well as on a phone. On the web `XFile.path` is a blob URL that no file
/// image widget can open, which is why the bytes travel instead of the path.
class PickedAvatar {
  const PickedAvatar({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;
}

/// Wraps image_picker so widgets never touch the plugin directly.
class AvatarPickerService {
  AvatarPickerService([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<PickedAvatar?> pickFromGallery() => _pick(ImageSource.gallery);

  Future<PickedAvatar?> pickFromCamera() => _pick(ImageSource.camera);

  Future<PickedAvatar?> _pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.front,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return null;
    return PickedAvatar(bytes: bytes, fileName: file.name);
  }
}
