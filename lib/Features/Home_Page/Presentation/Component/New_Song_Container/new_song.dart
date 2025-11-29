import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../Play_Song_Page/Presentation/Bloc/play_button_state_bloc/bloc.dart';
import '../../../../Play_Song_Page/Presentation/Bloc/play_button_state_bloc/event.dart';
import '../custom_error_text.dart';
import 'new_music_shimmer_container.dart';
import '../../../../New_Song_Page/Data/new-song_model.dart';
import '../../../../New_Song_Page/Presentation/Bloc/new_song_bloc/bloc.dart';
import '../../../../New_Song_Page/Presentation/Bloc/new_song_bloc/event.dart';
import '../../../../New_Song_Page/Presentation/Bloc/new_song_bloc/state.dart';
import '../../../../Play_Song_Page/Data/song_model.dart';
import '../../../../Play_Song_Page/play_song_page.dart';
import '../../../../Singer_Page/Data/album_model.dart';

class NewSong extends StatefulWidget {

  @override
  State<NewSong> createState() => _NewSongState();
}

class _NewSongState extends State<NewSong>{

  @override
  void initState() {
    BlocProvider.of<NewSongBloc>(context).add(GetNewSongEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    double width = MediaQuery.of(context).size.width;
    Orientation orientation = MediaQuery.of(context).orientation;

    return BlocBuilder<NewSongBloc, NewSongState>(builder: (context, state) {

      List<NewSongDataModel> newSong = state.newSong;

      print(width);

      if(state.status.isLoading){
        return NewSongShimmerContainer();
      }else if(state.status.isSuccess){
        return Padding(
            padding: const EdgeInsets.only(top: 10),
            child: CarouselSlider(
                options: CarouselOptions(
                  height: 200,
                  // height: orientation == Orientation.portrait
                  //     ? 200
                  //     : width < 700
                  //     ? 400
                  //     : width < 900
                  //     ? 500
                  //     : 200,
                  viewportFraction:
                  orientation == Orientation.portrait ? width < 700 ? 0.7 : 0.3 : 0.3,
                  enlargeStrategy: CenterPageEnlargeStrategy.zoom,
                  clipBehavior: Clip. hardEdge,
                  autoPlay: false,
                  enlargeCenterPage: true,
                  pageSnapping: true,
                  autoPlayInterval: const Duration(seconds: 10),
                  autoPlayAnimationDuration: const Duration(milliseconds: 2000),
                  autoPlayCurve: Curves.fastOutSlowIn,
                  pauseAutoPlayOnTouch: true,
                  onPageChanged: (index, reason) {
                    setState(() {});
                  },
                ),
                items: List.generate(newSong.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      onTap: () {

                        // context
                        //     .read<PlayButtonStateBloc>()
                        //     .add(SetPlayButtonStateEvent(playButtonState: true));

                        SongDataModel songDataModel = SongDataModel(
                            id: state.newSong[index].id,
                            name: state.newSong[index].name,
                            imageSource: state.newSong[index].imageSource,
                            fileSource: state.newSong[index].fileSource,
                            minute: state.newSong[index].minute,
                            second: state.newSong[index].second,
                            singerName: state.newSong[index].singerName,
                            album: null,
                            albumId: state.newSong[index].albumId,
                            categories: null,
                            translation: state.newSong[index].translation
                        );

                        context.push(
                          '/' + PlaySongPage.routeName,
                          extra: {
                            'songName': songDataModel.name,
                            'songFile': songDataModel.fileSource,
                            'songID': songDataModel.id!,
                            'singerName': songDataModel.singerName,
                            'songImage': songDataModel.imageSource,
                            'albumID': songDataModel.albumId!,
                            'pageName': "NewSong",
                            'albumSongList': state.newSong
                                .map((categoryMusic) =>
                                AlbumDataMusicModel.fromNewSongDataModel(
                                    categoryMusic))
                                .toList(),
                            'songDataModel': songDataModel,
                            'categoryID': 0,
                            'translation': songDataModel.translation  ?? '',
                            'isMiniPlaying': false
                          },
                        );
                      },
                      child: CachedNetworkImage(
                        imageUrl: newSong[index].imageSource!,
                        imageBuilder: (context, imageProvider) => Container(
                            width: orientation == Orientation.portrait
                                ? null
                                : MediaQuery.of(context).size.width / 2,
                            decoration: BoxDecoration(
                                border: Border.all(
                                    width: 1,
                                    color: Colors.purple.withValues(alpha: 0.5),
                                    strokeAlign: BorderSide.strokeAlignOutside),
                                borderRadius: BorderRadius.circular(25.0),
                                image: DecorationImage(
                                    filterQuality: FilterQuality.low,
                                    image: NetworkImage(newSong[index].imageSource!),
                                    colorFilter: ColorFilter.mode(Colors.grey, BlendMode.multiply),
                                    fit: BoxFit.fitWidth)),
                            child: CachedNetworkImage(
                                imageUrl: newSong[index].imageSource!,
                                imageBuilder: (context, imageProvider) =>
                                    Container(
                                      decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(25.0),
                                          image: DecorationImage(
                                            image: NetworkImage(
                                                newSong[index].imageSource!),
                                            fit: BoxFit.contain,
                                          )),
                                    ))),
                        placeholder: (context, url) => NewSongShimmerContainer(),
                        errorWidget: (context, url, error) => Icon(Icons.error),
                      ),
                    ),
                  );
                })));
      }else if(state.status.isError) {
        return CustomErrorText();
      }else{
        return NewSongShimmerContainer();
      }
    });
  }
}
