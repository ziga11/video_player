import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:free_video_player/core/setup_locator.dart';
import 'package:free_video_player/shared/domain/looping.dart';
import 'package:free_video_player/shared/domain/video.dart';
import 'package:free_video_player/src/video/application/video_centre.dart';
import 'package:just_audio/just_audio.dart';
import 'package:logger/web.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yt_expl;

class VideoController {
  ValueNotifier<VideoPlayerController?> videoPlayerController = ValueNotifier(
    null,
  );
  AudioPlayer audioPlayer = AudioPlayer();
  ValueNotifier<VideoCentre?> videoCentre = ValueNotifier(null);
  ValueNotifier<bool> miniVideoView = ValueNotifier(false);

  final yt = getIt<yt_expl.YoutubeExplode>();

  Future<void> loadVideos(List<yt_expl.Video> videos, int index) async {
    var vids = videos.map((v) => Video.fromExpl(v)).toList();
    videoCentre = ValueNotifier(VideoCentre(videoList: vids));
    miniVideoView.value = false;

    await initVideo();
  }

  Future<void> initVideo() async {
    var vCentre = videoCentre.value;

    disposeVideo();

    Video video = vCentre!.videoList[vCentre.index];

    final manifest = await yt.videos.streamsClient.getManifest(video.entityId);
    final videoAndAudioStream = manifest.muxed.withHighestBitrate();
    final audioStream = manifest.audioOnly.withHighestBitrate();
    for (var audio in manifest.audioOnly) {
      Logger().d(manifest.audioOnly.toList());
      Logger().w(audioStream.isThrottled);
    }
    String videoAndAudioUrl = videoAndAudioStream.url.toString();
    String audioUrl = audioStream.url.toString();

    File? file = downloadedFile(video.entityId);

    final controller = file != null
        ? VideoPlayerController.file(file)
        : VideoPlayerController.networkUrl(Uri.parse(videoAndAudioUrl));

    initAudio(file: file, audioUrl: audioUrl);

    await controller.initialize();
    controller.addListener(onVideoEnd);
    videoPlayerController.value = controller;
  }

  Future<void> initAudio({File? file, String? audioUrl}) async {
    if (file != null) {
      String audioPath = file.path.replaceAll(".mp4", ".m4a");
      audioPlayer.setFilePath(audioPath);
    } else if (audioUrl != null) {
      audioPlayer
          .setUrl(
            audioUrl,
            headers: {
              'User-Agent':
                  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
              'Referer': 'https://www.youtube.com/',
            },
          )
          .catchError((e) {
            Logger().e("Failed loading $audioUrl, because of the error: $e");
            return null;
          });
    } else {
      Logger().e("You fucked up, both url and file are null in initAudio");
    }
  }

  Future<void> onVideoEnd() async {
    var vCentre = videoCentre.value;
    var vPlayer = videoPlayerController.value;
    if (vCentre == null || vPlayer == null || !vPlayer.value.isCompleted) {
      return;
    }

    var currInd = vCentre.index;
    if (vCentre.looping == Looping.noLooping) {
      if (currInd == vCentre.videoList.length - 1) return;
      currInd++;
      initVideo();
    } else if (vCentre.looping == Looping.videoLooping ||
        vCentre.videoList.length == 1) {
      vPlayer.seekTo(Duration(milliseconds: 0));
      vPlayer.play();
    } else {
      currInd = (currInd + 1) % vCentre.videoList.length;
      initVideo();
    }
  }

  void disposeVideo() {
    if (videoPlayerController.value == null) return;

    videoPlayerController.value!.removeListener(onVideoEnd);
    videoPlayerController.value!.dispose();
    videoPlayerController.value = null;
  }

  Future<String> videoUrlFromId(String videoId) async {
    final manifest = await yt.videos.streamsClient.getManifest(videoId);

    final streamInfo = manifest.muxed.withHighestBitrate();
    final String directUri = streamInfo.url.toString();

    return directUri;
  }

  File? downloadedFile(String videoId) {
    return null;
  }

  void startStopVideo() {
    final controller = videoPlayerController.value;
    if (controller == null || !controller.value.isInitialized) return;

    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      controller.play();
    }
  }
}
