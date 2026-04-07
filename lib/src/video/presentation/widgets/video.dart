import 'dart:async';

import 'package:flutter/material.dart';
import 'package:free_video_player/constants/utils.dart';
import 'package:free_video_player/core/setup_locator.dart';
import 'package:free_video_player/src/video/application/video_controller.dart';
import 'package:free_video_player/src/video/presentation/video_page.dart';
import 'package:video_player/video_player.dart';

class VideoWidget extends StatefulWidget {
  const VideoWidget({super.key});

  @override
  State<VideoWidget> createState() => _VideoWidgetState();
}

class _VideoWidgetState extends State<VideoWidget> {
  VideoController videoController = getIt<VideoController>();
  ValueNotifier<bool> visibleControls = ValueNotifier(false);
  bool videoIndicatorTapped = false;
  ValueNotifier<bool> playbackSpeedShown = ValueNotifier(false);
  ValueNotifier<double> playbackSpeed = ValueNotifier(1.0);
  TextEditingController playbackSpeedText = TextEditingController(text: "1.0");
  Timer? _hideTimer;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: videoController.videoPlayerController,
      builder: (context, controller, _) {
        if (controller == null || !controller.value.isInitialized) {
          if (videoController.miniVideoView.value == false) {
            return SizedBox.shrink();
          } else {
            return CircularProgressIndicator();
          }
        }
        controller.play();
        return ValueListenableBuilder(
          valueListenable: videoController.miniVideoView,
          builder: (context, isMiniPlayer, _) {
            return AspectRatio(
              aspectRatio: controller.value.aspectRatio,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    child: VideoPlayer(controller),
                    onTap: () => visibilitySwitch(),
                  ),
                  ValueListenableBuilder(
                    valueListenable: visibleControls,
                    builder: (ctx, visible, _) {
                      if (!isMiniPlayer) return SizedBox.shrink();
                      return Positioned(
                        right: 5,
                        top: 5,
                        child: AnimatedOpacity(
                          opacity: visible ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          child: IconButton(
                            icon: Icon(Icons.close_rounded),
                            onPressed: () {
                              if (visible) {
                                videoController.miniVideoView.value = false;
                                videoController.disposeVideo();
                              } else {
                                visibilitySwitch();
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
                  ValueListenableBuilder(
                    valueListenable: visibleControls,
                    builder: (ctx, visible, _) {
                      if (!isMiniPlayer) return SizedBox.shrink();
                      return Positioned(
                        left: 5,
                        top: 5,
                        child: AnimatedOpacity(
                          opacity: visible ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          child: IconButton(
                            icon: Icon(Icons.fullscreen_rounded),
                            onPressed: () {
                              if (visible) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => VideoPage(),
                                  ),
                                );
                              }
                              videoController.miniVideoView.value = false;
                            },
                          ),
                        ),
                      );
                    },
                  ),
                  ValueListenableBuilder(
                    valueListenable: visibleControls,
                    builder: (ctx, visible, _) {
                      if (isMiniPlayer) return SizedBox.shrink();
                      return Positioned(
                        right: 0,
                        top: 0,
                        child: Column(
                          children: [
                            AnimatedOpacity(
                              opacity: visible ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 300),
                              child: IconButton(
                                icon: Icon(Icons.speed_rounded),
                                onPressed: () {
                                  if (!visible || isMiniPlayer) return;
                                  playbackSpeedShown.value = true;
                                },
                              ),
                            ),
                            ValueListenableBuilder(
                              valueListenable: playbackSpeedShown,
                              builder: (context, value, _) {
                                return AnimatedOpacity(
                                  opacity: value ? 1.0 : 0.0,
                                  duration: const Duration(milliseconds: 300),
                                  child: ValueListenableBuilder(
                                    valueListenable: playbackSpeed,
                                    builder: (context, playbackVal, _) {
                                      return Row(
                                        children: [
                                          SizedBox(
                                            width: width(context) * 0.25,
                                            child: Slider(
                                              value: playbackVal,
                                              min: 0.25,
                                              max: 3.0,
                                              onChanged: (double val) {
                                                controller.setPlaybackSpeed(
                                                  val,
                                                );
                                                playbackSpeed.value = val;
                                                playbackSpeedText.text = val
                                                    .toStringAsFixed(2);
                                              },
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: SizedBox(
                                              width: 50,
                                              child: TextFormField(
                                                controller: playbackSpeedText,
                                                onChanged: (val) {
                                                  double? newSpeed =
                                                      double.tryParse(val);
                                                  if (newSpeed == null ||
                                                      newSpeed < 0.25 ||
                                                      newSpeed > 3.0) {
                                                    return;
                                                  }
                                                  playbackSpeed.value =
                                                      newSpeed;
                                                },
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  ValueListenableBuilder(
                    valueListenable: visibleControls,
                    builder: (context, visible, _) {
                      return AnimatedOpacity(
                        opacity: visible ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        child: IconButton(
                          iconSize: 64,
                          color: Colors.white,
                          icon: Icon(
                            controller.value.isPlaying
                                ? Icons.pause
                                : Icons.play_arrow,
                          ),
                          onPressed: () => visible
                              ? videoController.startStopVideo()
                              : visibilitySwitch(),
                        ),
                      );
                    },
                  ),
                  ValueListenableBuilder(
                    valueListenable: visibleControls,
                    builder: (context, visible, _) {
                      return Positioned(
                        bottom: 25,
                        left: 0,
                        right: 0,
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: AnimatedOpacity(
                                opacity: visible ? 1.0 : 0.0,
                                duration: const Duration(milliseconds: 300),
                                child: Text(
                                  "${formatDuration(controller.value.position)}/${formatDuration(controller.value.duration)}",
                                ),
                              ),
                            ),
                            Expanded(
                              child: AnimatedOpacity(
                                opacity: visible ? 1.0 : 0.0,
                                duration: const Duration(milliseconds: 300),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTapDown: (details) {
                                    if (visible) {
                                      final box =
                                          context.findRenderObject()
                                              as RenderBox;
                                      final dx = details.localPosition.dx;
                                      final tapLocation = dx / box.size.width;
                                      final duration =
                                          controller.value.duration;
                                      final newPosition =
                                          duration * tapLocation;

                                      controller.seekTo(newPosition);
                                    } else {
                                      visibilitySwitch(visible: true);
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 5,
                                    ),
                                    color: Colors.transparent,
                                    child: VideoProgressIndicator(
                                      controller,
                                      padding: EdgeInsets.only(left: 10),
                                      allowScrubbing: false,
                                      colors: const VideoProgressColors(
                                        playedColor: Colors.red,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            AnimatedOpacity(
                              opacity: visible && !isMiniPlayer ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 300),
                              child: IconButton(
                                onPressed: () {},
                                icon: Icon(Icons.fullscreen_rounded),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void visibilitySwitch({bool? visible}) {
    bool newValue = visible ?? !visibleControls.value;
    visibleControls.value = newValue;
    if (playbackSpeedShown.value) {
      playbackSpeedShown.value = false;
    }

    _hideTimer?.cancel();
    _hideTimer = Timer(Duration(milliseconds: newValue ? 2200 : 3000), () {
      visibleControls.value = false;
      _hideTimer = null;
    });
  }
}
