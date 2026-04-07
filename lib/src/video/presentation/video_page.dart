import 'package:flutter/material.dart';
import 'package:free_video_player/core/setup_locator.dart';
import 'package:free_video_player/shared/domain/looping.dart';
import 'package:free_video_player/shared/domain/video.dart';
import 'package:free_video_player/shared/presentation/listing.dart';
import 'package:free_video_player/src/channel/presentation/channel_page.dart';
import 'package:free_video_player/src/video/application/video_centre.dart';
import 'package:free_video_player/src/video/application/video_controller.dart';
import 'package:free_video_player/src/video/presentation/widgets/video.dart';
import 'package:logger/web.dart';

class VideoPage extends StatefulWidget {
  static const route = '/video-page';
  const VideoPage({super.key});

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  final videoController = getIt<VideoController>();
  late final ValueNotifier<VideoCentre?> videoCentre;
  late final ValueNotifier<Looping> loopingNotifier;
  ValueNotifier<bool> expandedDesc = ValueNotifier(false);
  late Video currVideo;

  @override
  void initState() {
    videoCentre = videoController.videoCentre;
    currVideo = videoCentre.value!.currVideo();
    loopingNotifier = ValueNotifier(videoCentre.value!.looping);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded),
          onPressed: () {
            Navigator.of(context).pop();
            final controller = getIt<VideoController>();
            controller.miniVideoView.value = true;
          },
        ),
      ),
      body: Column(
        children: [
          VideoWidget(),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 16.0, top: 8, bottom: 8),
              child: Text(
                currVideo.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: videoCentre,
              builder: (context, videoCentre, _) {
                if (videoCentre == null) return CircularProgressIndicator();
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 15.0),
                        child: FutureBuilder(
                          future: videoCentre.getChannel(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return CircularProgressIndicator();
                            }
                            if (snapshot.hasError) {
                              return Text("Error occurred ${snapshot.error}");
                            }
                            if (!snapshot.hasData) {
                              return Text("No data");
                            }

                            var channel = snapshot.data!;
                            return InkWell(
                              onTap: () {
                                videoController.miniVideoView.value = true;
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ChannelPage(channel: channel),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(25),
                                    child: Image.network(
                                      channel.imgUrl,
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          const Icon(Icons.broken_image),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          channel.name,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          "Subscribers: ${channel.subscribers ?? "🤷‍♂️"}",
                                          style: TextStyle(
                                            fontWeight: FontWeight.w400,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.tertiary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      Row(
                        children: [
                          Stack(
                            children: [
                              ValueListenableBuilder(
                                valueListenable: loopingNotifier,
                                builder: (context, looping, _) {
                                  return IconButton(
                                    onPressed: () {
                                      int currLoopInd = Looping.values.indexOf(
                                        looping,
                                      );
                                      int newLoopInd =
                                          (currLoopInd + 1) %
                                          Looping.values.length;
                                      Looping nextLoop =
                                          Looping.values[newLoopInd];

                                      loopingNotifier.value = nextLoop;
                                      videoCentre.looping = nextLoop;
                                    },
                                    icon: Icon(
                                      looping.iconData,
                                      color: looping.color(context),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () {},
                            icon: Icon(Icons.add_box_rounded),
                          ),
                          IconButton(
                            onPressed: () {},
                            icon: Icon(Icons.download_rounded),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: ValueListenableBuilder(
                              valueListenable: expandedDesc,
                              builder: (context, expanded, _) {
                                return GestureDetector(
                                  onTap: () {
                                    expandedDesc.value = !expanded;
                                  },
                                  child: Container(
                                    margin: EdgeInsets.all(8),
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 8.0,
                                            ),
                                            child: Text.rich(
                                              TextSpan(
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.titleSmall,
                                                children: [
                                                  TextSpan(
                                                    text: "Published on ",
                                                  ),
                                                  TextSpan(
                                                    text:
                                                        currVideo.realDate !=
                                                            null
                                                        ? formatDate(
                                                            currVideo.realDate!,
                                                          )
                                                        : currVideo
                                                                  .estimatedDate ??
                                                              "",
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Text(
                                            currVideo.description,
                                            maxLines: expanded ? null : 3,
                                            overflow: expanded
                                                ? TextOverflow.visible
                                                : TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.white,
                                              height: 1.4,
                                            ),
                                          ),
                                          Text(
                                            expanded ? "Show less" : "...more",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      FutureBuilder(
                        future: videoCentre.refreshRelatedVideos(),
                        builder: (context, snapshot) {
                          Logger().f("hehe xD");
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return CircularProgressIndicator();
                          }
                          if (!snapshot.hasData) {
                            Logger().e("No data");
                            return SizedBox.shrink();
                          }
                          if (snapshot.hasError) {
                            Logger().w("Error occurred ${snapshot.error}");
                            return Text("Error occurred ${snapshot.error}");
                          }
                          Logger().f(snapshot.data);
                          return ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: snapshot.data!.length,
                            itemBuilder: (context, index) {
                              final entity = snapshot.data![index];
                              return ListingTile(entity: entity);
                            },
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String formatDate(DateTime date) {
    int year = date.year;
    int month = date.month;
    int day = date.day;

    return "$day.$month.$year";
  }
}
