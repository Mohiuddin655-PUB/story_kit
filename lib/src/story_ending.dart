import 'dart:async';

import 'package:flutter/foundation.dart';

import 'story_item.dart';

/// Tells its listeners the moment the soonest of its stories ends ([StoryItem.endsAt]), so a
/// row drops it then, as on Messenger, and not only at the next reading.
mixin StoryEnding on ChangeNotifier {
  Timer? _ending;

  /// The soonest end of [items] watched from now on, in place of any watched before; each end watches the next.
  void watchEnds(List<StoryItem> Function() items) {
    _ending?.cancel();
    final now = DateTime.now();
    final ends = [for (final item in items()) item.endsAt];
    final next = ends.where((end) => end.isAfter(now)).fold<DateTime?>(null, _sooner);
    if (next == null) return;
    // A moment past the end, so the story counts as ended when the listeners look.
    final wait = next.difference(now) + const Duration(milliseconds: 1);
    _ending = Timer(wait, () => _ended(items));
  }

  /// No end watched any more.
  void stopEnds() => _ending?.cancel();

  void _ended(List<StoryItem> Function() items) {
    notifyListeners();
    watchEnds(items);
  }

  static DateTime? _sooner(DateTime? soonest, DateTime end) {
    if (soonest == null) return end;
    return end.isBefore(soonest) ? end : soonest;
  }
}
