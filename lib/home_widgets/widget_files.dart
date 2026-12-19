import 'dart:convert';
import 'dart:io';

import '../l10n/app_localizations.dart';
import '../lock/kana_pool.dart';
import '../lock/kana_words.dart';
import 'home_widget_kind.dart';
import 'widget_pool_file.dart';

/// A widget's pool file as read back: enough to write it again.
typedef StoredWidget = ({
  int id,
  HomeWidgetKind kind,
  Set<KanaGroup> groups,
  String? lang,
});

/// The pool files in the widgets folder. Synchronous on purpose: the files
/// are small, and writes are atomic (a temp file, then rename), so Kotlin
/// never reads half a file.
class WidgetFiles {
  WidgetFiles(this.folder);

  final String folder;

  File fileOf(int id) => File('$folder/$id.json');

  /// Writes widget [id]'s pool file for [kind] and [groups] in [l]'s language.
  void write(
    int id, {
    required HomeWidgetKind kind,
    required Iterable<KanaGroup> groups,
    required AppLocalizations l,
    required KanaWords words,
  }) => _writeAtomic(
    fileOf(id),
    widgetPoolJson(kind: kind, groups: groups, l: l, words: words),
  );

  /// Writes the pool file of a widget that is about to be pinned, and
  /// returns its path; Kotlin renames it to `<id>.json` once the widget is
  /// added. Pending files older than a day (pins never confirmed) go.
  String writePending({
    required HomeWidgetKind kind,
    required Iterable<KanaGroup> groups,
    required AppLocalizations l,
    required KanaWords words,
  }) {
    final dir = Directory('$folder/pending')..createSync(recursive: true);
    final old = DateTime.now().subtract(const Duration(days: 1));
    for (final f in dir.listSync().whereType<File>()) {
      if (f.statSync().modified.isBefore(old)) f.deleteSync();
    }
    final file = File(
      '${dir.path}/${kind.name}_${DateTime.now().microsecondsSinceEpoch}.json',
    );
    _writeAtomic(
      file,
      widgetPoolJson(kind: kind, groups: groups, l: l, words: words),
    );
    return file.path;
  }

  /// Widget [id]'s kind and groups, or null without a readable file.
  StoredWidget? read(int id) => _read(fileOf(id), id);

  /// Every widget that has a pool file.
  List<StoredWidget> list() {
    final dir = Directory(folder);
    if (!dir.existsSync()) return const [];
    return [
      for (final f in dir.listSync().whereType<File>())
        if (RegExp(r'[/\\](\d+)\.json$').firstMatch(f.path) case final m?)
          ?_read(f, int.parse(m.group(1)!)),
    ]..sort((a, b) => a.id.compareTo(b.id));
  }

  StoredWidget? _read(File file, int id) {
    try {
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final kind = HomeWidgetKind.byName(json['kind'] as String?);
      if (kind == null) return null;
      final groups = kind.fitGroups([
        for (final key in (json['groups'] as List?) ?? const [])
          ?groupFromKey(key as String),
      ]);
      return (
        id: id,
        kind: kind,
        groups: groups,
        lang: json['lang'] as String?,
      );
    } on Object {
      return null;
    }
  }

  void _writeAtomic(File file, Map<String, Object?> json) {
    file.parent.createSync(recursive: true);
    final tmp = File('${file.path}.tmp')..writeAsStringSync(jsonEncode(json));
    tmp.renameSync(file.path);
  }
}
