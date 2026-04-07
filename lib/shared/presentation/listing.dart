import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:free_video_player/core/setup_locator.dart';
import 'package:free_video_player/shared/data/channel_repository.dart';
import 'package:free_video_player/shared/domain/channel.dart';
import 'package:free_video_player/shared/domain/entity.dart';
import 'package:free_video_player/shared/domain/playlist.dart';
import 'package:free_video_player/shared/domain/video.dart';
import 'package:free_video_player/src/video/application/video_controller.dart';
import 'package:free_video_player/src/video/presentation/video_page.dart';
import 'package:free_video_player/constants/utils.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as expl;

class ListingTile extends StatelessWidget {
  final Entity entity;
  const ListingTile({required this.entity, super.key});

  @override
  Widget build(BuildContext context) {
    final Widget? leading = _buildThumbnail(entity, context);
    Widget? title = _buildTitle(entity, context);
    final controller = getIt<VideoController>();

    if (leading == null) return const SizedBox.shrink();

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      onTap: () async {
        final navigator = Navigator.of(context);
        final modalRoute = ModalRoute.of(context);
        if (entity is Video) {
          expl.Video video = await controller.yt.videos.get(entity.entityId);
          controller.loadVideos([video], 0);

          final currRoute = modalRoute?.settings.name;
          if (currRoute != null && currRoute == VideoPage.route) {
            navigator.pushReplacement(
              MaterialPageRoute(builder: (_) => VideoPage()),
            );
          } else {
            navigator.push(MaterialPageRoute(builder: (_) => VideoPage()));
          }
        }
      },
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: leading,
      ),
      title: title,
    );
  }

  Widget? _buildThumbnail(Entity entity, BuildContext context) {
    return Stack(
      children: [
        Image.network(
          entity.imgUrl,
          width: width(context) * 0.3,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
        ),
        if (entity is Video)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(1),
              color: Colors.black54,
              child: Text(
                entity.duration,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }

  Widget? _buildTitle(Entity entity, BuildContext context) {
    if (entity is Channel) {
      return InkWell(
        onTap: () {
          /*           Navigator.push(context, ) */
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AutoSizeText(
              entity.name,
              maxLines: 2,
              minFontSize: 10,
              maxFontSize: 12,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              entity.description ?? "",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              'Videos: ${entity.videoCount == -1 ? 0 : entity.videoCount}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      );
    }

    if (entity is Video) {
      Future<expl.Channel>? channelFuture = getIt<ChannelRepository>()
          .getChannel(entity.channelId);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AutoSizeText(
            entity.name,
            maxLines: 2,
            minFontSize: 10,
            maxFontSize: 14,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.left,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          FutureBuilder(
            future: channelFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return CircularProgressIndicator();
              }
              if (snapshot.hasError) {
                return Text("Error occurred ${snapshot.error}");
              }
              if (!snapshot.hasData) {
                return Text("No data");
              }

              final channel = snapshot.data!;

              return Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.network(
                      channel.logoUrl,
                      width: 20,
                      height: 20,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: AutoSizeText(
                        channel.title,
                        maxLines: 2,
                        maxFontSize: 12,
                        minFontSize: 10,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 4),
          Text(
            entity.description,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );
    }

    if (entity is Playlist) return Text(entity.name);

    return null;
  }
}
