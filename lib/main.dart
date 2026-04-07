import 'package:flutter/material.dart';
import 'package:free_video_player/constants/theme.dart';
import 'package:free_video_player/core/global_observer.dart';
import 'package:free_video_player/core/setup_locator.dart';
import 'package:free_video_player/src/home/presentation/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await setupLocator();

  runApp(GlobalObserver(child: VideoPlayer()));
}

class VideoPlayer extends StatelessWidget {
  const VideoPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Video Player',
      theme: theme,
      home: const HomePage(),
    );
  }
}
