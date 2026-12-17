/// How long stories last and show, and how much is kept; each app may set its own.
class StoryLimits {
  /// See each field.
  const StoryLimits({
    this.photoShows = const Duration(seconds: 5),
    this.videoPart = const Duration(seconds: 60),
    this.lifetime = const Duration(hours: 24),
    this.viewersFresh = const Duration(seconds: 30),
    this.linksFresh,
    this.keptVideos = 12,
  });

  /// A photo's time on the screen.
  final Duration photoShows;

  /// The longest a video plays as one bar: a longer one plays as parts this long.
  final Duration videoPart;

  /// A story is gone this long after it was posted.
  final Duration lifetime;

  /// Who saw one of the user's stories is read again once the last reading is this old.
  final Duration viewersFresh;

  /// The people's stories are read again this long after the last reading, before the backend's links end; null when
  /// its links don't end.
  final Duration? linksFresh;

  /// The most videos kept on the phone ([StoryVideos]); the oldest go first.
  final int keptVideos;
}
