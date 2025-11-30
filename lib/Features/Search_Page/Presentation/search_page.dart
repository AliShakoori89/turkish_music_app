import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turkish_music_app/Features/Search_Page/Presentation/Component/album_box.dart';
import 'package:turkish_music_app/Features/Search_Page/Presentation/Component/search_text_field.dart';
import '../../Song_Page/Presentation/Bloc/song_bloc/bloc.dart';
import '../../Song_Page/Presentation/Bloc/song_bloc/event.dart';
import '../../Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';
import '../../Singer_Page/Presentation/Bloc/album_bloc/event.dart';
import 'Component/debouncer.dart';
import 'Component/find_album_box.dart';
import 'Component/find_songs_box.dart';
import 'Component/song_box.dart';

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
  final searchFocus = FocusNode();
  final _scrollController = ScrollController();

  Debouncer debouncer = Debouncer(milliseconds: 500);

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    songCharController.dispose();
    albumCharController.dispose();
    searchFocus.dispose();
    debouncer.reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // ضروری برای AutomaticKeepAliveClientMixin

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
            SearchTextField(songCharController: songCharController ,searchFocus: searchFocus ,debouncer: debouncer, ),
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: Text("Song :"),
            ),
            SongBox(),
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: Text("Album :"),
            ),
            AlbumBox(),
            SizedBox(height: height * 0.09),
          ],
        ),
      ),
    );
  }
}
