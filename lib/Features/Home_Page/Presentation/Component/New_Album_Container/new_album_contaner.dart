import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shaky_animated_listview/widgets/animated_gridview.dart';
import 'package:turkish_music_app/Core/Utils/widgets/title.dart';
import '../../../../Play_Song_Page/Presentation/Bloc/play_button_state_bloc/bloc.dart';
import '../../../../Play_Song_Page/Presentation/Bloc/play_button_state_bloc/event.dart';
import '../New_Song_Container/new_music_shimmer_container.dart';
import '../../../../../Core/Utils/widgets/under_image_singar_and_song_name.dart';
import '../../../../Play_Song_Page/Data/song_model.dart';
import '../../../../Play_Song_Page/play_song_page.dart';
import '../../../../Singer_Page/Data/album_model.dart';
import '../../../../Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';
import '../../../../Singer_Page/Presentation/Bloc/album_bloc/event.dart';
import '../../../../Singer_Page/Presentation/Bloc/album_bloc/state.dart';
import '../custom_error_text.dart';
import 'new_album_shimmer_container.dart';

class NewAlbumContainer extends StatefulWidget {

  @override
  State<NewAlbumContainer> createState() => _NewAlbumContainerState();
}

class _NewAlbumContainerState extends State<NewAlbumContainer> {

