import 'story_kind.dart';
import 'story_outcome.dart';

/// What the user did with stories, for the app's analytics.
enum StoryAction {
  /// Saw someone's story.
  view,

  /// Reacted to one with an emoji.
  react,

  /// Replied to one.
  reply,

  /// Shared their own.
  post,

  /// Took their own down.
  delete,

  /// Chose to see a sensitive one.
  reveal,

  /// Hid their own from someone.
  hide,

  /// Showed their own to someone again.
  unhide,
}

/// One [StoryAction], with what is known of it.
class StoryEvent {
  /// See each field.
  const StoryEvent(this.action, {this.kind, this.outcome, this.emoji, this.tags = const {}});

  /// What was done.
  final StoryAction action;

  /// The story's kind, when it is known.
  final StoryKind? kind;

  /// How it ended; null when nothing was asked of the backend.
  final StoryOutcome? outcome;

  /// A reaction's emoji.
  final String? emoji;

  /// What the app added (a post's filter, say).
  final Map<String, Object> tags;
}
