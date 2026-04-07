import 'package:flutter/material.dart';
import 'package:free_video_player/constants/sql.dart';
import 'package:free_video_player/core/setup_locator.dart';
import 'package:free_video_player/shared/presentation/search_bar.dart';
import 'package:free_video_player/src/home/presentation/widgets/playlist_tile.dart';
import 'package:free_video_player/src/video/presentation/widgets/video.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Row(children: [Search()])),
      body: Column(
        children: [
          FutureBuilder(
            future: getIt<DB>().fetchPlaylists(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return CircularProgressIndicator();
              } else if (snapshot.hasError) {
                return Text("Error occurred: ${snapshot.error}");
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Text("No playlists found");
              }
              return ListView.builder(
                itemBuilder: (context, index) {
                  final entity = snapshot.data![index];
                  return PlaylistTile(entity: entity);
                },
              );
            },
          ),
          Spacer(),
          VideoWidget(),
        ],
      ),
    );
  }
}
