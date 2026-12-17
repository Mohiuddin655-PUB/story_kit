import 'story_kind.dart';

/// A photo or video chosen or taken for a new story, before it is shared: what it is, where it is (a `file:` uri), and
/// what is known of it.
class StoryPick {
  /// See each field; what isn't known yet is zero.
  const StoryPick({
    required this.kind,
    required this.src,
    this.length = Duration.zero,
    this.width = 0,
    this.height = 0,
  });

  /// A photo or a video.
  final StoryKind kind;

  /// Where it is on the phone.
  final String src;

  /// A video's whole length; zero for a photo.
  final Duration length;

  /// Its size in pixels as it shows (a video's turned upright); zero while not known: a photo's is measured as it is
  /// shared.
  final int width, height;

  /// Its size known.
  bool get sized => width > 0 && height > 0;

  /// The same at [src] (made anew, as in a filter), its size and length kept.
  StoryPick at(String src) => StoryPick(kind: kind, src: src, length: length, width: width, height: height);

  /// The same with what is now known of it.
  StoryPick withMedia({Duration? length, int? width, int? height}) => StoryPick(
    kind: kind,
    src: src,
    length: length ?? this.length,
    width: width ?? this.width,
    height: height ?? this.height,
  );
}
