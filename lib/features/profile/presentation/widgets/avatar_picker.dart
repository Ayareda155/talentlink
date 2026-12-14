import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// Circular avatar with camera / gallery actions. Falls back to initials when
/// no photo is stored yet or the platform cannot show a local file path.
class AvatarPicker extends StatelessWidget {
  const AvatarPicker({
    super.key,
    required this.name,
    this.photoPath,
    required this.onPickGallery,
    required this.onPickCamera,
  });

  final String name;
  final String? photoPath;
  final Future<void> Function() onPickGallery;
  final Future<void> Function() onPickCamera;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoPath != null && photoPath!.isNotEmpty && !kIsWeb;
    return Column(
      children: [
        GestureDetector(
          onTap: onPickGallery,
          child: CircleAvatar(
            radius: 44,
            backgroundImage: hasPhoto ? FileImage(File(photoPath!)) : null,
            child: hasPhoto ? null : Text(name.isEmpty ? '?' : name[0].toUpperCase()),
          ),
        ),
        const SizedBox(height: 8),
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
