import 'package:flutter/material.dart';
import 'package:free_video_player/core/setup_locator.dart';
import 'package:free_video_player/shared/domain/channel.dart';
import 'package:free_video_player/shared/domain/video.dart';
import 'package:free_video_player/shared/presentation/listing.dart';
import 'package:free_video_player/src/video/presentation/widgets/video.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yt_expl;

enum SelectedVideoType { videos, shorts, playlists }

class ChannelPage extends StatefulWidget {
  final Channel channel;
  const ChannelPage({required this.channel, super.key});

  @override
  State<ChannelPage> createState() => _ChannelPageState();
}

class _ChannelPageState extends State<ChannelPage> {
  SelectedVideoType selectedVideoType = SelectedVideoType.videos;
  final yt_expl.YoutubeExplode yt = getIt<yt_expl.YoutubeExplode>();
  late final Channel channel;
  late final Future<yt_expl.VideoSearchList> playlistFuture;
  late final Future<yt_expl.ChannelUploadsList> shortsFuture;
  late final Future<yt_expl.ChannelUploadsList> normalVideoFuture;

  @override
  void initState() {
    channel = widget.channel;
    playlistFuture = yt.search.search(
      channel.entityId,
      filter: yt_expl.TypeFilters.playlist,
    );
    shortsFuture = yt.channels.getUploadsFromPage(
      channel.entityId,
      videoType: yt_expl.VideoType.shorts,
    );
    normalVideoFuture = yt.channels.getUploadsFromPage(
      channel.entityId,
      videoType: yt_expl.VideoType.normal,
    );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              AspectRatio(
                aspectRatio: 2.2,
                child: channel.bannerUrl == null || channel.bannerUrl!.isEmpty
                    ? Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceBright,
                        ),
                      )
                    : Image.network(
                        widget.channel.bannerUrl!,
                        fit: BoxFit.cover,
                      ),
              ),
              Positioned(
                bottom: 40,
                left: 15,
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      child: CircleAvatar(
                        radius: 35,
                        backgroundImage: NetworkImage(widget.channel.imgUrl),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: Column(
                        children: [
                          Text.rich(
                            TextSpan(
                              style: Theme.of(context).textTheme.titleSmall,
                              children: [
                                TextSpan(
                                  text: widget.channel.name,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                TextSpan(
                                  text:
                                      "\n${widget.channel.subscribers ?? "unknown"} subscribers",
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      selectedVideoType = SelectedVideoType.videos;
                    });
                  },
                  style: selectedVideoType == SelectedVideoType.videos
                      ? selectedTypeBtnStyle()
                      : notSelectedBtnStyle(),
                  child: const Text("Videos"),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      selectedVideoType = SelectedVideoType.shorts;
                    });
                  },
                  style: selectedVideoType == SelectedVideoType.shorts
                      ? selectedTypeBtnStyle()
                      : notSelectedBtnStyle(),
                  child: const Text("Shorts"),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      selectedVideoType = SelectedVideoType.playlists;
                    });
                  },
                  style: selectedVideoType == SelectedVideoType.playlists
                      ? selectedTypeBtnStyle()
                      : notSelectedBtnStyle(),
                  child: const Text("Playlists"),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder(
              future: selectedVideoType == SelectedVideoType.playlists
                  ? playlistFuture
                  : selectedVideoType == SelectedVideoType.shorts
                  ? shortsFuture
                  : normalVideoFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return CircularProgressIndicator();
                }
                if (snapshot.hasError) {
                  return Text("No videos or error");
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Text("No videos");
                }
                return ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    yt_expl.Video entity = snapshot.data![index];

                    Video video = Video.fromExpl(entity);

                    return ListTile(title: ListingTile(entity: video));
                  },
                );
              },
            ),
          ),
          VideoWidget(),
        ],
      ),
    );
  }

  ButtonStyle selectedTypeBtnStyle() {
    return ElevatedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
      minimumSize: const Size(50, 32),
      backgroundColor: Colors.white.withValues(alpha: 0.85),
      foregroundColor: Colors.black,
      shape: const StadiumBorder(),
    );
  }

  ButtonStyle notSelectedBtnStyle() {
    return ElevatedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      minimumSize: const Size(50, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: const StadiumBorder(),
    );
  }
}
