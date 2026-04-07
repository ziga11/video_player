import 'package:free_video_player/shared/domain/entity.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yt_expl;

class Channel extends Entity {
  int? videoCount;
  int? subscribers;
  String? description;
  String? bannerUrl;
  String? joinDate;
  List<Uri>? channelLinks;

  Channel({
    super.id,
    required super.name,
    required super.imgUrl,
    required super.entityId,
    this.description,
    this.videoCount,
    this.subscribers,
    this.bannerUrl,
    this.joinDate,
    this.channelLinks,
  });

  factory Channel.fromSearch(yt_expl.SearchChannel sc) {
    return Channel(
      entityId: sc.id.value,
      name: sc.name,
      imgUrl: sc.thumbnails.last.url.toString(),
      videoCount: sc.videoCount,
      description: sc.description,
    );
  }

  factory Channel.fromExpl(yt_expl.Channel c) {
    return Channel(
      entityId: c.id.value,
      name: c.title,
      bannerUrl: c.bannerUrl,
      imgUrl: c.logoUrl,
      subscribers: c.subscribersCount,
    );
  }

  void update(yt_expl.Channel c, yt_expl.ChannelAbout? metadata) async {
    subscribers = c.subscribersCount;
    bannerUrl = c.bannerUrl;

    if (metadata == null) return;
    description = metadata.description;
    joinDate = metadata.joinDate;
    channelLinks = metadata.channelLinks.map((e) => e.url).toList();
  }
}
