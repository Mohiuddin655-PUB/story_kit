import 'dart:async';

import 'package:flutter/foundation.dart';

import 'my_stories.dart';
import 'story_actions.dart';
import 'story_config.dart';
import 'story_ending.dart';
import 'story_event.dart';
import 'story_item.dart';
import 'story_hiding.dart';
import 'story_limits.dart';
import 'story_muting.dart';
import 'story_naming.dart';
import 'story_people.dart';
import 'story_person.dart';
import 'story_reel.dart';
import 'story_reels.dart';

/// The people's live stories, unseen ones first, and which the user has seen; the user's own ([mine]); and the
/// sensitive ones they chose to see; the muted last. It follows [StoryPeople]: someone new, or gone, reads the stories again, as do a
/// new version ([StoryConfig.version]), a change of [StoryConfig.safeOnly] and links about to end.
class Stories extends ChangeNotifier with StoryNaming, StoryActions, StoryEnding, StoryMuting {
  Stories._();

  /// The one instance.
  static final i = Stories._();

  static StoryConfig? _config;

  /// As [init] set it.
  static StoryConfig get config {
    final config = _config;
    if (config == null) throw StateError('Stories.init(StoryConfig) first');
    return config;
  }

  /// [StoryConfig.limits], or the defaults before [init].
  static StoryLimits get limits => _config?.limits ?? const StoryLimits();

  /// Set up as the app starts.
  static void init(StoryConfig config) => _config = config;

  /// The user's own stories.
  final mine = MyStories();

  /// Who the user's stories are hidden from.
  final hiding = StoryHiding();

  @override
  List<StoryReel> loaded = [];
  final _seen = <String>{};
  StoryPeople? _people;

  /// Who the stories were last read for, so a change that keeps the same people doesn't read them again.
  String? _loadedFor;
  int? _version;
  bool _safe = false;
  Timer? _fresh;

  @override
  bool get following => _people != null;

  /// [people]'s stories from now on (signed in, the inbox open); null stops and forgets everything (signed out).
  void follow(StoryPeople? people) {
    if (identical(people, _people)) return;
    _stop();
    _people = people;
    if (people == null) return _forget();
    final config = Stories.config;
    _version = config.version?.call();
    _safe = config.safeOnly?.call() ?? false;
    people.addListener(_peopleChanged);
    config.changes?.addListener(_versionHeard);
    config.safety?.addListener(_safetyHeard);
    listenMutes();
    mine.follow(true);
    hiding.follow(true);
    _peopleChanged();
  }

  /// [people] no longer followed, unless another took its place meanwhile.
  void unfollow(StoryPeople people) {
    if (!identical(people, _people)) return;
    follow(null);
  }

  /// Everyone's live stories, those with one not seen yet first, the muted last, else in the people's order.
  List<StoryReel> get reels {
    final now = DateTime.now();
    final live = [
      for (final reel in loaded)
        if (reel.items.any((item) => item.liveAt(now))) reel,
    ];
    return ordered(live);
  }

  /// The user's own reel, if any, then [reels]: what a viewer opened on them shows.
  List<StoryReel> get all => [?mine.reel, ...reels];

  /// The live story [id], with the reel it is in; null when it isn't live or wasn't read.
  ({StoryReel reel, StoryItem item})? find(String id) {
    final now = DateTime.now();
    for (final reel in all) {
      for (final item in reel.items) {
        if (item.id == id && item.liveAt(now)) return (reel: reel, item: item);
      }
    }
    return null;
  }

  /// Seen by the user.
  bool isSeen(StoryItem item) => _seen.contains(item.id);

  @override
  bool seenAll(StoryReel reel) => reel.items.every(isSeen);

  /// [item] on the screen: seen from now on.
  void markSeen(StoryItem item) {
    final added = _seen.add(item.id);
    if (!added) return;
    final config = Stories.config;
    config.onEvent?.call(StoryEvent(StoryAction.view, kind: item.kind));
    unawaited(config.guard(() => config.remote.markSeen(item.id), null, 'markSeen'));
    notifyListeners();
  }

  /// Everything read again, the same people included.
  void reload() {
    _loadedFor = null;
    _peopleChanged();
  }

  @override
  List<StoryPerson> get everyone => _people?.people ?? const [];

  @override
  Future<void> nameOf(String uid) async => _people?.name(uid);

  void _peopleChanged() {
    final now = everyone;
    final key = now.map((p) => p.id).join(',');
    if (key == _loadedFor) return rename(now);
    _loadedFor = key;
    unawaited(_load(now, key));
  }

  Future<void> _load(List<StoryPerson> asked, String key) async {
    final config = Stories.config;
    final safe = _safe;
    final reels = await config.guard(() => config.remote.reels(asked, safeOnly: safe), const <StoryReel>[], 'reels');
    final seen = await config.guard(config.remote.seen, const <String>{}, 'seen');
    // Stopped, or a later reading started meanwhile: that one shows.
    if (key != _loadedFor || !following) return;
    _fresh?.cancel();
    final linksFresh = config.limits.linksFresh;
    if (linksFresh != null) _fresh = Timer(linksFresh, reload);
    loaded = safe ? storyReelsSafe(reels) : reels;
    watchEnds(_items);
    _seen.addAll(seen);
    notifyListeners();
    // Names that came in while the stories were read are taken too.
    final latest = everyone;
    rename(latest);
    unawaited(nameUnnamed(latest));
  }

  List<StoryItem> _items() => [for (final reel in loaded) ...reel.items];

  void _versionHeard() {
    final heard = Stories.config.version?.call();
    if (heard == null || heard == _version) return;
    final first = _version == null;
    _version = heard;
    // The first heard is the one the first reading covers.
    if (first) return;
    reload();
  }

  void _safetyHeard() {
    final safe = Stories.config.safeOnly?.call() ?? false;
    if (safe == _safe) return;
    _safe = safe;
    reload();
  }

  void _stop() {
    final people = _people;
    if (people == null) return;
    final config = Stories.config;
    people.removeListener(_peopleChanged);
    config.changes?.removeListener(_versionHeard);
    config.safety?.removeListener(_safetyHeard);
    stopMutes();
    _fresh?.cancel();
    stopEnds();
    mine.follow(false);
    hiding.follow(false);
  }

  void _forget() {
    loaded = [];
    _seen.clear();
    forgetReveals();
    _loadedFor = null;
    _version = null;
    notifyListeners();
  }
}
