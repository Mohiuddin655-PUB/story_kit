import 'story_item.dart';
import 'story_person.dart';
import 'story_reel.dart';
import 'story_remote.dart';
import 'story_view.dart';

/// A [StoryRemote] in memory, for tests and demos: [others]' stories by uid, the user's own, and what they saw.
class MemoryStoryRemote implements StoryRemote {
  /// [others]: each person's stories by uid, oldest first.
  MemoryStoryRemote({Map<String, List<StoryItem>>? others}) : others = others ?? {};

  /// Each person's stories by uid, oldest first.
  final Map<String, List<StoryItem>> others;
  final _mine = <StoryItem>[];
  final _seen = <String>{};
  final _hidden = <String>{};

  @override
  Future<List<StoryReel>> reels(List<StoryPerson> people, {bool safeOnly = false}) async => [
    for (final person in people)
      if (others[person.uid]?.where((item) => !safeOnly || !item.sensitive).toList() case final items?
          when items.isNotEmpty)
        StoryReel(id: person.id, uid: person.uid, name: person.name, avatar: person.avatar, items: items),
  ];

  @override
  Future<Set<String>> seen() async => {..._seen};

  @override
  Future<void> markSeen(String id) async => _seen.add(id);

  @override
  Future<List<StoryItem>> mine() async => [..._mine];

  @override
  Future<bool> post(StoryItem item) async {
    _mine.add(item);
    return true;
  }

  @override
  Future<List<StoryView>> viewers(String id) async => const [];

  @override
  Future<bool> delete(String id) async {
    _mine.removeWhere((item) => item.id == id);
    return true;
  }

  @override
  Future<bool> react(String reelId, String itemId, String emoji) async => true;

  @override
  Future<bool> reply(String reelId, String itemId, String text) async => true;

  @override
  Future<Set<String>> hiddenFrom() async => {..._hidden};

  @override
  Future<bool> hideFrom(String uid, bool hidden) async {
    hidden ? _hidden.add(uid) : _hidden.remove(uid);
    return true;
  }
}
