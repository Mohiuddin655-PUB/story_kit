import 'package:flutter/foundation.dart';

import 'stories.dart';
import 'story_item.dart';
import 'story_part.dart';
import 'story_reel.dart';
import 'story_reels.dart';
import 'story_veiling.dart';

/// Where the stories viewer is: whose stories ([reel]) and which bar of theirs ([part]), held or not, and done once the
/// last one has played or it was closed. Each person's stories start at the first one not seen yet, and a person swiped
/// away from and back to picks up where they were left. A story deleted while the viewer is open ([source] changed,
/// [fresh] without it) leaves it at once. It doesn't run on into a muted person's stories ([isMuted]) unless it
/// started on one. Left out, [isSeen], [onSeen], [isMuted], [source] and [fresh] are [Stories.i]'s.
class StoryViewerController extends ChangeNotifier with StoryVeiling {
  /// [start]: the person shown first.
  StoryViewerController({
    required this._reels,
    required int start,
    bool Function(StoryItem)? isSeen,
    ValueChanged<StoryItem>? onSeen,
    bool Function(StoryReel)? isMuted,
    Listenable? source,
    List<StoryReel> Function()? fresh,
  }) : _reel = start,
       isSeen = isSeen ?? Stories.i.isSeen,
       onSeen = onSeen ?? Stories.i.markSeen,
       isMuted = isMuted ?? Stories.i.isMuted,
       _source = source ?? Listenable.merge([Stories.i, Stories.i.mine]),
       _fresh = fresh ?? (() => Stories.i.all) {
    _part = _firstUnseen(start);
    _fromMuted = this.isMuted(_reels[start]);
    _source.addListener(_sourceChanged);
  }

  List<StoryReel> _reels;

  /// Everyone shown, as left after deletions.
  @override
  List<StoryReel> get reels => _reels;
  final Listenable _source;
  final List<StoryReel> Function() _fresh;

  /// Goes up each time stories went from [reels], so the people's pages are laid out again.
  int get pruned => _pruned;
  int _pruned = 0;

  /// Seen by the user.
  final bool Function(StoryItem) isSeen;

  /// A story shown: it is seen.
  final ValueChanged<StoryItem> onSeen;

  /// The person is muted.
  final bool Function(StoryReel) isMuted;

  /// Opened on a muted person: it runs on through the muted too.
  late final bool _fromMuted;

  int _reel;
  int _part = 0;
  final _left = <int, int>{};
  bool _held = false;
  bool _done = false;

  /// Goes up each time a bar starts, the same one again included, so the playing starts again.
  int _shown = 0;

  /// The person shown.
  int get reel => _reel;

  /// Their bar shown.
  int get part => _part;

  /// Waiting, a finger held down.
  bool get held => _held;

  /// Played to the end, or closed.
  bool get done => _done;

  /// See [_shown].
  int get shown => _shown;

  /// The person shown's reel.
  @override
  StoryReel get current => reels[_reel];

  /// The bar shown.
  @override
  StoryPart get currentPart => current.parts[_part];

  /// The bar [reel] shows: the one playing for the current person, else where they were left or would start.
  int partOf(int reel) => reel == _reel ? _part : _left[reel] ?? _firstUnseen(reel);

  int _firstUnseen(int reel) {
    final parts = reels[reel].parts;
    final first = parts.indexWhere((part) => !isSeen(part.item));
    return first < 0 ? 0 : first;
  }

  /// The current bar is on the screen.
  void started() => onSeen(currentPart.item);

  /// The next bar, the next person's stories after the last one, or done after everyone's.
  void next() {
    if (_part < current.parts.length - 1) return _show(_reel, _part + 1);
    if (_runsOnTo(_reel + 1)) return _showReel(_reel + 1);
    _done = true;
    notifyListeners();
  }

  /// [reel] is there and may come next by itself: not muted, unless the viewer started on a muted one.
  bool _runsOnTo(int reel) {
    if (reel >= reels.length) return false;
    return _fromMuted || !isMuted(reels[reel]);
  }

  /// The bar before, the person before's stories from their start, or the first bar again.
  void previous() {
    if (_part > 0) return _show(_reel, _part - 1);
    if (_reel > 0) return _show(_reel - 1, 0);
    _show(_reel, 0);
  }

  /// [reel]'s stories, as a swipe brought them.
  void toReel(int reel) {
    if (reel == _reel) return;
    _showReel(reel);
  }

  void _showReel(int reel) => _show(reel, partOf(reel));

  void _show(int reel, int part) {
    _left[_reel] = _part;
    _reel = reel;
    _part = part;
    _shown++;
    notifyListeners();
  }

  /// A finger held down (or a swipe going on): the story waits.
  void hold(bool held) {
    if (held == _held) return;
    _held = held;
    notifyListeners();
  }

  void _sourceChanged() {
    final fresh = _fresh();
    final left = storyReelsLeft(_reels, fresh);
    if (left == null) return;
    _prune(left);
  }

  /// [left] in place of [reels]: the bar shown stays if it is still there; gone, the next of the person's still there
  /// shows (the user's own: else the one before), else the next person's, else the viewer is done.
  void _prune(List<StoryReel> left) {
    final old = _reels;
    final shown = currentPart;
    final later = current.parts.skip(_part + 1).toList();
    final nextPeople = old.skip(_reel + 1).map((reel) => reel.id).toList();
    final at = left.indexWhere((reel) => reel.id == current.id);
    _reels = left;
    _left.clear();
    _pruned++;
    final parts = at < 0 ? const <StoryPart>[] : left[at].parts;
    int placeOf(StoryPart part) => parts.indexWhere((p) => p.item.id == part.item.id && p.start == part.start);
    final same = placeOf(shown);
    if (same >= 0) {
      _reel = at;
      _part = same;
      return notifyListeners();
    }
    final next = later.map(placeOf).where((i) => i >= 0);
    if (next.isNotEmpty) return _place(at, next.first);
    // The user's own last one gone, earlier ones left: the one before it shows.
    if (parts.isNotEmpty && left[at].mine) return _place(at, parts.length - 1);
    final person = nextPeople
        .map((id) => left.indexWhere((reel) => reel.id == id))
        .where((i) => i >= 0 && _runsOnTo(i));
    if (person.isEmpty) return close();
    final first = _firstUnseen(person.first);
    _place(person.first, first);
  }

  /// [reel]'s bar [part] starts, nothing kept of where the stories were before they went.
  void _place(int reel, int part) {
    _reel = reel;
    _part = part;
    _shown++;
    notifyListeners();
  }

  @override
  void dispose() {
    _source.removeListener(_sourceChanged);
    super.dispose();
  }

  /// Done, whatever is left.
  void close() {
    _done = true;
    notifyListeners();
  }
}
