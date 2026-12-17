import 'stories.dart';
import 'story_item.dart';
import 'story_kind.dart';
import 'story_pick.dart';
import 'story_reel.dart';
import 'story_verdict.dart';

/// [StoryConfig.filter] asked, guarded: null when its check threw (told to [StoryConfig.onError]), so the caller
/// sends nothing unchecked.
abstract final class StoryChecks {
  /// A new story [pick], by its kind.
  static Future<StoryVerdict?> post(StoryPick pick) {
    final config = Stories.config;
    final filter = config.filter;
    final check = pick.kind == StoryKind.video ? () => filter.video(pick) : () => filter.photo(pick);
    return config.guard<StoryVerdict?>(check, null, 'filter.${pick.kind.name}');
  }

  /// [text] replied to [item] of [reel].
  static Future<StoryVerdict?> reply(String text, StoryReel reel, StoryItem item) {
    final config = Stories.config;
    return config.guard<StoryVerdict?>(() => config.filter.text(text, reel, item), null, 'filter.text');
  }
}
