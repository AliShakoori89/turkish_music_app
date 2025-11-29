import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shaky_animated_listview/widgets/animated_listview.dart';
import 'package:shimmer/shimmer.dart';
import 'package:turkish_music_app/Features/Home_Page/Presentation/Component/Singer_Container/singer_shimmer_container.dart';
import '../../../../Play_Song_Page/Presentation/Bloc/play_button_state_bloc/bloc.dart';
import '../../../../Play_Song_Page/Presentation/Bloc/play_button_state_bloc/event.dart';
import '../../../../Singer_Page/Presentation/Component/artist_shimmer_container.dart';
import '../../../../../Core/Utils/widgets/title.dart';
import '../../../../../Core/Utils/widgets/under_image_singar_and_song_name.dart';
import '../../../../Singer_Page/Data/singer_model.dart';
import '../../../../Singer_Page/Presentation/Bloc/singer_bloc/bloc.dart';
import '../../../../Singer_Page/Presentation/Bloc/singer_bloc/event.dart';
import '../../../../Singer_Page/Presentation/Bloc/singer_bloc/state.dart';
import '../../../../Singer_Page/Presentation/singer_page.dart';
import '../custom_error_text.dart';

class SingerContainer extends StatefulWidget {

  @override
  State<SingerContainer> createState() => _SingerContainerState();
}

class _SingerContainerState extends State<SingerContainer> {

  @override
  void initState() {
    final singerBloc = BlocProvider.of<SingerBloc>(context);
    singerBloc.add(GetFamousSingerEvent());
    singerBloc.add(GetAllSingerNameEvent());
    singerBloc.add(GetAllSingerEvent());
    super.initState();
  }
  @override
  Widget build(BuildContext context) {

    return BlocBuilder<SingerBloc, SingerState>(builder: (context, state) {

      List<SingerDataModel> artistList = state.famousSinger;
      List<SingerDataModel> allSinger = state.allSinger;
      List<String> allSingerName = state.allSingerName;

      Orientation orientation = MediaQuery.of(context).orientation;

      if(state.status.isLoading){
        return SingerShimmerContainer();
      }else if(state.status.isSuccess){
        return Column(
          children: [
            const SizedBox(
              height: 10,
            ),
            TitleText(
              title: "Singer",
              haveSeeAll: true,
              allSinger: allSinger,
              allSingerName: allSingerName,
            ),
            const SizedBox(
              height: 10,
            ),
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: 2,
                  vertical: 10),
              height: orientation == Orientation.portrait
                  ? 120
                  : 150,
              width: double.infinity,
              child: AnimatedListView(
                duration: 100,
                scrollDirection: Axis.horizontal,
                cacheExtent: 1000,
                children: List.generate(artistList.length, (index) {
                  return InkWell(
                    customBorder: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    onTap: () {

                      // context
                      //     .read<PlayButtonStateBloc>()
                      //     .add(SetPlayButtonStateEvent(playButtonState: true));

                      context.push(
                        "/"+SingerPage.routeName, // The path defined in GoRouter
                        extra: artistList[index], // Pass the artistDetail via extra
                      );
                    },
                    child: SizedBox(
                      width: orientation == Orientation.portrait ? 80 : 120,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: CachedNetworkImage(
                              imageUrl: artistList[index].imageSource,
                              imageBuilder: (context, imageProvider) => Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        width: 1,
                                        color: Colors.purple.withValues(alpha: 0.5),
                                        strokeAlign: BorderSide.strokeAlignOutside),
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                        image: NetworkImage(artistList[index].imageSource),
                                        fit: BoxFit.fitWidth
                                    )),
                              ),
                              placeholder: (context, url) => ArtistShimmerContainer(shimmerLength: artistList.length,),
                              errorWidget: (context, url, error) => Icon(Icons.error),
                            ),
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Expanded(
                            flex: 1,
                            child: UnderImageSingerAndSongName(
                                singerName: artistList[index].name,
                                isArtist: false),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            )
          ],
        );
      }else if(state.status.isError){
        return CustomErrorText();
      }
      return SingerShimmerContainer();
    });
  }
}
