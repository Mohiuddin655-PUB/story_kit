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
- Muted people (`muted` + `mutedChanges`): their stories stay, after everyone else's (`Stories.i.isMuted`), and the
  viewer doesn't run on into them from someone else's.
- `Stories.i.hiding` keeps who the user's stories are hidden from (`remote.hiddenFrom` / `hideFrom`): a change shows at
  once and goes back if refused; the backend leaves the user's stories out for them.
- `StoryVideos` fetches videos ahead to `videoFolder` with `download`, once each, keeping `limits.keptVideos`.
- Every backend call is guarded: a throw goes to `onError` and counts as nothing came.
- `filter` (a `StoryFilterDelegate`) checks everything the user sends before it goes: `photo` and `video` for a new
  story, `text` for a reply. Each answers a `StoryVerdict`: `allow`, `sensitive` (goes marked sensitive), `held` (the
  delegate keeps it until its receiver allows it) or `block`. A check that throws sends nothing.
- Posting, replying, reacting and deleting answer a `StoryOutcome`: `done`, `held`, `blocked` or `failed`.
- A story's model: id, kind, src, postedAt, expiresAt (the backend's; else `lifetime` after posting), length, width
  and height (a photo's measured as it is shared, a video's from `StoryPick`), sensitive. A story leaves its row the
  moment it ends.

```dart
Stories.init(StoryConfig(
  remote: myRemote,                       // StoryRemote
  changes: versions, version: () => versions.stories,
  safety: protection, safeOnly: () => protection.on,
  muted: (uid) => settings.storiesMuted(uid), mutedChanges: settings,
  avatar: () => me.avatar, avatarChanges: me,
  videoFolder: () async => Directory('${(await cacheDir()).path}/stories').create(recursive: true),
  download: (uri, file) => http.download(uri, file),
  onEvent: (event) => analytics.log(event.action.name),
  onError: (error, stack, where) => crashes.record(error, stack, where),
  filter: MyFilter(),                     // extends StoryFilterDelegate
));

Stories.i.follow(myPeople);   // signed in, inbox open
Stories.i.follow(null);       // signed out: everything forgotten

StoriesBuilder(builder: (context, stories, child) => Row(children: [for (final reel in stories.reels) Ring(reel)]));
final viewer = StoryViewerController(reels: Stories.i.all, start: 0);
final outcome = await Stories.i.mine.post(StoryPick(kind: StoryKind.video, src: uri, length: length, width: w, height: h));
```

`MemoryStoryRemote` stands in for a backend in tests and demos.
