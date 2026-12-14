import 'package:image_picker/image_picker.dart';

/// Wraps image_picker so widgets never touch the plugin directly. Returns the
/// cross-platform XFile path, or null when the user cancels.
class AvatarPickerService {
  AvatarPickerService([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<String?> pickFromGallery() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    return file?.path;
  }

  Future<String?> pickFromCamera() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      preferredCameraDevice: CameraDevice.front,
      imageQuality: 85,
    );
    return file?.path;
  }
}
