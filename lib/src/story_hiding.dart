import 'dart:async';

import 'package:flutter/foundation.dart';

import 'stories.dart';
import 'story_event.dart';
import 'story_outcome.dart';

/// Who the user's stories are hidden from ("Hide story from"), by uid: read once [Stories.follow] starts, a change shown
/// at once and taken back when the backend refuses it. The backend leaves the user's stories out for them, the ones
/// already up included.
class StoryHiding extends ChangeNotifier {
  var _hidden = <String>{};
  final _changing = <String>{};
  bool _on = false;
  bool _loaded = false;
  bool _loading = false;

  /// Bumped by each [follow], so an answer that comes after is dropped.
  int _round = 0;

  /// The list has been read.
  bool get loaded => _loaded;

  /// The list is being read; neither this nor [loaded]: it couldn't be.
  bool get loading => _loading;

  /// Everyone the user's stories are hidden from.
  Set<String> get hidden => Set.unmodifiable(_hidden);

  /// The user's stories are hidden from [uid].
  bool hides(String uid) => _hidden.contains(uid);

  /// [uid]'s change is still on its way.
  bool changing(String uid) => _changing.contains(uid);

  /// Started ([on]) or stopped and forgotten, with [Stories.follow].
  void follow(bool on) {
    if (on == _on) return;
    _on = on;
    _round++;
    _hidden = {};
    _changing.clear();
    _loaded = false;
    _loading = false;
    if (on) unawaited(_load());
    notifyListeners();
  }

  /// Read again (a list that couldn't be read, say).
  Future<void> reload() => _load();

  Future<void> _load() async {
    if (_loading) return;
    final round = _round;
    final config = Stories.config;
    _loading = true;
    notifyListeners();
    final hidden = await config.guard(config.remote.hiddenFrom, null, 'hiddenFrom');
    if (round != _round) return;
    _loading = false;
    if (hidden == null) return notifyListeners();
    // A change made meanwhile stands over what was read.
    _hidden = {...hidden.where((uid) => !_changing.contains(uid)), ..._hidden.where(_changing.contains)};
    _loaded = true;
    notifyListeners();
  }

  /// The user's stories hidden from [uid], or shown to them again: shown at once, back as it was unless done. A change
  /// to someone whose last one is still on its way is [StoryOutcome.failed] and changes nothing.
  Future<StoryOutcome> hide(String uid, bool hidden) async {
    if (!_on) return StoryOutcome.failed;
    if (_changing.contains(uid)) return StoryOutcome.failed;
    if (hides(uid) == hidden) return StoryOutcome.done;
    final round = _round;
    final config = Stories.config;
    _changing.add(uid);
    _set(uid, hidden);
    final done = await config.guard(() => config.remote.hideFrom(uid, hidden), false, 'hideFrom');
    if (round != _round) return StoryOutcome.failed;
    _changing.remove(uid);
    if (!done) _set(uid, !hidden);
    final outcome = done ? StoryOutcome.done : StoryOutcome.failed;
    config.onEvent?.call(StoryEvent(hidden ? StoryAction.hide : StoryAction.unhide, outcome: outcome));
    return outcome;
  }

  void _set(String uid, bool hidden) {
    _hidden = hidden ? {..._hidden, uid} : ({..._hidden}..remove(uid));
    notifyListeners();
  }
}
