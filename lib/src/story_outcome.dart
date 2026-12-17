/// How sharing a story, a reaction, a reply or a deletion ended.
enum StoryOutcome {
  /// The backend took it.
  done,

  /// Kept back by the filter until whoever gets it allows it ([StoryVerdict.held]).
  held,

  /// Refused by the filter ([StoryVerdict.block]): it never went.
  blocked,

  /// The filter or the backend failed (offline, say): it can be tried again.
  failed;

  /// Taken by the backend.
  bool get ok => this == done;
}
