import 'package:free_video_player/shared/domain/channel.dart';
import 'package:free_video_player/shared/domain/playlist.dart';
import 'package:free_video_player/shared/domain/video.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yt_expl;

abstract class Entity {
  final int? id;
  final String entityId;
  final String name;
  final String imgUrl;

  Entity({
    this.id,
    required this.entityId,
    required this.name,
    required this.imgUrl,
  });

  factory Entity.fromSearch(yt_expl.SearchResult sr) {
    if (sr is yt_expl.SearchChannel) {
      return Channel.fromSearch(sr);
    } else if (sr is yt_expl.SearchPlaylist) {
      return Playlist.fromSearch(sr);
    } else if (sr is yt_expl.SearchVideo) {
      return Video.fromSearch(sr);
    }

    throw UnsupportedError("Unknown SearchResult type: ${sr.runtimeType}");
  }
}
