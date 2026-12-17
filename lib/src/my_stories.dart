import 'dart:async';

import 'package:flutter/foundation.dart';

import 'stories.dart';
import 'story_ending.dart';
import 'story_event.dart';
import 'story_checks.dart';
import 'story_item.dart';
import 'story_measure.dart';
import 'story_outcome.dart';
import 'story_pick.dart';
import 'story_reel.dart';
import 'story_verdict.dart';
import 'story_view.dart';

/// The user's own stories: their avatar, the stories they have up, which are still being shared, who saw each, and
/// sharing a new one. A new one shows at once, marked as being shared, and goes again if it couldn't be or was refused.
class MyStories extends ChangeNotifier with StoryEnding {
  var _items = <StoryItem>[];
  final _posting = <String>{};
  final _viewers = <String, List<StoryView>>{};
  final _viewersAt = <String, DateTime>{};
  final _loadingViewers = <String>{};
  bool _on = false;

  /// Bumped by each [follow], so an answer that comes after is dropped.
  int _round = 0;

  /// Stories can be added: [Stories.follow] has started.
  bool get available => _on;

  /// The user's avatar ([StoryConfig.avatar]).
  String get avatar => _on ? Stories.config.avatar?.call() ?? '' : '';

  /// The user's live stories as a reel, oldest first; null while there are none.
  StoryReel? get reel {
    final now = DateTime.now();
    final live = _items.where((item) => item.liveAt(now)).toList();
    if (live.isEmpty) return null;
    return StoryReel(id: 'mine', uid: '', name: '', avatar: avatar, items: live, mine: true);
  }

  List<StoryItem> _live() => _items;

  /// Some of the user's stories are still being shared.
  bool get posting => _posting.isNotEmpty;

  /// Started ([on]) or stopped and forgotten, with [Stories.follow].
  void follow(bool on) {
    if (on == _on) return;
    _on = on;
    _round++;
    final changes = Stories.config.avatarChanges;
    if (on) {
      changes?.addListener(notifyListeners);
      unawaited(_load());
      return;
    }
    changes?.removeListener(notifyListeners);
    stopEnds();
    _items = [];
    _posting.clear();
    _viewers.clear();
    _viewersAt.clear();
    notifyListeners();
  }

  Future<void> _load() async {
    final round = _round;
    final config = Stories.config;
    final items = await config.guard(config.remote.mine, const <StoryItem>[], 'mine');
    if (round != _round) return;
    _items = items;
    watchEnds(_live);
    notifyListeners();
  }

  /// [pick] shared as a story ([tags]: for [StoryConfig.onEvent]): shown at once, marked as being shared, while it is
  /// sized, checked by [StoryConfig.filter] and sent; gone again unless [StoryOutcome.done].
  Future<StoryOutcome> post(StoryPick pick, {Map<String, Object> tags = const {}}) async {
    final round = _round;
    final id = 'mine_${DateTime.now().microsecondsSinceEpoch}';
    final shown = _itemOf(id, pick, DateTime.now());
    _items = [..._items, shown];
    watchEnds(_live);
    _posting.add(id);
    notifyListeners();
    final outcome = await _send(shown, pick);
    Stories.config.onEvent?.call(StoryEvent(StoryAction.post, kind: pick.kind, outcome: outcome, tags: tags));
    if (round != _round) return outcome;
    _posting.remove(id);
    if (!outcome.ok) _items = _items.where((kept) => kept.id != id).toList();
    notifyListeners();
    return outcome;
  }

  static StoryItem _itemOf(String id, StoryPick pick, DateTime at, {bool sensitive = false}) => StoryItem(
    id: id,
    kind: pick.kind,
    src: pick.src,
    postedAt: at,
    length: pick.length,
    width: pick.width,
    height: pick.height,
    sensitive: sensitive,
  );

  Future<StoryOutcome> _send(StoryItem shown, StoryPick pick) async {
    final config = Stories.config;
    final sized = await config.guard<StoryPick?>(() => StoryMeasure.sized(pick), null, 'measure');
    if (sized == null) return StoryOutcome.failed;
    final verdict = await StoryChecks.post(sized);
    if (verdict == null) return StoryOutcome.failed;
    if (verdict == StoryVerdict.block || verdict == StoryVerdict.held) return StoryOutcome.blocked;
    final item = _itemOf(shown.id, sized, shown.postedAt, sensitive: verdict == StoryVerdict.sensitive);
    _items = [for (final kept in _items) kept.id == item.id ? item : kept];
    final posted = await config.guard(() => config.remote.post(item), false, 'post');
    return posted ? StoryOutcome.done : StoryOutcome.failed;
  }

  /// Who has seen [item], the latest first; null while that is first being read. Once the last reading is older than
  /// [StoryLimits.viewersFresh] it is read again, the last one shown till then (it tells once it has been).
  List<StoryView>? viewersOf(StoryItem item) {
    final at = _viewersAt[item.id];
    final fresh = at != null && DateTime.now().difference(at) < Stories.limits.viewersFresh;
    if (!fresh) unawaited(_loadViewers(item));
    return _viewers[item.id];
  }

  Future<void> _loadViewers(StoryItem item) async {
    final started = _loadingViewers.add(item.id);
    if (!started) return;
    final round = _round;
    final config = Stories.config;
    final views = await config.guard(() => config.remote.viewers(item.id), const <StoryView>[], 'viewers');
    _loadingViewers.remove(item.id);
    if (round != _round) return;
    _viewers[item.id] = views;
    _viewersAt[item.id] = DateTime.now();
    notifyListeners();
  }

  /// [item] taken down at once; false when it couldn't be, and it is back.
  Future<bool> delete(StoryItem item) async {
    final round = _round;
    final config = Stories.config;
    final before = _items;
    _items = _items.where((kept) => kept.id != item.id).toList();
    notifyListeners();
    final deleted = await config.guard(() => config.remote.delete(item.id), false, 'delete');
    config.onEvent?.call(
      StoryEvent(StoryAction.delete, kind: item.kind, outcome: deleted ? StoryOutcome.done : StoryOutcome.failed),
    );
    if (round != _round || deleted) return deleted;
    _items = before;
    notifyListeners();
    return false;
  }
}
