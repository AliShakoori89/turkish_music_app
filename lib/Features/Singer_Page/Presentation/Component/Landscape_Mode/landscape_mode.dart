import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../Play_Song_Page/Data/song_model.dart';
import '../../../../Play_Song_Page/play_song_page.dart';
import '../../../Data/album_model.dart';
import '../../../Data/singer_model.dart';
import '../../Bloc/album_bloc/bloc.dart';
import '../../Bloc/album_bloc/state.dart';
import '../singer_page_shimmer_container.dart';

class LandscapeMode extends StatelessWidget {
  const LandscapeMode({super.key, required this.artistDetail, required this.singerAllAlbum});

  final SingerDataModel artistDetail;
  final List<AlbumDataModel> singerAllAlbum;

  @override
  Widget build(BuildContext context) {

    Size size = MediaQuery.of(context).size;

    return Container(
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
                            singerName: artistDetail.name,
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
                            'singerName': artistDetail.name,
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
  }
}
