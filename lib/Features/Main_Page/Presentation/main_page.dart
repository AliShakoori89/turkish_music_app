import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turkish_music_app/Features/Main_Page/Presentation/Component/custom_vertical_nav_bar.dart';
import 'package:turkish_music_app/Features/Play_Song_Page/Domain/mini_playing_container_repository.dart';
import 'package:vertical_nav_bar/vertical_nav_bar.dart';
import '../../Home_Page/Presentation/home_page.dart';
import '../../New_Song_Page/Presentation/Bloc/new_song_bloc/bloc.dart';
import '../../New_Song_Page/Presentation/Bloc/new_song_bloc/event.dart';
import '../../Play_Song_Page/Presentation/Component/mini_palying_container.dart';
import '../../Profile_Page/Presentation/profile_page.dart';
import '../../Search_Page/Presentation/search_page.dart';
import '../../Song_Page/Presentation/song_page.dart';

class MainPage extends StatefulWidget {

  static String routeName = "MainPage";

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {

  int currentRoute = 0;
  IconData? icon;

  @override
  void initState() {
    super.initState();
    MiniPlayerRepo().loadLastSong();
    BlocProvider.of<NewSongBloc>(context).add(GetAllNewSongEvent());
  }

  @override
  Widget build(BuildContext context) {

    return WillPopScope(
      onWillPop: (){
        exit(0);
      },
      child: Scaffold(
          body: SizedBox(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: Stack(
              children: [
                IndexedStack(
                  index: currentRoute,
                  children: [
                    HomePage(),
                    ProfilePage(),
                    MusicPage(),
                    SearchPage(),
                  ],
                ),

                /// nav bar
                CustomVerticalNavBar(currentRoute: currentRoute,
                  onItemSelected: (index) {
                    setState(() {
                      currentRoute = index;
                    });
                  },
                ),

                MiniPlayingContainer()
              ],
            ),
          )),
    )
    ;
  }
}