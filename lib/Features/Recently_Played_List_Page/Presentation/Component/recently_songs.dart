import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shaky_animated_listview/widgets/animated_listview.dart';
import '../../../../Core/Utils/widgets/song_card.dart';
import '../../../Play_Song_Page/Data/song_model.dart';
import '../../../Play_Song_Page/play_song_page.dart';
import '../Bloc/recently_play_song_bloc/state.dart';
import 'bottom_log.dart';

class RecentlySongs extends StatelessWidget {
  const RecentlySongs({super.key, required this.state});

  final RecentlyPlaySongState state;

  @override
  Widget build(BuildContext context) {

    Orientation orientation = MediaQuery.of(context).orientation;

    return GestureDetector(
      child: AnimatedListView(
        scrollDirection: Axis.vertical,
        children: List.generate(
            state.allRecentlySongs.length,
                (index) => GestureDetector(
                child: Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.0),
                      color: Colors.black87,
                      boxShadow: [
                        BoxShadow(
                          offset: Offset(0, 0.5),
                          color: Colors.purple.withValues(alpha: 0.5),
                        )
                      ]
                  ),
                  child: Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        flex: 10,
                        child: SizedBox(
                          width: double.infinity,
                          height: orientation == Orientation.portrait
                              ? MediaQuery.of(context).size.height * 0.08
                              : 50,
                          child: SongCard(
                            songName: state.allRecentlySongs[index].name!,
                            imgPath: state.allRecentlySongs[index].imageSource!,
                            singerName: state.allRecentlySongs[index].singerName ?? "",),
                        ),
                      ),
                      Flexible(
                        flex: 1,
                        child: IconButton(
                            onPressed: () => BottomDialog(
                                songImage: state.allRecentlySongs[index].imageSource!,
                                singerName: state.allRecentlySongs[index].name!,
                                songName: state.allRecentlySongs[index].singerName!,
                                orientation: orientation
                            ).showBottomDialog(context),
                            icon: const Icon(Icons.more_vert, size: 20,
                            )),
                      )
                    ],
                  ),
                ),
                onTap: (){

                  SongDataModel songDataModel = SongDataModel(
                      id : state.allRecentlySongs[index].id,
                      name: state.allRecentlySongs[index].name,
                      imageSource: state.allRecentlySongs[index].imageSource,
                      fileSource: state.allRecentlySongs[index].fileSource,
                      minute: state.allRecentlySongs[index].minute,
                      second: state.allRecentlySongs[index].second,
                      singerName: state.allRecentlySongs[index].singerName,
                      album: null,
                      albumId: state.allRecentlySongs[index].albumId,
                      categories: null,
                      translation: state.allRecentlySongs[index].translation
                  );

                  context.push(
                    '/'+PlaySongPage.routeName,
                    extra: {
                      'songName': songDataModel.name,
                      'songFile': songDataModel.fileSource,
                      'songID': songDataModel.id!,
                      'singerName': songDataModel.singerName,
                      'songImage': songDataModel.imageSource!,
                      'albumID': songDataModel.albumId!,
                      'pageName': "RecentlyPlaylist",
                      'albumSongList': state.allRecentlySongs,
                      'songDataModel': songDataModel,
                      'categoryID': 0,
                      'translation': songDataModel.translation  ?? '',
                      'isMiniPlaying': false
                    },
                  );
                })),
      ),
    );
  }
}
