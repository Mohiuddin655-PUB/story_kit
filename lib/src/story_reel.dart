import 'story_item.dart';
import 'story_part.dart';
import 'story_parts.dart';

/// One person's live stories, oldest first, under their name and avatar.
class StoryReel {
  /// See each field.
  StoryReel({
    required this.id,
    required this.uid,
    required this.name,
    required this.avatar,
    required this.items,
    this.mine = false,
  });

  /// Their [StoryPerson.id].
  final String id;

  /// Their [StoryPerson.uid]: who they are on the backend (empty on the user's own).
  final String uid;

  /// Their name, as the app shows them.
  final String name;

  /// Their avatar, as the app keeps it.
  final String avatar;

  /// Their live stories, oldest first.
  final List<StoryItem> items;

  /// The user's own.
  final bool mine;

  /// Every bar a viewer shows for them: a photo is one, a long video one per part.
  late final List<StoryPart> parts = [for (final item in items) ...storyParts(item)];

  /// The same reel with [items], [name] or [avatar] in place.
  StoryReel copyWith({List<StoryItem>? items, String? name, String? avatar}) => StoryReel(
    id: id,
    uid: uid,
    name: name ?? this.name,
    avatar: avatar ?? this.avatar,
    items: items ?? this.items,
    mine: mine,
  );
}
