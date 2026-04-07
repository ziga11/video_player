import 'package:flutter/material.dart';

enum Looping {
  noLooping,
  videoLooping,
  playlistLooping;

  Color color(BuildContext ctx) {
    return switch (this) {
      Looping.noLooping => Theme.of(
        ctx,
      ).colorScheme.onSurface.withValues(alpha: 0.5),
      Looping.videoLooping => Theme.of(ctx).colorScheme.tertiary,
      Looping.playlistLooping => Theme.of(ctx).colorScheme.primary,
    };
  }

  IconData get iconData {
    return switch (this) {
      Looping.noLooping => Icons.repeat,
      Looping.videoLooping => Icons.repeat_one,
      Looping.playlistLooping => Icons.repeat,
    };
  }
}
