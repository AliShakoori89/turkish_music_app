import 'dart:ui';
import 'package:flutter/material.dart';
// import 'package:whisper_ggml/whisper_ggml.dart';
import '../../../../data/model/album_model.dart';
import '../../../../data/model/save_song_model.dart';
import '../../play_song_page/play_song_page_component/container_all_songs_list.dart';
import '../../play_song_page/play_song_page_component/download_button.dart';
import '../../play_song_page/play_song_page_component/favorite.dart';
import '../../play_song_page/play_song_page_component/loop_button.dart';
import '../../play_song_page/play_song_page_component/next_button.dart';
import '../../play_song_page/play_song_page_component/play_button.dart';
import '../../play_song_page/play_song_page_component/play_list_button.dart';
import '../../play_song_page/play_song_page_component/previous_button.dart';
import '../../play_song_page/play_song_page_component/progressbar.dart';
import '../../play_song_page/play_song_page_component/repeat_button.dart';
import '../title.dart';

class PortraitPlaySongPage extends StatefulWidget {
  PortraitPlaySongPage({super.key, required this.songName, required this.singerName,
    required this.songID, required this.controller, required this.songFilePath,
    required this.saveSongModel, required this.minute, required this.second,
    required this.songImagePath, required this.albumAllSongsList,
    required this.albumID, required this.categoryID});

  final String songName;
  final String singerName;
  final String songFilePath;
  final String songImagePath;
  final String minute;
  final String second;
  final SaveSongModel saveSongModel;
  final int songID;
  final int albumID;
  final AnimationController controller;
  final int categoryID;
  final List<AlbumDataMusicModel> albumAllSongsList;

  @override
  State<PortraitPlaySongPage> createState() => _PortraitPlaySongPageState();
}

class _PortraitPlaySongPageState extends State<PortraitPlaySongPage> {
  // final model = WhisperModel.tiny;
  //
  // final whisperController = WhisperController();

  // @override
  // void initState(){
  //   _initialize();
  //   super.initState();
  // }
  //
  // void _initialize() async {
  //   print("1111111111111111111111111111111111111111111111111111111111111111111111111111111111");
  //   final result = await whisperController.transcribe(
  //     model: model, /// Selected WhisperModel
  //     audioPath: widget.songFilePath, /// Path to .wav file
  //     lang: 'en', /// Language to transcribe
  //   );
  //   print("222222222222222222222222222222222");
  //   if (result?.transcription.text != null) {
  //     /// Do something with the transcription
  //     print("33333333333333333333333333333333333333");
  //     print(result!.transcription.text);
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomTitle(
                title: "Now Playing",
                heightSize: 50,
              ),
              SizedBox(height: 50,),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.songName,
                        style: TextStyle(
                            fontSize: MediaQuery.of(context).size.height / 60,
                            color: Colors.white),
                      ),
                      Text(
                        widget.singerName,
                        style: TextStyle(
                            fontSize: MediaQuery.of(context).size.height / 70,
                            color: Colors.white60),
                      ),
                    ],
                  ),
                  Spacer(flex: 10,),
                  FavoriteButton(
                    controller: widget.controller,
                    songID: widget.songID,
                  ),
                ],
              ),
              Container(
                height: 500,
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 1,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          DownloadButton(
                              songFilePath: widget.songFilePath,
                              songName: widget.songName,
                              songModel : widget.saveSongModel
                          ),
                          repeatButton()
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 10,
                      child: Progressbar(
                        minute: widget.minute,
                        second: widget.second,
                        songImage: widget.songImagePath,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PreviousButton(
                              albumSongs: widget.albumAllSongsList,
                              songID: widget.songID,
                              singerName: widget.singerName),
                          PlayButton(),
                          NextButton(
                              albumSongs : widget.albumAllSongsList,
                              songID: widget.songID,
                              singerName: widget.singerName,
                          )
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Padding(
                        padding: EdgeInsets.only(
                            left: 15
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            PlayListButton(),
                            loopButton()
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ContainerAllSongsList(
                singerName: widget.singerName,
                categoryAllSongs: widget.albumAllSongsList,
                songName: widget.songName,
                songID: widget.songID,)
            ],
          ),
        )
    );
  }
}
