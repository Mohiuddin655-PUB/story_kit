import 'package:flutter/foundation.dart';

import 'stories.dart';
import 'story_event.dart';
import 'story_item.dart';
import 'story_reel.dart';

/// What the user does to someone's story: a reaction, a reply, and seeing a sensitive one.
mixin StoryActions on ChangeNotifier {
  final _revealed = <String>{};

  /// The sensitive [item] chosen to be seen, while the app runs.
  bool revealed(StoryItem item) => _revealed.contains(item.id);

  /// [item] chosen to be seen: shown as it is from now on.
  void reveal(StoryItem item) {
    final added = _revealed.add(item.id);
    if (!added) return;
    Stories.config.onEvent?.call(StoryEvent(StoryAction.reveal, kind: item.kind));
  }

  /// The reveals forgotten (signed out).
  void forgetReveals() => _revealed.clear();

  /// [emoji] sent to whoever posted [item] of [reel]; false when it couldn't be.
  Future<bool> react(StoryReel reel, StoryItem item, String emoji) async {
    final config = Stories.config;
    final sent = await config.guard(() => config.remote.react(reel.id, item.id, emoji), false, 'react');
    config.onEvent?.call(StoryEvent(StoryAction.react, kind: item.kind, done: sent, emoji: emoji));
    return sent;
  }

  /// [text] sent as a reply to whoever posted [item] of [reel]; false when it couldn't be.
  Future<bool> reply(StoryReel reel, StoryItem item, String text) async {
    final config = Stories.config;
    final sent = await config.guard(() => config.remote.reply(reel.id, item.id, text), false, 'reply');
    config.onEvent?.call(StoryEvent(StoryAction.reply, kind: item.kind, done: sent));
    return sent;
  }
}
