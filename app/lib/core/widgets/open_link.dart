import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/link_provider.dart';

/// Opens [uri] in another app. If that fails, copies [fallbackText] and says so.
Future<void> openLink(
  BuildContext context,
  WidgetRef ref,
  Uri uri, {
  required String fallbackText,
  String failure = 'Could not open the app. Copied to clipboard instead.',
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final opened = await ref.read(linkOpenerProvider)(uri);
  if (opened) return;
  await Clipboard.setData(ClipboardData(text: fallbackText));
  messenger.showSnackBar(SnackBar(content: Text(failure)));
}
