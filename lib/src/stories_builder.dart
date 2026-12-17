import 'package:flutter/widgets.dart';

import 'stories.dart';

/// Builds with [Stories.i], again each time its stories or the user's own change.
class StoriesBuilder extends StatelessWidget {
  /// See each field.
  const StoriesBuilder({super.key, required this.builder, this.child});

  /// What it shows.
  final Widget Function(BuildContext context, Stories stories, Widget? child) builder;

  /// Built once and handed to [builder].
  final Widget? child;

  static final _both = Listenable.merge([Stories.i, Stories.i.mine]);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _both,
    builder: (context, child) => builder(context, Stories.i, child),
    child: child,
  );
}
