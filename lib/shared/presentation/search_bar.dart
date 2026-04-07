import 'package:flutter/material.dart';
import 'package:free_video_player/core/setup_locator.dart';
import 'package:free_video_player/src/home/presentation/search_results_page.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

class Search extends StatefulWidget {
  const Search({super.key});

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  final key = GlobalKey();
  final TextEditingController controller = getIt<TextEditingController>();

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: SizedBox(
          height: 45,
          child: SearchBar(
            controller: controller,
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
            ),
            padding: const WidgetStatePropertyAll<EdgeInsets>(
              EdgeInsets.symmetric(horizontal: 16.0),
            ),
            trailing: [
              IconButton(
                icon: Icon(Icons.search),
                onPressed: () async {
                  if (controller.text.trim() == "") return;
                  final navigator = Navigator.of(context);
                  final yt = getIt<YoutubeExplode>();
                  SearchList list = await yt.search.searchContent(
                    controller.text,
                  );
                  navigator.push(
                    MaterialPageRoute(
                      builder: (_) => SearchResultsPage(searchList: [list]),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
