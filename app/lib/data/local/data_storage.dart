import 'dart:io';

import 'package:flutter/foundation.dart';

/// Where the app's data is kept between runs.
abstract class DataStorage {
  /// What was saved last, or null.
  String? get saved;
  Future<void> save(String data);
  Future<void> clear();
}

class FileStorage implements DataStorage {
  FileStorage._(this._file, this.saved);

  static Future<FileStorage> open(File file) async => FileStorage._(
      file, await file.exists() ? await file.readAsString() : null);

  final File _file;

  @override
  String? saved;

  /// Writes happen one after another, so an older one cannot land last.
  Future<void> _queue = Future.value();

  Future<void> _then(Future<void> Function() action) =>
      _queue = _queue.then((_) => action()).catchError((Object e) {
        debugPrint('Data could not be saved: $e');
      });

  @override
  Future<void> save(String data) {
    saved = data;
    return _then(() async {
      // Write aside and rename, so a crash cannot leave half a file.
      final tmp = File('${_file.path}.tmp');
      await tmp.writeAsString(data, flush: true);
      await tmp.rename(_file.path);
    });
  }

  @override
  Future<void> clear() {
    saved = null;
    return _then(() async {
      if (await _file.exists()) await _file.delete();
    });
  }
}
