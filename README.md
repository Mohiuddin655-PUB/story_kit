# story_kit

Stories, as on Messenger, for any app and any backend. No external package.

- `Stories.i` follows the people the user sees (`StoryPeople`): their live stories, unseen ones first, read again when
  someone comes or goes, when the backend's version moves (`changes` + `version`), when the user's safety choice
  changes (`safety` + `safeOnly`), and before the backend's links end (`limits.linksFresh`). A later reading always
  wins over an earlier one still on its way.
- `Stories.i.mine` holds the user's own: posted at once, marked as being shared, taken back if refused; who saw each,
  read again once old; deleted at once, back if refused.
- Sensitive stories: left out when `safeOnly`, else `StoryViewerController.veiled` until the user asks and confirms.
- `StoryViewerController` plays everyone's bars (a long video as parts), starts each person at their first unseen,
  and follows deletions while open: the bar goes, the next one shows, else the next person's, else it closes.
- `StoryVideos` fetches videos ahead to `videoFolder` with `download`, once each, keeping `limits.keptVideos`.
- Every backend call is guarded: a throw goes to `onError` and counts as nothing came.

```dart
Stories.init(StoryConfig(
  remote: myRemote,                       // StoryRemote
  changes: versions, version: () => versions.stories,
  safety: protection, safeOnly: () => protection.on,
  avatar: () => me.avatar, avatarChanges: me,
  videoFolder: () async => Directory('${(await cacheDir()).path}/stories').create(recursive: true),
  download: (uri, file) => http.download(uri, file),
  onEvent: (event) => analytics.log(event.action.name),
  onError: (error, stack, where) => crashes.record(error, stack, where),
));

Stories.i.follow(myPeople);   // signed in, inbox open
Stories.i.follow(null);       // signed out: everything forgotten

StoriesBuilder(builder: (context, stories, child) => Row(children: [for (final reel in stories.reels) Ring(reel)]));
final viewer = StoryViewerController(reels: Stories.i.all, start: 0);
await Stories.i.mine.post(pick, length);
```

`MemoryStoryRemote` stands in for a backend in tests and demos.
