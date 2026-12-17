/// What a [StoryFilterDelegate] found in a story or a reply before it goes.
enum StoryVerdict {
  /// Nothing against the rules: it goes as it is.
  allow,

  /// It may go, marked sensitive: kept from a user who wants only safe ones, blurred for the rest.
  sensitive,

  /// Kept back by the delegate itself until whoever gets it allows it (a reply to someone whose filter holds it, say):
  /// the kit sends nothing.
  held,

  /// Against the rules: it never goes.
  block,
}
