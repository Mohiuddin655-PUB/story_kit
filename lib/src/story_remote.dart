import 'story_item.dart';
import 'story_person.dart';
import 'story_reel.dart';
import 'story_view.dart';

/// The app's backend for stories. Each call may throw: [Stories] catches it, tells [StoryConfig.onError], and goes on
/// as if nothing came (no stories, nothing posted).
abstract interface class StoryRemote {
  /// The live stories of [people], each person's oldest first, under their [StoryPerson.id]; people with none are left
  /// out. [safeOnly]: without sensitive ones.
  Future<List<StoryReel>> reels(List<StoryPerson> people, {bool safeOnly = false});

  /// The ids of the stories the user has seen.
  Future<Set<String>> seen();

  /// [id] seen by the user.
  Future<void> markSeen(String id);

  /// The user's own stories, live or not.
  Future<List<StoryItem>> mine();

  /// [item] shared as the user's story; false when it couldn't be.
  Future<bool> post(StoryItem item);

  /// Who has seen the user's story [id], the latest first.
  Future<List<StoryView>> viewers(String id);

  /// The user's story [id] taken down for everyone; false when it couldn't be.
  Future<bool> delete(String id);

  /// [emoji] sent to whoever posted story [itemId] of [reelId]; false when it couldn't be.
  Future<bool> react(String reelId, String itemId, String emoji);

  /// The uids the user's stories are hidden from.
  Future<Set<String>> hiddenFrom();

  /// The user's stories hidden from [uid], or shown to them again ([hidden] false); false when it couldn't be.
  Future<bool> hideFrom(String uid, bool hidden);

  /// [text] sent as a reply to whoever posted story [itemId] of [reelId]; false when it couldn't be.
  Future<bool> reply(String reelId, String itemId, String text);
}
