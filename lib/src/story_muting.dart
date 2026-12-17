import 'package:flutter/foundation.dart';

import 'stories.dart';
import 'story_reel.dart';

/// The people the user muted ([StoryConfig.muted]): their stories stay, after everyone else's, and a viewer doesn't
/// run on into them from someone else's.
mixin StoryMuting on ChangeNotifier {
  /// [reel]'s person is muted; the user's own never is.
  bool isMuted(StoryReel reel) {
    if (reel.mine) return false;
    final muted = Stories.config.muted;
    if (muted == null) return false;
    return muted(reel.uid);
  }

  /// Every one of [reel]'s stories seen.
  bool seenAll(StoryReel reel);

  /// [live] with those not all seen first, then the seen, then the muted, each in their order.
  List<StoryReel> ordered(List<StoryReel> live) {
    final heard = live.where((reel) => !isMuted(reel));
    return [...heard.where((reel) => !seenAll(reel)), ...heard.where(seenAll), ...live.where(isMuted)];
  }

  /// Muting heard from now on ([StoryConfig.mutedChanges]).
  void listenMutes() => Stories.config.mutedChanges?.addListener(notifyListeners);

  /// Muting no longer heard.
  void stopMutes() => Stories.config.mutedChanges?.removeListener(notifyListeners);
}
