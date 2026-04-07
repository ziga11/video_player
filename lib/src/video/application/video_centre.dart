import 'package:free_video_player/core/setup_locator.dart';
import 'package:free_video_player/shared/domain/channel.dart';
import 'package:free_video_player/shared/domain/looping.dart';
import 'package:free_video_player/shared/domain/video.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yt_expl;

class VideoCentre {
  final List<Video> videoList;
  int index;
  bool muted;
  Looping looping;

  final yt_expl.YoutubeExplode yt = getIt<yt_expl.YoutubeExplode>();

  VideoCentre({
    required this.videoList,
    this.index = 0,
    this.muted = false,
    this.looping = Looping.noLooping,
  });

  Future<Channel> getChannel() async {
    var ch = await yt.channels.getByVideo(videoList[index].entityId);

    return Channel.fromExpl(ch);
  }

  Future<List<Video>?> refreshRelatedVideos() async {
    var video = await yt.videos.get(videoList[index].entityId);
    var related = await yt.videos.getRelatedVideos(video);
    var relatedVideos = related!.map((v) => Video.fromExpl(v)).toList();

    return relatedVideos;
  }

  Video currVideo() => videoList[index];
}
