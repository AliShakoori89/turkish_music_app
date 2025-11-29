import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Home_Page/Presentation/home_page.dart';
import '../../New_Song_Page/Presentation/Bloc/new_song_bloc/bloc.dart';
import '../../New_Song_Page/Presentation/Bloc/new_song_bloc/event.dart';
import '../../Play_Song_Page/Presentation/Component/mini_palying_container.dart';
import '../../Play_Song_Page/Domain/mini_playing_container_repository.dart';
import '../../Profile_Page/Presentation/profile_page.dart';
import '../../Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/bloc.dart';
import '../../Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/event.dart';
import '../../Search_Page/Presentation/search_page.dart';
import '../../Song_Page/Presentation/song_page.dart';
import 'Component/custom_vertical_nav_bar.dart';

class MainPage extends StatefulWidget {
  static const routeName = "MainPage";

  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int currentRoute = 0;

  @override
  void initState() {
    super.initState();
    MiniPlayerRepo().loadLastSong();
    BlocProvider.of<NewSongBloc>(context).add(GetAllNewSongEvent());
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        exit(0);
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            IndexedStack(
              index: currentRoute,
              children: [
                const HomePage(key: PageStorageKey('HomePage')),
                const ProfilePage(key: PageStorageKey('ProfilePage')),
                SongPage(key: const PageStorageKey('SongPage')),
                const SearchPage(key: PageStorageKey('SearchPage')),
              ],
            ),
            CustomVerticalNavBar(
              currentRoute: currentRoute,
              onItemSelected: (index) {
                setState(() {
                  currentRoute = index;
                });

                // هر بار که به تب SongPage (Recently Playlist) میری، دوباره فچ کن
                if (index == 2) { // یا هر اندیسی که SongPage هست
                  context.read<RecentlyPlaySongBloc>().add(GetAllPlayedSongsEvent());
                }
              },
            ),
            MiniPlayingContainer(),
          ],
        ),
      ),
    );
  }
}
