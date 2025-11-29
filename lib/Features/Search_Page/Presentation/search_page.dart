import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Song_Page/Presentation/Bloc/song_bloc/bloc.dart';
import '../../Song_Page/Presentation/Bloc/song_bloc/event.dart';
import '../../Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';
import '../../Singer_Page/Presentation/Bloc/album_bloc/event.dart';
import 'Component/debouncer.dart';
import 'Component/find_album_box.dart';
import 'Component/find_songs_box.dart';

class SearchPage extends StatefulWidget {
  static const routeName = "SearchPage";

  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage>
    with AutomaticKeepAliveClientMixin {

  final songCharController = TextEditingController();
  final albumCharController = TextEditingController();
  final _searchFocus = FocusNode();
  final _scrollController = ScrollController();

  Debouncer debouncer = Debouncer(milliseconds: 500);

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    songCharController.dispose();
    albumCharController.dispose();
    _searchFocus.dispose();
    debouncer.reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // ضروری برای AutomaticKeepAliveClientMixin

    final orientation = MediaQuery.of(context).orientation;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Search Page',
          style: TextStyle(fontSize: 20),
        ),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
              height: 45,
              child: TextField(
                controller: songCharController,
                focusNode: _searchFocus,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.black,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.black, width: 0.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.purple, width: 1),
                  ),
                  hintText: "Search for Items",
                  prefixIcon: const Icon(Icons.search, color: Colors.white),
                ),
                onChanged: (val) {
                  if (val.trim().isNotEmpty) {
                    debouncer.run(() {
                      BlocProvider.of<SongBloc>(context).add(FetchAllSongsEvent(char: val));
                      BlocProvider.of<AlbumBloc>(context).add(GetAllAlbumEvent(char: val));
                    });
                  }
                },
              ),
            ),
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: Text("Song :"),
            ),
            Container(
              height: orientation == Orientation.portrait
                  ? (height / 2) - 200
                  : MediaQuery.of(context).size.width / 2,
              margin: EdgeInsets.only(
                left: 10,
                right: orientation == Orientation.portrait ? 10 : 100,
                top: 20,
              ),
              decoration: BoxDecoration(border: Border.all(color: Colors.purple)),
              child: const FindSongsBox(),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: Text("Album :"),
            ),
            Container(
              height: orientation == Orientation.portrait
                  ? (height / 2) - 200
                  : MediaQuery.of(context).size.width / 2,
              margin: EdgeInsets.only(
                left: 10,
                right: orientation == Orientation.portrait ? 10 : 100,
                top: 20,
              ),
              decoration: BoxDecoration(border: Border.all(color: Colors.purple)),
              child: const FindAlbumBox(),
            ),
            SizedBox(height: height * 0.09),
          ],
        ),
      ),
    );
  }
}
