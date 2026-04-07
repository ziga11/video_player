import 'package:flutter/material.dart';
import 'package:free_video_player/shared/domain/entity.dart';
import 'package:free_video_player/shared/presentation/listing.dart';
import 'package:free_video_player/shared/presentation/search_bar.dart';
import 'package:free_video_player/src/video/presentation/widgets/video.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

class SearchResultsPage extends StatefulWidget {
  final List<SearchList> searchList;
  const SearchResultsPage({required this.searchList, super.key});

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  int page = 0;
  late ValueNotifier<SearchList> searchResults = ValueNotifier(
    widget.searchList[page],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Row(children: [Search()])),
      body: Column(
        children: [
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: searchResults,
              builder: (context, searchList, _) {
                return ListView.builder(
                  itemCount: searchList.length,
                  itemBuilder: (context, index) {
                    final explResult = searchList[index];

                    return ListingTile(entity: Entity.fromSearch(explResult));
                  },
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                color: page == 0
                    ? Theme.of(context).disabledColor
                    : Theme.of(context).primaryColorLight,
                onPressed: () async {
                  if (page == 0) return;
                  final newSearchList = widget.searchList[page - 1];
                  searchResults.value = newSearchList;
                  setState(() => page--);
                },
                icon: Icon(Icons.arrow_back_rounded),
              ),
              Text("$page"),
              IconButton(
                color: searchResults.value.isEmpty
                    ? Theme.of(context).disabledColor
                    : Theme.of(context).primaryColorLight,
                onPressed: () async {
                  final newSearchList = await widget.searchList[page]
                      .nextPage();

                  if (newSearchList == null || newSearchList.isEmpty) {
                    return;
                  }

                  widget.searchList.add(newSearchList);
                  searchResults.value = newSearchList;
                  setState(() => page++);
                },
                icon: Icon(
                  Icons.arrow_forward_rounded,
                ), // Fixed your icon here too!
              ),
            ],
          ),
          VideoWidget(),
        ],
      ),
    );
  }
}
