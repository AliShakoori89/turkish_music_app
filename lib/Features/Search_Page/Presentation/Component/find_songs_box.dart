import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shaky_animated_listview/widgets/animated_listview.dart';

import '../../../../Core/Utils/widgets/custom_indicator.dart';
import '../../../../Core/Utils/widgets/song_card.dart';
import '../../../Play_Song_Page/Data/song_model.dart';
import '../../../Play_Song_Page/play_song_page.dart';
import '../../../Singer_Page/Data/album_model.dart';
import '../../../Song_Page/Presentation/Bloc/song_bloc/bloc.dart';
import '../../../Song_Page/Presentation/Bloc/song_bloc/state.dart';

class FindSongsBox extends StatelessWidget {
  const FindSongsBox({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SongBloc, SongState>(
        builder: (context, state) {

          Orientation orientation = MediaQuery.of(context).orientation;
          List<SongDataModel> allSong = state.allSongList;

          if(state.status.isLoading){
            return CustomIndicator();
          } else if(state.status.isSuccess){
            return allSong.isNotEmpty
                ? Container(
              margin: EdgeInsets.only(
                  left: 10, right: 10, top: 10),
              child: AnimatedListView(
                scrollDirection: Axis.vertical,
                children: List.generate(
                    allSong.length,
                        (index) => GestureDetector(
                      child: Container(
                        decoration: BoxDecoration(
                            borderRadius:
                            BorderRadius.circular(
                                20.0),
                            color: Colors.black87,
                            boxShadow: [
                              BoxShadow(
                                offset: Offset(0, 0.5),
                                color: Colors.purple.withValues(alpha: 0.5),)
                            ]),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Flexible(
                              flex: 10,
                              child: SizedBox(
                                width: double.infinity,
                                height: orientation == Orientation.portrait
                                    ? MediaQuery.of(context).size.height * 0.08
                                    : 50,
                                child: InkWell(
                                  onTap: () {

                                    SongDataModel songDataModel = SongDataModel(
                                        id: allSong[index].id,
                                        name: allSong[index].name,
                                        imageSource: allSong[index].imageSource,
                                        fileSource: allSong[index].fileSource,
                                        minute: allSong[index].minute,
                                        second: allSong[index].second,
                                        singerName: allSong[index].singerName,
                                        album: null,
                                        albumId: allSong[index].id,
                                        categories: null,
                                        translation: allSong[index].translation);

                                    context.push('/' + PlaySongPage.routeName,
                                      extra: {
                                        'songName': songDataModel.name,
                                        'songFile': songDataModel.fileSource,
                                        'songID': songDataModel.id!,
                                        'singerName': songDataModel.singerName,
                                        'songImage': songDataModel.imageSource!,
                                        'albumID': songDataModel.albumId!,
                                        'pageName': "SearchPage",
                                        'albumSongList': <AlbumDataMusicModel>[],
                                        'songDataModel': songDataModel,
                                        'categoryID': 0,
                                        'translation': songDataModel.translation  ?? '',
                                        'isMiniPlaying': false
                                      },
                                    );
                                  },
                                  child: SongCard(
                                    songName: allSong[index].name!,
                                    imgPath: allSong[index].imageSource ?? "",
                                    singerName: allSong[index].singerName ?? "",
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
              ),
            )
                : Container();
          }else if(state.status.isError){
            return Container();
          }

          return Container();

        });
  }
}
