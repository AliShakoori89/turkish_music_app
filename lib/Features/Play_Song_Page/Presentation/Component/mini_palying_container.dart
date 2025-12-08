import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:turkish_music_app/Features/Play_Song_Page/Presentation/Component/play_button.dart';
import 'package:turkish_music_app/Features/Play_Song_Page/Domain/mini_playing_container_repository.dart';
import '../../../../Core/Utils/widgets/singer_name_trackName_image.dart';
import '../../../../Core/Utils/widgets/top_arrow_icon.dart';
import '../../Data/song_model.dart';
import '../../play_song_page.dart';
import '../Bloc/play_button_state_bloc/bloc.dart';
import '../Bloc/play_button_state_bloc/event.dart';
import '../Bloc/song_control_bloc/audio_control_bloc.dart';

class MiniPlayingContainer extends StatefulWidget {
  const MiniPlayingContainer({super.key});

  @override
  State<MiniPlayingContainer> createState() => _MiniPlayingContainerState();
}

class _MiniPlayingContainerState extends State<MiniPlayingContainer> {

  final MiniPlayerRepo currentSong = MiniPlayerRepo();
  final bool isMiniPlaying = true;

  @override
  Widget build(BuildContext context) {

    var size = MediaQuery.of(context).size;

    return Align(
      alignment: Alignment.bottomCenter,
      child: StreamBuilder(
          stream: currentSong.getMiniPlayerStream(),
          builder: ((context, snapshot) {

            /// هنوز هیچ آهنگی ذخیره نشده → هیچ چیزی نشون نده
            if (currentSong.song == null) {
              return SizedBox.shrink();
            }

            return Container(
                width: double.infinity,
                height: (size.width / size.height) < 1.5
                    ? size.height / 12
                    : size.height / 7,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.black, Colors.purple, ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    Expanded(
                        flex: 1,
                        child: const TopArrow()),
                    Expanded(
                      flex: 15,
                      child: Container(
                        margin: EdgeInsets.only(left: 20, right: 20),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              flex: 3,
                              child: InkWell(
                                onTap: () {

                                  BlocProvider.of<AudioControlBloc>(context).add(ResumeSongEvent());
                                  BlocProvider.of<PlayButtonStateBloc>(context).add(SetPlayButtonStateEvent(playButtonState: true));

                                  SongDataModel songDataModel = SongDataModel(
                                      id : currentSong.song!.songID,
                                      name: currentSong.song!.songName,
                                      imageSource: currentSong.song!.songImagePath,
                                      fileSource: currentSong.song!.songFilePath,
                                      minute: currentSong.song!.minute,
                                      second: currentSong.song!.second,
                                      singerName: currentSong.song!.songsSingerName,
                                      album: null,
                                      albumId: currentSong.song!.albumID,
                                      categories: null,
                                      translation: currentSong.song!.translation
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
                                      'pageName': 'miniPlayingContainer',
                                      'albumSongList': currentSong.song!.songList,
                                      'songDataModel': songDataModel,
                                      'categoryID': currentSong.song!.categoryID,
                                      'translation' : songDataModel.translation ?? '',
                                      'isMiniPlaying': true
                                    },
                                  );

                                },
                                child: SingerNameTrackNameImage(
                                  songName: currentSong.song!.songName ?? "",
                                  singerName: currentSong.song!.songsSingerName ?? "",
                                  imagePath: currentSong.song!.songImagePath ?? "",
                                  align: MainAxisAlignment.start,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: PlayButton(),
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                )

            );
          }
          )
      ),
    );
  }
}
