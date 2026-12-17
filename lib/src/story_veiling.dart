import 'package:flutter/foundation.dart';

import 'stories.dart';
import 'story_item.dart';
import 'story_part.dart';
import 'story_reel.dart';

/// A viewer's sensitive stories: blurred under a warning until the user asks to see one and confirms.
mixin StoryVeiling on ChangeNotifier {
  /// Everyone shown.
  List<StoryReel> get reels;

  /// The bar shown.
  StoryPart get currentPart;

  /// The person shown's reel.
  StoryReel get current;

  bool _asking = false;

  /// Whether the user is asked to confirm seeing a sensitive story; it waits meanwhile.
  bool get asking => _asking;

  /// [item] of [reel] shows blurred under its warning: sensitive, someone else's, and not chosen to be seen yet.
  bool veiled(int reel, StoryItem item) {
    if (!item.sensitive) return false;
    if (reels[reel].mine) return false;
    return !Stories.i.revealed(item);
  }

  /// See story on the warning: asked first.
  void askReveal() => _ask(true);

  /// The question dismissed.
  void cancelReveal() => _ask(false);

  /// Confirmed: the current story shows as it is, and plays.
  void reveal() {
    Stories.i.reveal(currentPart.item);
    _ask(false);
  }

  void _ask(bool asking) {
    if (asking == _asking) return;
    _asking = asking;
    notifyListeners();
  }
}
