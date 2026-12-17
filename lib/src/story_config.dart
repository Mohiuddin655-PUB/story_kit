import 'dart:io' show Directory, File;

import 'package:flutter/foundation.dart';

import 'story_event.dart';
import 'story_filter_delegate.dart';
import 'story_limits.dart';
import 'story_remote.dart';

/// How [Stories] works: its backend, what tells it to read again, the user's own avatar, and where its events and
/// errors go.
class StoryConfig {
  /// See each field.
  const StoryConfig({
    required this.remote,
    this.limits = const StoryLimits(),
    this.filter = const StoryFilterDelegate(),
    this.changes,
    this.version,
    this.safety,
    this.safeOnly,
    this.muted,
    this.mutedChanges,
    this.avatar,
    this.avatarChanges,
    this.videoFolder,
    this.download,
    this.onEvent,
    this.onError,
  });

  /// Where stories are read and written.
  final StoryRemote remote;

  /// How long stories last and show, and how much is kept.
  final StoryLimits limits;

  /// What checks a new story and a reply before it goes; the default allows everything.
  final StoryFilterDelegate filter;

  /// Told when [version] may have moved; a new [version] (someone posted or deleted a story) reads the stories again.
  final Listenable? changes;

  /// The people's stories' version, as the backend raises it; null while not heard yet.
  final int? Function()? version;

  /// Told when [safeOnly] may have changed; a change reads the stories again.
  final Listenable? safety;

  /// The user wants no sensitive story shown (the app's Protection, say).
  final bool Function()? safeOnly;

  /// The user muted the person [uid] ([StoryReel.uid]): their stories go last and a viewer doesn't run on into them.
  final bool Function(String uid)? muted;

  /// Told when [muted] may have changed; the order changes, nothing is read again.
  final Listenable? mutedChanges;

  /// The user's own avatar, for their own reel.
  final String Function()? avatar;

  /// Told when [avatar] changed.
  final Listenable? avatarChanges;

  /// Where videos fetched ahead are kept ([StoryVideos]); none are fetched without it or [download].
  final Future<Directory> Function()? videoFolder;

  /// [uri] written to [file], throwing when it couldn't be.
  final Future<void> Function(Uri uri, File file)? download;

  /// What the user did, for the app's analytics.
  final ValueChanged<StoryEvent>? onEvent;

  /// A backend call that failed, with where (the app's crash reports).
  final void Function(Object error, StackTrace stack, String where)? onError;

  /// [call]'s answer, or [fallback] once it threw (told to [onError]).
  Future<T> guard<T>(Future<T> Function() call, T fallback, String where) async {
    try {
      return await call();
    } on Object catch (error, stack) {
      onError?.call(error, stack, where);
      return fallback;
    }
  }
}
