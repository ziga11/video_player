import 'package:free_video_player/constants/utils.dart';
import 'package:free_video_player/shared/domain/entity.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yt_expl;

class Video extends Entity {
  final String channelId;
  final DateTime? realDate;
  final String description;
  final String? estimatedDate;
  final bool downloaded;
  final String duration;
  final yt_expl.Engagement? engagement;

  Video({
    super.id,
    required super.entityId,
    required super.name,
    required super.imgUrl,
    required this.channelId,
    required this.duration,
    required this.description,
    this.downloaded = false,
    this.engagement,
    this.estimatedDate,
    this.realDate,
  });

  factory Video.fromSearch(yt_expl.SearchVideo sv) {
    return Video(
      entityId: sv.id.value,
      channelId: sv.channelId,
      description: sv.description,
      name: sv.title,
      duration: sv.duration,
      estimatedDate: sv.uploadDate,
      imgUrl: sv.thumbnails.last.url.toString(),
    );
  }

  factory Video.fromExpl(yt_expl.Video v) {
    return Video(
      entityId: v.id.value,
      description: v.description,
      channelId: v.channelId.value,
      name: v.title,
      engagement: v.engagement,
      duration: v.isLive ? "Live" : formatDuration(v.duration!),
      realDate: v.publishDate,
      imgUrl: v.thumbnails.highResUrl,
    );
  }
}
