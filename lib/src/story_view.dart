/// Someone who saw one of the user's stories, when, and the emoji they reacted with, if any.
class StoryView {
  /// See each field.
  const StoryView({required this.name, required this.avatar, required this.at, this.reaction});

  /// Their name, as the app shows them.
  final String name;

  /// Their avatar, as the app keeps it.
  final String avatar;

  /// When they saw it.
  final DateTime at;

  /// Their reaction, as the app's emoji id; null when they only watched.
  final String? reaction;
}
