import 'story_item.dart';
import 'story_pick.dart';
import 'story_reel.dart';
import 'story_verdict.dart';

/// The app's check of everything the user sends with stories, before it goes: a new photo or video story, and a reply's
/// words. Each check may throw: the kit tells [StoryConfig.onError] and sends nothing ([StoryOutcome.failed]), so
/// nothing goes unchecked. This one allows everything; an app extends it and overrides what it checks.
class StoryFilterDelegate {
  /// Allows everything.
  const StoryFilterDelegate();

  /// A new photo story ([pick], on the phone).
  Future<StoryVerdict> photo(StoryPick pick) async => StoryVerdict.allow;

  /// A new video story ([pick], on the phone).
  Future<StoryVerdict> video(StoryPick pick) async => StoryVerdict.allow;

  /// [text] replied to [item] of [reel] (whose owner gets it).
  Future<StoryVerdict> text(String text, StoryReel reel, StoryItem item) async => StoryVerdict.allow;
}
