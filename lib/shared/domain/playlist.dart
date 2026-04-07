import 'package:free_video_player/shared/domain/entity.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yt_expl;

class Playlist extends Entity {
  String? author;
  DateTime? date;
  yt_expl.Engagement? engagement;
  int length;

  Playlist({
    super.id,
    required super.entityId,
    required super.name,
    required super.imgUrl,
    this.author,
    this.date,
    this.engagement,
    required this.length,
  });

  factory Playlist.fromMap(Map<String, dynamic> map) {
    return Playlist(
      id: map["id"],
      entityId: map["playlist_id"],
      name: map["name"],
      author: map["author"],
      imgUrl: map["img_url"],
      length: map["length"] ?? 0,
      date: map["date"] != null
          ? DateTime.tryParse(map["date"].toString())
          : null,
    );
  }

  factory Playlist.fromSearch(yt_expl.SearchPlaylist sp) {
    return Playlist(
      entityId: sp.id.value,
      name: sp.title,
      imgUrl: sp.thumbnails.last.url.toString(),
      length: sp.videoCount,
    );
  }

  factory Playlist.fromExpl(yt_expl.Playlist p) {
    return Playlist(
      entityId: p.id.value,
      name: p.title,
      imgUrl: p.thumbnails.highResUrl,
      length: p.videoCount ?? 0,
      engagement: p.engagement,
      author: p.author,
    );
  }
}
