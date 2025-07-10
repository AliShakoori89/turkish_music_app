import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:overflow_text_animated/overflow_text_animated.dart';
import 'package:turkish_music_app/presentation/const/no_image.dart';
import '../../../../../data/model/album_model.dart';
import '../../../../../data/model/song_model.dart';
import '../../../bloc/play_button_state_bloc/bloc.dart';
import '../../../bloc/play_button_state_bloc/event.dart';
import '../../../bloc/song_control_bloc/audio_control_bloc.dart';
import '../../../const/shimmer_container/playing_page_album_song_list_shimmer.dart';

class ContainerAllSongsList extends StatefulWidget {

  final List<AlbumDataMusicModel> categoryAllSongs;
  final String songName;
  final String singerName;
  final int songID;
  final String translation;


  ContainerAllSongsList({super.key, required this.categoryAllSongs, required this.songName,
    required this.singerName, required this.songID, required this.translation});

  @override
  State<ContainerAllSongsList> createState() => _ContainerAllSongsListState();
}

class _ContainerAllSongsListState extends State<ContainerAllSongsList> with SingleTickerProviderStateMixin {

  late TabController tabController;
  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    return SizedBox(
      height: 500,
      child: Column(
        children: [
          TabBar(
            unselectedLabelColor: Colors.grey,
            labelColor: Colors.red,
            tabs: [
              Tab(
                text: 'Songs List',
              ),
              Tab(
                text: 'Translate',
              )
            ],
            controller: tabController,
            indicatorSize: TabBarIndicatorSize.tab,
          ),
          SizedBox(
            height: 420,
            child: TabBarView(
              controller: tabController,
              children: [
                ListView.builder(
                  itemCount: widget.categoryAllSongs.length,
                  cacheExtent: 1000,
                  shrinkWrap: true,
                  itemBuilder: (BuildContext context, int index) {

                    return InkWell(
                      onTap: (){

                        var path = widget.categoryAllSongs[index].fileSource!;

                        var newPath = path.replaceAll(" ", "%20");

                        SongDataModel songDataModel = SongDataModel(
                          id : widget.categoryAllSongs[index].id,
                          name: widget.categoryAllSongs[index].name,
                          imageSource: widget.categoryAllSongs[index].imageSource,
                          fileSource: newPath,
                          minute: widget.categoryAllSongs[index].minute,
                          second: widget.categoryAllSongs[index].second,
                          singerName: widget.singerName,
                          album: null,
                          albumId: widget.categoryAllSongs[index].albumId,
                          categories: null,
                        );

                        context
                            .read<AudioControlBloc>()
                            .add(PlaySelectedSongEvent(
                          currentSong: songDataModel,
                          currentAlbum: widget.categoryAllSongs,
                        ));

                        context
                            .read<PlayButtonStateBloc>()
                            .add(SetPlayButtonStateEvent(playButtonState: true));

                      },
                      child: Container(
                        decoration: BoxDecoration(
                            color: widget.categoryAllSongs[index].name == widget.songName
                                ? Colors.white30.withValues(alpha: 0.5)
                                : Colors.white30.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(15)
                        ),
                        margin: const EdgeInsets.only(
                          top: 15,
                        ),
                        child: Container(
                          margin: const EdgeInsets.only(
                              right: 20,
                              left: 10
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                flex: 5,
                                child: Row(
                                  children: [
                                    widget.categoryAllSongs.length != 1
                                        ? widget.categoryAllSongs.first.name == widget.categoryAllSongs[1].name &&
                                        widget.categoryAllSongs.first.singerName == widget.categoryAllSongs.last.singerName
                                        ? Container(
                                      height: 50,
                                    )
                                        : Expanded(
                                      flex: 1,
                                      child: Container(
                                        height: 50,
                                        width: 40,
                                        margin: const EdgeInsets.only(right: 5),
                                        child: CachedNetworkImage(
                                            fit: BoxFit.fill,
                                            imageUrl: widget.categoryAllSongs[index].imageSource!,
                                            imageBuilder: (context, imageProvider) =>
                                                Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                    BorderRadius.circular(15),
                                                    image: DecorationImage(
                                                        image: imageProvider,
                                                        fit: BoxFit.fill),
                                                  ),
                                                ),
                                            placeholder: (context, url) =>
                                                PlayingPageAlbumSongListShimmer(),
                                            errorWidget: (context, url, error) => NoImage()),
                                        decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(15),
                                            image: DecorationImage(
                                                image: NetworkImage(
                                                    widget.categoryAllSongs[index]
                                                        .imageSource!),
                                                fit: BoxFit.cover)),
                                      ),
                                    )
                                        : Expanded(
                                      flex: 1,
                                      child: Container(
                                        height: 50,
                                        width: 40,
                                        margin: const EdgeInsets.only(right: 5),
                                        child: CachedNetworkImage(
                                            fit: BoxFit.fill,
                                            imageUrl: widget.categoryAllSongs[index].imageSource!,
                                            imageBuilder: (context, imageProvider) =>
                                                Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                    BorderRadius.circular(15),
                                                    image: DecorationImage(
                                                        image: imageProvider,
                                                        fit: BoxFit.fill),
                                                  ),
                                                ),
                                            placeholder: (context, url) =>
                                                PlayingPageAlbumSongListShimmer(),
                                            errorWidget: (context, url, error) => NoImage()),
                                        decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(15),
                                            image: DecorationImage(
                                                image: NetworkImage(
                                                    widget.categoryAllSongs[index]
                                                        .imageSource!),
                                                fit: BoxFit.cover)),
                                      ),
                                    ) ,
                                    const SizedBox(width: 5,),
                                    widget.categoryAllSongs.length != 2 ?
                                    widget.categoryAllSongs.isNotEmpty &&
                                        widget.categoryAllSongs.first.name != widget.categoryAllSongs[1].name &&
                                        widget.categoryAllSongs.first.name != widget.categoryAllSongs[2].name &&
                                        widget.categoryAllSongs.first.singerName != widget.categoryAllSongs[3].singerName &&
                                        widget.categoryAllSongs.first.singerName != widget.categoryAllSongs.last.singerName
                                        ? Expanded(
                                      flex: 4,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          OverflowTextAnimated(
                                            text: widget.categoryAllSongs[index].name!,
                                            style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold
                                            ),),
                                          Text(widget.categoryAllSongs[index].singerName!,
                                            style: const TextStyle(
                                                fontSize: 14,
                                                color: Colors.white54
                                            ),)
                                        ],
                                      ),
                                    )
                                        : Expanded(
                                      flex: 4,
                                      child: OverflowTextAnimated(
                                        text: widget.categoryAllSongs[index].name!,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold
                                        ),),
                                    )
                                        : Expanded(
                                      flex: 4,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          OverflowTextAnimated(
                                            text: widget.categoryAllSongs[index].name!,
                                            style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold
                                            ),),
                                          Text(widget.categoryAllSongs[index].singerName!,
                                            style: const TextStyle(
                                                fontSize: 14,
                                                color: Colors.white54
                                            ),)
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              widget.categoryAllSongs[index].name == widget.songName
                                  ? Expanded(
                                  flex: 1,
                                  child: SizedBox(
                                      height: 50,
                                      child: Icon(Icons.play_arrow)))
                                  : Expanded(
                                  flex: 1,
                                  child: Container())
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                Center(
                  child: Container(
                    padding: EdgeInsets.all(16),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _parseAndBuildTranslation(widget.translation),
                      ),
                    ),
                  ),
                )
              ],
            ),
          )

        ],
      ),
    );
  }

  List<Widget> _parseAndBuildTranslation(String rawText) {
    // با فرض اینکه هر خط ترکی و فارسی پشت هم اومده و با فاصله جدا شده
    final parts = rawText.split(RegExp(r'(?<=[آ-ی]) (?=[A-Z])')); // جداسازی بین فارسی و ترکی

    List<Widget> widgets = [];

    for (final part in parts) {
      final lines = part.trim().split(RegExp(r'\s{2,}|\n+'));

      for (int i = 0; i < lines.length; i += 2) {
        final turkish = lines[i].trim();
        final persian = (i + 1 < lines.length) ? lines[i + 1].trim() : "";

        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  turkish,
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 4),
                Text(
                  persian,
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
              ],
            ),
          ),
        );
      }
    }

    return widgets;
  }

}
