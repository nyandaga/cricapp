import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'data/local/data_storage.dart';
import 'providers/repository_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationDocumentsDirectory();
  final storage = await FileStorage.open(File('${dir.path}/cricnation.json'));
  runApp(ProviderScope(
    overrides: [dataStorageProvider.overrideWithValue(storage)],
    child: const CricNationApp(),
  ));
}
