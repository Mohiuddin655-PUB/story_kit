import 'package:flutter/foundation.dart';

import 'story_person.dart';
import 'story_reel.dart';
import 'story_reels.dart';

/// The reels' names and avatars as the people show now: filled in when they come after the stories, without reading
/// the stories again.
mixin StoryNaming on ChangeNotifier {
  /// The reels as last read.
  List<StoryReel> get loaded;
  set loaded(List<StoryReel> reels);

  /// The people now.
  List<StoryPerson> get everyone;

  /// Someone read, so [everyone] has their name.
  Future<void> nameOf(String uid);

  /// Still following the people it read for.
  bool get following;

  /// A story's owner with no name yet: read once, then the reels take their name and avatar.
  Future<void> nameUnnamed(List<StoryPerson> people) async {
    final withStories = {for (final reel in loaded) reel.id};
    final loads = [
      for (final person in people)
        if (person.name.isEmpty && withStories.contains(person.id)) nameOf(person.uid),
    ];
    if (loads.isEmpty) return;
    await Future.wait(loads);
    if (!following) return;
    rename(everyone);
  }

  /// A name or avatar changed after the stories were read: the reels take it.
  void rename(List<StoryPerson> people) {
    final byId = {for (final person in people) person.id: person};
    final renamed = [for (final reel in loaded) storyReelNamed(reel, byId[reel.id])];
    final changed = renamed.indexed.any((e) => !identical(e.$2, loaded[e.$1]));
    if (!changed) return;
    loaded = renamed;
    notifyListeners();
  }
}
