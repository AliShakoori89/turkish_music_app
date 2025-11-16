import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shaky_animated_listview/widgets/animated_listview.dart';
import '../../../../Singer_Page/Presentation/Component/artist_shimmer_container.dart';
import '../../../../../Core/Utils/widgets/title.dart';
import '../../../../../Core/Utils/widgets/under_image_singar_and_song_name.dart';
import '../../../../Singer_Page/Data/singer_model.dart';
import '../../../../Singer_Page/Presentation/Bloc/singer_bloc/bloc.dart';
import '../../../../Singer_Page/Presentation/Bloc/singer_bloc/event.dart';
import '../../../../Singer_Page/Presentation/Bloc/singer_bloc/state.dart';
import '../../../../Singer_Page/Presentation/singer_page.dart';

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
            height: MediaQuery.of(context).size.height * 0.15,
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
                    context.push(
                      "/"+SingerPage.routeName, // The path defined in GoRouter
                      extra: artistList[index], // Pass the artistDetail via extra
                    );
                  },
                  child: SizedBox(
                    width: 70,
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
    });
  }
}