  @override
  void initState() {
    BlocProvider.of<AlbumBloc>(context).add(GetNewAlbumEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    Orientation orientation = MediaQuery.of(context).orientation;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(height: 10),
        TitleText(title: "New Album", haveSeeAll: false),
        Padding(
          padding: EdgeInsets.only(
            top: 30,
            left: MediaQuery.of(context).size.width * 0.09,
            right: MediaQuery.of(context).size.width * 0.09,
          ),
          child: BlocBuilder<AlbumBloc, AlbumState>(builder: (context, state) {

            var newAlbum = state.newAlbum;
            var width = MediaQuery.of(context).size.width;

            if(state.status.isLoading){
              return NewAlbumShimmerContainer();
            }else if(state.status.isSuccess){
              return SizedBox(
                height: orientation == Orientation.portrait
                    ? width < 500 ? 300 : 500
                    : 300,
                child: orientation == Orientation.portrait
                    ? AnimatedGridView(
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisExtent: width < 500 ? 150 : 250,
                    crossAxisSpacing: 50,
                    cacheExtent: 1000,
                    children: List.generate(
                        newAlbum.length, (index) {
                      return GestureDetector(
                        onTap: (){

                          // context
                          //     .read<PlayButtonStateBloc>()
                          //     .add(SetPlayButtonStateEvent(playButtonState: true));

                          SongDataModel songDataModel = SongDataModel(
                              id : state.newAlbum[index].musics![0].id,
                              name: state.newAlbum[index].musics![0].name,
                              imageSource: state.newAlbum[index].musics![0].imageSource,
                              fileSource: state.newAlbum[index].musics![0].fileSource,
                              minute: state.newAlbum[index].musics![0].minute,
                              second: state.newAlbum[index].musics![0].second,
                              singerName: state.newAlbum[index].singer!.name,
                              album: null,
                              albumId: state.newAlbum[index].musics![0].id,
                              categories: null,
                              translation: state.newAlbum[index].musics![0].translation
                          );

                          context.push(
                            '/'+PlaySongPage.routeName,
                            extra: {
                              'songName': songDataModel.name,
                              'songFile': songDataModel.fileSource,
                              'songID': songDataModel.id!,
                              'singerName': songDataModel.singerName,
                              'songImage': songDataModel.imageSource,
                              'albumID': songDataModel.albumId!,
                              'pageName': "NewAlbumContainer",
                              'albumSongList': state.newAlbum[index].musics!.map((newAlbum) => AlbumDataMusicModel.fromNewAlbumDataModel(newAlbum))
                                  .toList(),
                              // state.singerAllAlbum.map((newAlbumMusics) => AlbumDataMusicModel.fromCategoryMusicModel(newAlbumMusics))
                              //     .toList(),
                              'songDataModel': songDataModel,
                              'categoryID': 0,
                              'translation': songDataModel.translation  ?? '',
                              'isMiniPlaying': false
                            },
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                                flex: 5,
                                child: CachedNetworkImage(
                                  imageUrl: newAlbum[index].imageSource!,
                                  imageBuilder: (context, imageProvider) => Container(
                                    decoration: BoxDecoration(
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.purple.withValues(alpha: 0.5),
                                            blurRadius: 10.0,
                                          ),
                                        ],
                                        borderRadius: BorderRadius.circular(15),
                                        image: DecorationImage(
                                            image: NetworkImage(newAlbum[index].imageSource!),
                                            fit: BoxFit.fill)),
                                    width: double.infinity,
                                  ),
                                  placeholder: (context, url) => NewSongShimmerContainer(),
                                  errorWidget: (context, url, error) => Icon(Icons.error),
                                )),
                            Expanded(
                              flex: 2,
                              child: UnderImageSingerAndSongName(
                                  singerName: newAlbum[index].singer?.name,
                                  albumName: newAlbum[index].name,
                                  isArtist: true),
                            ),
                          ],
                        ),
                      );
                    }
                    ))
                    : AnimatedGridView(
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 4,
                    mainAxisExtent: 220,
                    crossAxisSpacing: 20,
                    cacheExtent: 1000,
                    children: List.generate(newAlbum.length, (index) {
                      return GestureDetector(
                        onTap: () {

                          var path = state.newAlbum[index].musics![0].fileSource!;

                          var newPath = path.replaceAll(" ", "%20");

                          SongDataModel songDataModel = SongDataModel(
                              id : state.newAlbum[index].musics![0].id,
                              name: state.newAlbum[index].musics![0].name,
                              imageSource: state.newAlbum[index].musics![0].imageSource,
                              fileSource: newPath,
                              minute: state.newAlbum[index].musics![0].minute,
                              second: state.newAlbum[index].musics![0].second,
                              singerName: state.newAlbum[index].singer!.name,
                              album: null,
                              albumId: state.newAlbum[index].musics![0].id,
                              categories: null,
                              translation: state.newAlbum[index].musics![0].translation
                          );

                          context.push(
                            '/'+PlaySongPage.routeName,
                            extra: {
                              'songName': songDataModel.name,
                              'songFile': newPath,
                              'songID': songDataModel.id!,
                              'singerName': songDataModel.singerName,
                              'songImage': songDataModel.imageSource,
                              'albumID': songDataModel.albumId!,
                              'pageName': "NewAlbumContainer",
                              'albumSongList': state.newAlbum[index].musics!.map((newAlbum) => AlbumDataMusicModel.fromNewAlbumDataModel(newAlbum))
                                  .toList(),
                              'songDataModel': songDataModel,
                              'categoryID': 0,
                              'translation': songDataModel.translation  ?? '',
                              'isMiniPlaying': false
                            },
                          );

                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                                flex: 4,
                                child: CachedNetworkImage(
                                  imageUrl: newAlbum[index].imageSource!,
                                  imageBuilder: (context, imageProvider) => Container(
                                    decoration: BoxDecoration(
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.purple
                                                .withValues(alpha: 0.5),
                                            blurRadius: 10.0,
                                          ),
                                        ],
                                        borderRadius:
                                        BorderRadius.circular(15),
                                        image: DecorationImage(
                                            image: NetworkImage(
                                                newAlbum[index]
                                                    .imageSource!),
                                            fit: BoxFit.fill)),
                                    width: double.infinity,
                                  ),
                                  placeholder: (context, url) =>
                                      NewSongShimmerContainer(),
                                  errorWidget: (context, url, error) =>
                                      Icon(Icons.error),
                                )),
                            Expanded(
                              flex: 1,
                              child: UnderImageSingerAndSongName(
                                  singerName: newAlbum[index].singer?.name,
                                  albumName: newAlbum[index].name,
                                  isArtist: true),
                            ),
                          ],
                        ),
                      );
                    })),
              );
            }else if(state.status.isError){
              return CustomErrorText();
            }
            return NewAlbumShimmerContainer();
          })
        ),
        const SizedBox(
          height: 10,
        ),
      ],
    );
  }
}
