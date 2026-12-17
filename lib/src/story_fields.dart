/// A story's fields as a backend sends them ([StoryItem.fromMap]); the backend's own keys must match.
abstract final class StoryFields {
  /// The story's id.
  static const id = 'id';

  /// `photo` or `video`.
  static const kind = 'kind';

  /// Where it is: a web link, a `file:` uri or an app picture's path.
  static const src = 'src';

  /// When it was posted, in milliseconds since the epoch.
  static const postedAt = 'postedAt';

  /// A video's length in milliseconds.
  static const length = 'length';

  /// Found sensitive (adult) on its poster's phone.
  static const sensitive = 'sensitive';
}
