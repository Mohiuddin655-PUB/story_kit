import 'story_person.dart';
import 'story_reel.dart';

/// [reel] under [person]'s name and avatar; [reel] itself when nothing changed, so a caller can tell.
StoryReel storyReelNamed(StoryReel reel, StoryPerson? person) {
  if (person == null) return reel;
  if (person.name == reel.name && person.avatar == reel.avatar) return reel;
  return reel.copyWith(name: person.name, avatar: person.avatar);
}

/// [reels] without a sensitive story, for a user who wants only safe ones; a person left with none goes.
List<StoryReel> storyReelsSafe(List<StoryReel> reels) => [
  for (final reel in reels)
    if (reel.items.any((item) => !item.sensitive))
      reel.items.every((item) => !item.sensitive)
          ? reel
          : reel.copyWith(items: [...reel.items.where((item) => !item.sensitive)]),
];

/// [reels] without the stories [fresh] no longer has (deleted by their owner, or run out), in the same order; a person
/// left with none goes too. Null when nothing went, so a viewer stays as it is.
List<StoryReel>? storyReelsLeft(List<StoryReel> reels, List<StoryReel> fresh) {
  final kept = {
    for (final reel in fresh) reel.id: {for (final item in reel.items) item.id},
  };
  var changed = false;
  final left = <StoryReel>[];
  for (final reel in reels) {
    final ids = kept[reel.id] ?? const <String>{};
    final items = [
      for (final item in reel.items)
        if (ids.contains(item.id)) item,
    ];
    final whole = items.length == reel.items.length;
    if (!whole) changed = true;
    if (items.isEmpty) continue;
    left.add(whole ? reel : reel.copyWith(items: items));
  }
  return changed ? left : null;
}
