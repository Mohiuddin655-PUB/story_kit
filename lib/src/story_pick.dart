import 'story_kind.dart';

/// A photo or video chosen or taken for a new story, before it is shared: what it is and where it is (a `file:` uri).
class StoryPick {
  /// See each field.
  const StoryPick({required this.kind, required this.src});

  /// A photo or a video.
  final StoryKind kind;

  /// Where it is on the phone.
  final String src;
}
