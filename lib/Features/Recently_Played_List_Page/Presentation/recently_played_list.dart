import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shaky_animated_listview/widgets/animated_listview.dart';
import 'package:turkish_music_app/Features/Recently_Played_List_Page/Presentation/Component/recently_songs.dart';
import '../../../Core/Utils/widgets/custom_divider.dart';
import '../../../Core/Utils/widgets/custom_indicator.dart';
import '../../../Core/Utils/widgets/no_music_widget.dart';
import '../../../Core/Utils/widgets/singer_name_trackName_image.dart';
import '../../../Core/Utils/widgets/song_card.dart';
import '../../../Core/Utils/widgets/song_detail_list.dart';
import '../../Play_Song_Page/Data/song_model.dart';
import '../../Play_Song_Page/play_song_page.dart';
import 'Bloc/recently_play_song_bloc/bloc.dart';
import 'Bloc/recently_play_song_bloc/event.dart';
import 'Bloc/recently_play_song_bloc/state.dart';

class RecentlyPlaylist extends StatefulWidget {

  @override
  State<RecentlyPlaylist> createState() => _RecentlyPlaylistState();
}

class _RecentlyPlaylistState extends State<RecentlyPlaylist> {

  @override
  void initState() {
    BlocProvider.of<RecentlyPlaySongBloc>(context).add(GetAllPlayedSongsEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    return Container(
        margin: EdgeInsets.only(
          left: 10,
          right: 10,
          top: 10,
        ),
        child: BlocBuilder<RecentlyPlaySongBloc , RecentlyPlaySongState>(
          builder: (context, state){

            if(state.status.isLoading){
              return CustomIndicator();
            }
            else if(state.status.isSuccess){

              return state.allRecentlySongs.isNotEmpty
                  ? RecentlySongs(state: state,)
                  : NoMusicWidget();
            }else if(state.status.isError){
              return NoMusicWidget();
            }
            return NoMusicWidget();
          },
        )

    );
  }
}