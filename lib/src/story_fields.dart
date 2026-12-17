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

  /// When it ends, in milliseconds since the epoch; left out, [StoryLimits.lifetime] after [postedAt].
  static const expiresAt = 'expiresAt';

  /// A video's length in milliseconds.
  static const length = 'length';

  /// Its width in pixels as it shows; left out or zero while not known.
  static const width = 'width';

  /// Its height in pixels as it shows; left out or zero while not known.
  static const height = 'height';

  /// Found sensitive (adult) by its poster's filter.
  static const sensitive = 'sensitive';
}
