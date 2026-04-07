import 'package:free_video_player/core/setup_locator.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as expl;

class ChannelRepository {
  final Map<String, expl.Channel> cache = {};

  Future<expl.Channel> getChannel(String id) async {
    if (cache.containsKey(id)) {
      return cache[id]!;
    }

    final channel = await getIt<expl.YoutubeExplode>().channels.get(id);
    cache[id] = channel;
    return channel;
  }
}
