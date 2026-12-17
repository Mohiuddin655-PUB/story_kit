import 'stories.dart';
import 'story_item.dart';
import 'story_part.dart';

/// [item]'s bars: a photo shows for [StoryLimits.photoShows]; a video plays whole up to [StoryLimits.videoPart], and a
/// longer one as parts that long, the last part what is left.
List<StoryPart> storyParts(StoryItem item) {
  final limits = Stories.limits;
  if (!item.video) return [StoryPart(item, length: limits.photoShows)];
  // A length not known yet plays as one part, ended by the video itself.
  if (item.length <= Duration.zero) return [StoryPart(item, length: limits.videoPart)];
  final parts = <StoryPart>[];
  var start = Duration.zero;
  while (start < item.length) {
    final left = item.length - start;
    final length = left < limits.videoPart ? left : limits.videoPart;
    parts.add(StoryPart(item, start: start, length: length));
    start += length;
  }
  return parts;
}

/// How many parts a video [length] long plays as.
int storyPartCount(Duration length) {
  final whole = length.inMilliseconds;
  final part = Stories.limits.videoPart.inMilliseconds;
  if (whole <= part) return 1;
  return (whole / part).ceil();
}
