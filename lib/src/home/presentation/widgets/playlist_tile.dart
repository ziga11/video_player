import 'package:flutter/material.dart';
import 'package:free_video_player/shared/domain/playlist.dart';

class PlaylistTile extends StatelessWidget {
  final Playlist entity;
  const PlaylistTile({required this.entity, super.key});

  @override
  Widget build(BuildContext context) {
    final noThumbnailUrl =
        "https://t3.ftcdn.net/jpg/02/68/55/60/360_F_268556012_c1WBaKFN5rjRxR2eyV33znK4qnYeKZjm.jpg";

    return ListTile(
      onTap: () {},
      leading: Image.network(
        entity.imgUrl.isNotEmpty ? entity.imgUrl : noThumbnailUrl,
        width: 120,
        height: 70,
        fit: BoxFit.contain,
      ),
      title: Column(
        children: [
          Text(entity.name, style: TextStyle(fontSize: 15)),
          Row(
            children: [
              Text(entity.date!.toLocal().toString()),
              Spacer(),
              Text("${entity.length} videos"),
            ],
          ),
        ],
      ),
    );
  }
}
