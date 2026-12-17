import 'story_item.dart';

/// What one progress bar stands for: a photo, or a video from [start] for [length].
class StoryPart {
  /// See each field.
  const StoryPart(this.item, {this.start = Duration.zero, required this.length});

  /// The story it is of.
  final StoryItem item;

  /// Where in the video it starts; zero for a photo.
  final Duration start;

  /// How long it shows.
  final Duration length;

  /// Where in the video it ends.
  Duration get end => start + length;
}
