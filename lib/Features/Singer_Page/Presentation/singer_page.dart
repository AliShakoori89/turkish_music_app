import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../Core/Utils/widgets/custom_indicator.dart';
import 'Component/singer_page_shimmer_container.dart';
import '../../Main_Page/Presentation/main_page.dart';
import '../../Play_Song_Page/Data/song_model.dart';
import '../../Play_Song_Page/play_song_page.dart';
import '../Data/singer_model.dart';
import 'Bloc/album_bloc/bloc.dart';
import 'Bloc/album_bloc/event.dart';
import 'Bloc/album_bloc/state.dart';

class SingerPage extends StatefulWidget {

  static String routeName = "SingerPage";
  final SingerDataModel artistDetail;

  const SingerPage({Key? key, required this.artistDetail}) : super(key: key);

  @override
  State<SingerPage> createState() => _SingerPageState();
}

class _SingerPageState extends State<SingerPage> {

  @override
  void initState() {
    super.initState();

    // Accessing context in initState using a post-frame callback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      var artistDetail = GoRouterState.of(context).extra! as SingerDataModel;
      BlocProvider.of<AlbumBloc>(context).add(ResetAlbumStateEvent()); // Reset state on navigation.
      BlocProvider.of<AlbumBloc>(context).add(GetSingerAllAlbumEvent(id: artistDetail.id));
    });
  }

  @override
  Widget build(BuildContext context) {

    var artistDetail = GoRouterState.of(context).extra! as SingerDataModel;

    Size size = MediaQuery.of(context).size;
    Orientation orientation = MediaQuery.of(context).orientation;

    return WillPopScope(
      onWillPop: () async {
        context.pop(MainPage.routeName);
        return false;
      },
      child: Scaffold(
          body: BlocBuilder<AlbumBloc, AlbumState>(builder: (context, state) {

            var singerAllAlbum = state.singerAllAlbum;

            if(state.status.isLoading){
              return CustomIndicator();
            }else if(state.status.isSuccess){
              return orientation == Orientation.portrait
                ? Container(
                child: CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      title: Text(artistDetail.name),
                      backgroundColor: Colors.black,
                      expandedHeight: orientation == Orientation.portrait
                          ? MediaQuery.of(context).size.height / 4.2
                          : MediaQuery.of(context).size.height / 1.5,
                      stretch: true,
                      stretchTriggerOffset: 40,
                      pinned: true,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(30),
                        ),
                      ),
                      flexibleSpace: FlexibleSpaceBar(
                          collapseMode: CollapseMode.parallax,
                          background: CachedNetworkImage(
                            placeholderFadeInDuration: Duration(milliseconds: 1),
                            fadeInDuration: Duration(milliseconds: 1),
                            useOldImageOnUrlChange: false,
                            imageUrl: artistDetail.imageSource,
                            imageBuilder: (context, imageProvider) => Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(25),
                                  image: DecorationImage(
                                      image: NetworkImage(
                                        artistDetail.imageSource,
                                      ),
                                      fit: BoxFit.cover
                                  )
                              ),
                              margin: EdgeInsets.only(
                                  left: 50,
                                  right: 50,
                                  top: 40,
                                  bottom: 10
                              ),
                            ),
                            errorWidget: (context, url, error) => Icon(Icons.error),
                          )
                      ),

                    ),
                    SliverGrid(
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: MediaQuery.of(context).size.width / 1.5,
                          mainAxisSpacing: 0.0,
                          crossAxisSpacing: 0.0,
                          childAspectRatio: 1.0,
                          mainAxisExtent: MediaQuery.of(context).size.width / 2),
                      delegate: SliverChildBuilderDelegate((context, index) {

                        if(state.status.isLoading){
                          return SingerPageShimmerContainer();
                        }else if(state.status.isSuccess){
                          return GestureDetector(
                            onTap: (){

                              var path = state.singerAllAlbum[index].musics![0].fileSource!;

                              var newPath = path.replaceAll(" ", "%20");

                              SongDataModel songDataModel = SongDataModel(
                                  id : state.singerAllAlbum[index].musics![0].id,
                                  name: state.singerAllAlbum[index].musics![0].name,
                                  imageSource: state.singerAllAlbum[index].musics![0].imageSource,
                                  fileSource: newPath,
                                  minute: state.singerAllAlbum[index].musics![0].minute,
                                  second: state.singerAllAlbum[index].musics![0].second,
                                  singerName: artistDetail.name,
                                  album: null,
                                  albumId: state.singerAllAlbum[index].id,
                                  categories: null,
                                  translation: state.singerAllAlbum[index].musics![0].translation
                              );

                              context.push(
                                '/'+PlaySongPage.routeName,
                                extra: {
                                  'songName': songDataModel.name,
                                  'songFile': newPath,
                                  'songID': songDataModel.id!,
                                  'singerName': artistDetail.name,
                                  'songImage': state.singerAllAlbum[index].imageSource,
                                  'albumID': songDataModel.albumId!,
                                  'pageName': "SingerPage",
                                  'albumSongList': state.singerAllAlbum[index].musics!,
                                  'songDataModel': songDataModel,
                                  'categoryID': 0,
                                  'translation': songDataModel.translation ?? '',
                                  'isMiniPlaying': false
                                },
                              );
                            },
                            child: Padding(
                              padding: EdgeInsets.only(
                                top: MediaQuery.of(context).size.height * 0.02,
                              ),
                              child: Column(
                                children: [
                                  Flexible(
                                    flex: 5,
                                    child: CachedNetworkImage(
                                      useOldImageOnUrlChange: false,
                                      imageUrl: singerAllAlbum[index]
                                          .imageSource!,
                                      imageBuilder: (context, imageProvider) =>
                                          Container(
                                            width: MediaQuery.of(context).size.width * 0.3,
                                            height: MediaQuery.of(context).size.width * 0.6,
                                            decoration: BoxDecoration(
                                                borderRadius: const BorderRadius.all(Radius.circular(8)),
                                                image: DecorationImage(
                                                  image: NetworkImage(
                                                      singerAllAlbum[index]
                                                          .imageSource!),
                                                  fit: BoxFit.fill,
                                                )
                                            ),
                                          ),
                                      placeholder: (context, url) =>
                                          SingerPageShimmerContainer(),
                                      errorWidget: (context, url, error) =>
                                          Icon(Icons.error),
                                    ),
                                  ),
                                  SizedBox(
                                    height: MediaQuery.of(context).size.width * 0.02,
                                  ),
                                  Flexible(
                                      flex: 1,
                                      child: Text(singerAllAlbum[index].name!,
                                        maxLines: 1,))
                                ],
                              ),
                            ),
                          );
                        }else if(state.status.isError){
                          return Center(child: Text("error"),);
                        }
                        return Container();
                      },
                          childCount: singerAllAlbum.length

                      ),

                    )
                  ],
                ),
              )
                : Container(
                  margin: EdgeInsets.all(15),
                  child: BlocBuilder<AlbumBloc, AlbumState>(
                      builder: (context, state) {
                    var singerAllAlbum = state.singerAllAlbum;
                    return GridView.builder(
                        itemCount: singerAllAlbum.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            crossAxisSpacing: 30,
                            mainAxisSpacing: 10,
                            childAspectRatio: 0.8,
                            mainAxisExtent: size.width / 3),
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              var newPath = state
                                  .singerAllAlbum[index].musics![0].fileSource!
                                  .replaceAll(" ", "%20");

                              SongDataModel songDataModel = SongDataModel(
                                  id: state.singerAllAlbum[index].musics![0].id,
                                  name: state
                                      .singerAllAlbum[index].musics![0].name,
                                  imageSource: state.singerAllAlbum[index]
                                      .musics![0].imageSource,
                                  fileSource: newPath,
                                  minute: state
                                      .singerAllAlbum[index].musics![0].minute,
                                  second: state
                                      .singerAllAlbum[index].musics![0].second,
                                  singerName: widget.artistDetail.name,
                                  album: null,
                                  albumId: state.singerAllAlbum[index].id,
                                  categories: null,
                                  translation: state.singerAllAlbum[index]
                                      .musics![0].translation);

                              context.push(
                                '/' + PlaySongPage.routeName,
                                extra: {
                                  'songName': songDataModel.name,
                                  'songFile': newPath,
                                  'songID': songDataModel.id!,
                                  'singerName': widget.artistDetail.name,
                                  'songImage':
                                      state.singerAllAlbum[index].imageSource,
                                  'albumID': songDataModel.albumId!,
                                  'pageName': "SingerPage",
                                  'albumSongList':
                                      state.singerAllAlbum[index].musics!,
                                  'songDataModel': songDataModel,
                                  'categoryID': 0,
                                  'translation':
                                      songDataModel.translation ?? '',
                                  'isMiniPlaying': false
                                },
                              );
                            },
                            child: Column(
                              children: [
                                Flexible(
                                  flex: 5,
                                  child: CachedNetworkImage(
                                    imageUrl:
                                        singerAllAlbum[index].imageSource!,
                                    imageBuilder: (context, imageProvider) =>
                                        Container(
                                      width: MediaQuery.of(context).size.width *
                                          0.3,
                                      height:
                                          MediaQuery.of(context).size.width *
                                              0.6,
                                      decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(8)),
                                          image: DecorationImage(
                                            image: NetworkImage(
                                                singerAllAlbum[index]
                                                    .imageSource!),
                                            fit: BoxFit.fill,
                                          )),
                                    ),
                                    placeholder: (context, url) =>
                                        SingerPageShimmerContainer(),
                                    errorWidget: (context, url, error) =>
                                        Icon(Icons.error),
                                  ),
                                ),
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.width * 0.02,
                                ),
                                Flexible(
                                    flex: 1,
                                    child: Text(singerAllAlbum[index].name!))
                              ],
                            ),
                          );
                        });
                  }));
            }else if(state.status.isError){
              return Center(
                child: Text(
                  'Can\'t load data. Please try again later !!!',
                  style: TextStyle(
                    color: Colors.grey
                  ),
                ),
              );
            }else{
              return Center(
                child: Text(
                  'Can\'t load data. Please try again later !!!',
                  style: TextStyle(
                      color: Colors.grey
                  ),
                ),
              );
            }
          })
      ),
    );
  }
}
