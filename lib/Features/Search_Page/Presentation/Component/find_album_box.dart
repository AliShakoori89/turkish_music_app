import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shaky_animated_listview/widgets/animated_listview.dart';

import '../../../../Core/Utils/widgets/custom_indicator.dart';
import '../../../../Core/Utils/widgets/song_card.dart';
import '../../../Play_Song_Page/Data/song_model.dart';
import '../../../Play_Song_Page/play_song_page.dart';
import '../../../Singer_Page/Data/album_model.dart';
import '../../../Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';
import '../../../Singer_Page/Presentation/Bloc/album_bloc/state.dart';

class FindAlbumBox extends StatelessWidget {
  const FindAlbumBox({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AlbumBloc, AlbumState>(
        builder: (context, state) {

          Orientation orientation = MediaQuery.of(context).orientation;
          List<AlbumDataModel> allAlbum = state.allAlbum;

          if(state.status.isLoading){
            return CustomIndicator();
          } else if(state.status.isSuccess){
            return allAlbum.isNotEmpty
                ? Container(
              margin: EdgeInsets.only(
                  left: 10,
                  right: 10,
                  top: 10
              ),
              child: AnimatedListView(
                scrollDirection: Axis.vertical,
                children: List.generate(
                    allAlbum.length,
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
                                color: Colors.purple
                                    .withValues(alpha: 0.5),)
                            ]),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment
                              .spaceBetween,
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Flexible(
                              flex: 10,
                              child: SizedBox(
                                width: double.infinity,
                                height: orientation ==
                                    Orientation
                                        .portrait
                                    ? MediaQuery.of(
                                    context)
                                    .size
                                    .height *
                                    0.08
                                    : 50,
                                child: InkWell(
                                  onTap: () {

                                    SongDataModel
                                    songDataModel =
                                    SongDataModel(
                                        id: allAlbum[index].musics![0].id,
                                        name: allAlbum[index].musics![0].name,
                                        imageSource: allAlbum[index].imageSource,
                                        fileSource: allAlbum[index].musics![0].fileSource,
                                        minute: allAlbum[index].musics![0].minute,
                                        second: allAlbum[index].musics![0].second,
                                        singerName: allAlbum[index].singer!.name,
                                        album: null,
                                        albumId: allAlbum[index].id,
                                        categories: <SongDataCategoriesModel>[
                                          SongDataCategoriesModel(
                                              creationDate: '',
                                              id: 0,
                                              imageSource: '',
                                              musics: [],
                                              title: '')
                                        ],
                                        translation: allAlbum[index].musics![0].translation
                                    );

                                    context.push('/' + PlaySongPage.routeName,
                                      extra: {
                                        'songName': songDataModel.name,
                                        'songFile': songDataModel.fileSource,
                                        'songID': songDataModel.id!,
                                        'singerName': songDataModel.singerName,
                                        'songImage': allAlbum[index].imageSource,
                                        'albumID': songDataModel.albumId!,
                                        'pageName': "SearchPage",
                                        'albumSongList': allAlbum[index].musics!,
                                        'songDataModel': songDataModel,
                                        'categoryID': 0,
                                        'translation': songDataModel.translation  ?? '',
                                        'isMiniPlaying': false
                                      },
                                    );
                                  },
                                  child: SongCard(
                                    songName: state.allAlbum[index].name!,
                                    imgPath: state.allAlbum[index].imageSource ?? "",
                                    singerName: state.allAlbum[index].singer!.name ?? "",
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
