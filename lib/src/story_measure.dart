import 'dart:io' show File;
import 'dart:ui' as ui;

import 'story_kind.dart';
import 'story_pick.dart';

/// A new photo story's size as it shows (turned as its camera meant); a video's comes from the app, which plays it.
abstract final class StoryMeasure {
  /// [pick] with its size; as it was when it is a video or already sized. Throws when its file can't be read.
  static Future<StoryPick> sized(StoryPick pick) async {
    if (pick.sized || pick.kind == StoryKind.video) return pick;
    final path = Uri.parse(pick.src).toFilePath();
    final bytes = await File(path).readAsBytes();
    // Decoded whole, once: only the decoder turns it as its camera meant, which the file's header alone doesn't say.
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final sized = pick.withMedia(width: image.width, height: image.height);
    image.dispose();
    codec.dispose();
    return sized;
  }
}
