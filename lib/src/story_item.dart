import 'stories.dart';
import 'story_fields.dart';
import 'story_kind.dart';

/// One story as posted: a photo or a video, and when.
class StoryItem {
  /// See each field.
  const StoryItem({required this.id, required this.kind, required this.src, required this.postedAt, this.length = Duration.zero, this.sensitive = false});

  /// One as a backend sends it ([StoryFields]); null when it isn't one.
  static StoryItem? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final id = raw[StoryFields.id], src = raw[StoryFields.src], at = raw[StoryFields.postedAt], length = raw[StoryFields.length];
    if (id is! String || src is! String || at is! int) return null;
    final kind = raw[StoryFields.kind] == StoryKind.video.name ? StoryKind.video : StoryKind.photo;
    final postedAt = DateTime.fromMillisecondsSinceEpoch(at);
    final played = Duration(milliseconds: length is int ? length : 0);
    final sensitive = raw[StoryFields.sensitive] == true;
    return StoryItem(id: id, kind: kind, src: src, postedAt: postedAt, length: played, sensitive: sensitive);
  }

  /// Its id, the backend's.
  final String id;

  /// A photo or a video.
  final StoryKind kind;

  /// Where it is: an app picture's path, a `file:` uri or a web link.
  final String src;

  /// When it was posted.
  final DateTime postedAt;

  /// A video's whole length; zero for a photo, or a video's not known yet.
  final Duration length;

  /// Found sensitive (adult) on its poster's phone: kept from a user who wants only safe ones, blurred for the rest.
  final bool sensitive;

  /// A video.
  bool get video => kind == StoryKind.video;

  /// Still up at [now]: posted less than [StoryLimits.lifetime] before it.
  bool liveAt(DateTime now) => now.difference(postedAt) < Stories.limits.lifetime;
}
