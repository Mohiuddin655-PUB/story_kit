import 'package:flutter/foundation.dart';

import 'stories.dart';
import 'story_checks.dart';
import 'story_event.dart';
import 'story_item.dart';
import 'story_outcome.dart';
import 'story_reel.dart';
import 'story_verdict.dart';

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

  /// [emoji] sent to whoever posted [item] of [reel].
  Future<StoryOutcome> react(StoryReel reel, StoryItem item, String emoji) async {
    final config = Stories.config;
    final sent = await config.guard(() => config.remote.react(reel.id, item.id, emoji), false, 'react');
    final outcome = sent ? StoryOutcome.done : StoryOutcome.failed;
    config.onEvent?.call(StoryEvent(StoryAction.react, kind: item.kind, outcome: outcome, emoji: emoji));
    return outcome;
  }

  /// [text] sent as a reply to whoever posted [item] of [reel], once [StoryConfig.filter] has checked it.
  Future<StoryOutcome> reply(StoryReel reel, StoryItem item, String text) async {
    final config = Stories.config;
    final outcome = await _reply(reel, item, text);
    config.onEvent?.call(StoryEvent(StoryAction.reply, kind: item.kind, outcome: outcome));
    return outcome;
  }

  Future<StoryOutcome> _reply(StoryReel reel, StoryItem item, String text) async {
    final config = Stories.config;
    final verdict = await StoryChecks.reply(text, reel, item);
    if (verdict == null) return StoryOutcome.failed;
    if (verdict == StoryVerdict.block) return StoryOutcome.blocked;
    if (verdict == StoryVerdict.held) return StoryOutcome.held;
    final sent = await config.guard(() => config.remote.reply(reel.id, item.id, text), false, 'reply');
    return sent ? StoryOutcome.done : StoryOutcome.failed;
  }
}
