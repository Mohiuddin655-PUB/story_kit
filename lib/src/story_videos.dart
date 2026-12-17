import 'dart:async';
import 'dart:io' show Directory, File, FileSystemEntity;

import 'stories.dart';
import 'story_item.dart';

/// Video stories kept on the phone ([StoryConfig.videoFolder]), fetched before they are shown, so one plays at once
/// from there instead of waiting on the network. Each is fetched once, however many ask; the oldest kept go past
/// [StoryLimits.keptVideos].
abstract final class StoryVideos {
  /// Each kept video's ending.
  static const extension = '.mp4';

  /// A fetch's ending until it is whole.
  static const partial = '.part';

  static Future<Directory>? _folder;
  static final _fetching = <String, Future<void>>{};

  /// The phone's copy of [item], or null when it isn't kept yet.
  static Future<File?> kept(StoryItem item) async {
    final file = await _fileOf(item.id);
    if (file == null) return null;
    final there = await file.exists();
    return there ? file : null;
  }

  /// [item] fetched to the phone, unless it is there or on its way; a web link only. Never throws: one that can't be
  /// fetched plays from the network.
  static Future<void> fetch(StoryItem item) {
    if (!item.video) return Future.value();
    if (!item.src.startsWith('http')) return Future.value();
    final going = _fetching[item.id];
    if (going != null) return going;
    final fetch = _fetch(item).catchError((Object _) {}).whenComplete(() => _fetching.remove(item.id));
    _fetching[item.id] = fetch;
    return fetch;
  }

  static Future<void> _fetch(StoryItem item) async {
    final download = Stories.config.download;
    final file = await _fileOf(item.id);
    if (download == null || file == null) return;
    if (await file.exists()) return;
    // Written aside and moved in whole, so a half fetch is never played.
    final part = File('${file.path}$partial');
    try {
      final uri = Uri.parse(item.src);
      await download(uri, part);
      await part.rename(file.path);
    } on Object {
      if (await part.exists()) await part.delete();
      rethrow;
    }
    await _trim(file.parent);
  }

  static Future<void> _trim(Directory folder) async {
    final kept = Stories.limits.keptVideos;
    final files = await folder.list().where(_whole).cast<File>().toList();
    if (files.length <= kept) return;
    final aged = <(File, DateTime)>[];
    for (final file in files) {
      final changed = await file.lastModified();
      aged.add((file, changed));
    }
    aged.sort((a, b) => a.$2.compareTo(b.$2));
    for (final (file, _) in aged.take(aged.length - kept)) {
      await file.delete();
    }
  }

  static bool _whole(FileSystemEntity entity) => entity is File && entity.path.endsWith(extension);

  static Future<File?> _fileOf(String id) async {
    final made = Stories.config.videoFolder;
    if (made == null) return null;
    final folder = await _folderOf(made);
    return File('${folder.path}/$id$extension');
  }

  /// Made once; one that failed is made again on the next ask.
  static Future<Directory> _folderOf(Future<Directory> Function() made) async {
    final kept = _folder;
    if (kept != null) return kept;
    final making = made();
    _folder = making;
    try {
      return await making;
    } on Object {
      _folder = null;
      rethrow;
    }
  }
}
