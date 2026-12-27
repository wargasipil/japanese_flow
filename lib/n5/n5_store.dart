import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Where the N5 progress JSON lives.
abstract interface class N5Store {
  /// The saved JSON, or null when nothing is saved yet.
  Future<String?> load();
  Future<void> save(String json);
}

/// One file in the app's documents folder, replaced atomically: the new
/// JSON goes to a temp file first, then is renamed over the old one, so a
/// crash mid-write never leaves half a file.
class FileN5Store implements N5Store {
  FileN5Store([this._folder]);

  static const fileName = 'n5_progress.json';

  final Future<Directory> Function()? _folder;

  Future<File> _file() async => File(
    '${(await (_folder ?? getApplicationDocumentsDirectory)()).path}'
    '/$fileName',
  );

  @override
  Future<String?> load() async {
    final file = await _file();
    return await file.exists() ? file.readAsString() : null;
  }

  @override
  Future<void> save(String json) async {
    final file = await _file();
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(json, flush: true);
    await temp.rename(file.path);
  }
}

/// Keeps the progress in memory only (web previews, tests).
class MemoryN5Store implements N5Store {
  MemoryN5Store([this.json]);

  String? json;

  @override
  Future<String?> load() async => json;

  @override
  Future<void> save(String json) async => this.json = json;
}

/// The default store: the file, but memory on the web (no documents folder).
N5Store defaultN5Store() => kIsWeb ? MemoryN5Store() : FileN5Store();
