import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/image_provider.dart';

/// A round picture from a file, or [fallback] if there is none.
class RoundPicture extends StatelessWidget {
  const RoundPicture({
    super.key,
    required this.path,
    required this.fallback,
    this.radius = 32,
  });

  final String? path;
  final String fallback;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final letter = ColoredBox(
      color: Colors.white,
      child: Center(
        child: Text(fallback.isEmpty ? '?' : fallback.characters.first,
            style: TextStyle(fontSize: radius * 0.9, color: Colors.black87)),
      ),
    );
    return ClipOval(
      child: SizedBox.square(
        dimension: radius * 2,
        child: path == null
            ? letter
            : Image.file(File(path!),
                fit: BoxFit.cover, errorBuilder: (_, _, _) => letter),
      ),
    );
  }
}

/// Asks for gallery or camera, then returns the chosen file.
Future<String?> choosePicture(BuildContext context, WidgetRef ref) async {
  final pick = ref.read(imagePickerProvider);
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    useRootNavigator: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            key: const Key('pick-gallery'),
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choose from gallery'),
            onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
          ),
          ListTile(
            key: const Key('pick-camera'),
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Take a photo'),
            onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
          ),
        ],
      ),
    ),
  );
  return source == null ? null : pick(source);
}
