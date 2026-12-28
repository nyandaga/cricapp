import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/colours.dart';

/// Lets the user pick a picture; null if they cancel or it fails. Overridden in
/// tests.
final imagePickerProvider =
    Provider<Future<String?> Function(ImageSource)>((ref) => (source) async {
          try {
            final file = await ImagePicker()
                .pickImage(source: source, maxWidth: 800, imageQuality: 85);
            if (file == null) return null;
            // The picker's copy is in a cache the system may empty.
            final dir = await getApplicationDocumentsDirectory();
            final kept = '${dir.path}/pictures-'
                '${DateTime.now().microsecondsSinceEpoch}-${file.name}';
            await File(file.path).copy(kept);
            return kept;
          } catch (_) {
            return null;
          }
        });

/// The main colour of a logo file, or null. Overridden in tests.
final logoColourProvider =
    Provider<Future<int?> Function(String)>((ref) => (path) async {
          try {
            final codec = await ui.instantiateImageCodec(
                await File(path).readAsBytes(),
                targetWidth: 64);
            final image = (await codec.getNextFrame()).image;
            final data = await image.toByteData();
            image.dispose();
            codec.dispose();
            return data == null
                ? null
                : dominantColour(data.buffer.asUint8List());
          } catch (_) {
            return null;
          }
        });
