import 'stories.dart';
import 'story_fields.dart';
import 'story_kind.dart';

/// One story as posted: a photo or a video, its size, when it was posted and when it ends.
class StoryItem {
  /// See each field.
  const StoryItem({
    required this.id,
    required this.kind,
    required this.src,
    required this.postedAt,
    this.expiresAt,
    this.length = Duration.zero,
    this.width = 0,
    this.height = 0,
    this.sensitive = false,
  });

  /// One as a backend sends it ([StoryFields]); null when it isn't one.
  static StoryItem? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final id = raw[StoryFields.id], src = raw[StoryFields.src], at = raw[StoryFields.postedAt];
    if (id is! String || src is! String || at is! int) return null;
    final kind = raw[StoryFields.kind] == StoryKind.video.name ? StoryKind.video : StoryKind.photo;
    final ends = raw[StoryFields.expiresAt];
    return StoryItem(
      id: id,
      kind: kind,
      src: src,
      postedAt: DateTime.fromMillisecondsSinceEpoch(at),
      expiresAt: ends is int ? DateTime.fromMillisecondsSinceEpoch(ends) : null,
      length: Duration(milliseconds: _count(raw[StoryFields.length])),
      width: _count(raw[StoryFields.width]),
      height: _count(raw[StoryFields.height]),
      sensitive: raw[StoryFields.sensitive] == true,
    );
  }

  static int _count(Object? raw) => raw is int && raw > 0 ? raw : 0;

  /// Its id, the backend's.
  final String id;

  /// A photo or a video.
  final StoryKind kind;

  /// Where it is: an app picture's path, a `file:` uri or a web link.
  final String src;

  /// When it was posted.
  final DateTime postedAt;

  /// When the backend ends it; null: [StoryLimits.lifetime] after [postedAt].
  final DateTime? expiresAt;

  /// A video's whole length; zero for a photo, or a video's not known yet.
  final Duration length;

  /// Its size in pixels as it shows; zero while not known.
  final int width, height;

  /// Found sensitive (adult) by its poster's filter: kept from a user who wants only safe ones, blurred for the rest.
  final bool sensitive;

  /// A video.
  bool get video => kind == StoryKind.video;

  /// Its width over its height; null while its size isn't known.
  double? get aspect => width > 0 && height > 0 ? width / height : null;

  /// When it ends.
  DateTime get endsAt => expiresAt ?? postedAt.add(Stories.limits.lifetime);

  /// Still up at [now].
  bool liveAt(DateTime now) => now.isBefore(endsAt);

  /// The same, marked [sensitive].
  StoryItem marked({required bool sensitive}) => StoryItem(
    id: id,
    kind: kind,
    src: src,
    postedAt: postedAt,
    expiresAt: expiresAt,
    length: length,
    width: width,
    height: height,
    sensitive: sensitive,
  );
}
