import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:free_video_player/constants/audio_handler.dart';
import 'package:free_video_player/shared/data/channel_repository.dart';
import 'package:get_it/get_it.dart';
import 'package:free_video_player/constants/sql.dart';
import 'package:free_video_player/src/video/application/video_controller.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  final httpClient = YoutubeHttpClient();

  final db = DB();
  await db.initDB();

  getIt.registerSingleton<DB>(db);
  getIt.registerSingleton<YoutubeExplode>(
    YoutubeExplode(httpClient: httpClient),
  );

  final audioHandler = await AudioService.init(
    builder: () => MyAudioHandler(),
    config: AudioServiceConfig(
      androidNotificationChannelId: 'com.mycompany.myapp.channel.audio',
      androidNotificationChannelName: 'Music playback',
    ),
  );

  var videoController = VideoController();
  audioHandler.setPlayer(videoController.audioPlayer);

  getIt.registerSingleton<AudioHandler>(audioHandler);
  getIt.registerSingleton<VideoController>(videoController);

  getIt.registerSingleton<ChannelRepository>(ChannelRepository());

  getIt.registerSingleton<TextEditingController>(TextEditingController());
}
