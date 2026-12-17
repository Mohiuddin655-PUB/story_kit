import 'package:flutter/foundation.dart';

import 'story_person.dart';

/// Whose stories the user sees (the people they chat with, say), told when that changes.
abstract interface class StoryPeople implements Listenable {
  /// Everyone now, each once, in the order their reels show when equally seen.
  List<StoryPerson> get people;

  /// Someone with no name yet ([StoryPerson.name] empty) read, so the next [people] has it.
  Future<void> name(String uid);
}
