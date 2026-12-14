import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Circular avatar with camera / gallery actions. The picked photo is rendered
/// from bytes, so it shows on phones and in the browser alike.
class AvatarPicker extends StatelessWidget {
  const AvatarPicker({
    super.key,
    required this.name,
    this.photoBytes,
    required this.onPickGallery,
    required this.onPickCamera,
  });

  final String name;
  final Uint8List? photoBytes;
  final Future<void> Function() onPickGallery;
  final Future<void> Function() onPickCamera;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoBytes != null && photoBytes!.isNotEmpty;
    return Column(
      children: [
        GestureDetector(
          onTap: onPickGallery,
          child: CircleAvatar(
            radius: 44,
            backgroundImage: hasPhoto ? MemoryImage(photoBytes!) : null,
            child: hasPhoto
                ? null
                : Text(
                    name.isEmpty ? '?' : name[0].toUpperCase(),
                    style: const TextStyle(fontSize: 28),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          hasPhoto ? 'Tap the circle to change your photo' : 'Add a profile photo',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton.icon(
              onPressed: onPickCamera,
              icon: const Icon(Icons.photo_camera_outlined, size: 18),
              label: const Text('Camera'),
            ),
            TextButton.icon(
              onPressed: onPickGallery,
              icon: const Icon(Icons.photo_library_outlined, size: 18),
              label: const Text('Gallery'),
            ),
          ],
        ),
      ],
    );
  }
}
