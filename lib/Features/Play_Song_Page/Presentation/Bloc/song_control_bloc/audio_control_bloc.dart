import 'dart:async';
import 'dart:io';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_music_app/Features/Recently_Played_List_Page/Domain/recently_play_song_repository.dart';
import '../../../../../Core/Utils/helpers/audio_handler.dart';
import '../../../../Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';
import '../../../../Playlist_Page/Presentation/Bloc/play_list_bloc/event.dart';
import '../../../Domain/mini_playing_container_repository.dart';
import '../../../../Singer_Page/Data/album_model.dart';
import '../../../Data/mini_player_model.dart';
import '../../../Data/save_song_model.dart';
import '../../../Data/song_model.dart';
import '../play_button_state_bloc/bloc.dart';
import '../play_button_state_bloc/event.dart';

part 'audio_control_event.dart';
part 'audio_control_state.dart';

enum SongControlStatus { play, pause }

class AudioControlBloc extends Bloc<AudioControlEvent, AudioControlState> {

  List<MediaItem> queue = [];

  List<AlbumDataMusicModel>? _currentAlbum;

  double currentSongIndex = 0;

  RecentlyPlaySongRepository recentlyPlaySongRepository = RecentlyPlaySongRepository();

  SongDataModel? _currentSelectedSong;

  SongDataModel? get currentSelectedSong => _currentSelectedSong;

  Stream<Duration> get positionStream => audioHandler.playbackState
      .map((state) => state.position)
      .distinct();

  StreamSubscription? _audioStream;

  final MyAudioHandler audioHandler;

  MediaItem? _currentMediaItem;

  bool _isHandlingCompletion = false;



  AudioControlBloc({required this.audioHandler}) : super(AudioControlInitial()) {

    _audioStream = audioHandler.playbackState.listen((playbackState) async {
      if (playbackState.processingState == AudioProcessingState.completed) {

        print("playbackState.toString()");
        print(playbackState.repeatMode.toString());
        print("playbackState.toString()");

        // if (playbackState.repeatMode == AudioServiceRepeatMode.none){
        if (_isHandlingCompletion) return;
        _isHandlingCompletion = true;
        add(SongCompletedEvent());

        // بعد از یک لحظه اجازه بده دوباره اجرا بشه
        await Future.delayed(const Duration(milliseconds: 300));
        _isHandlingCompletion = false;
      // }else{
      //     await audioHandler.seek(Duration.zero);
      //     await audioHandler.play();
      //     return;
      //   }
    }});


    on<PlaySongEvent>((event, emit) async {

      _currentSelectedSong = event.currentSong;
      _currentAlbum = event.currentAlbum;
      _playCurrentSong(emit);
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
    });

    on<PlaySelectedSongEvent>((event, emit) async {
      _currentSelectedSong = event.currentSong;
      _currentAlbum = event.currentAlbum;
      _playCurrentSong(emit);
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
      event.playlistBloc.add(SearchSongIDEvent(songID: _currentSelectedSong!.id!));
      event.playButtonStateBloc.add(SetPlayButtonStateEvent(playButtonState: true));
    });

    on<PauseSongEvent>((event, emit) async {
      await audioHandler.pause();
    });

    on<RepeatSongEvent>((event, emit) async {
      await audioHandler.setRepeatMode(AudioServiceRepeatMode.one); // حالت تکرار یک آهنگ
    });

    on<ResumeSongEvent>((event, emit) async {
      await audioHandler.play();
    });

    on<StopRepeatingEvent>((event, emit) async {
      await audioHandler.setRepeatMode(AudioServiceRepeatMode.none);
    });


    on<initialSongEvent>((event, emit) async {
      emit(AudioControlInitial());
    });

    on<SongCompletedEvent>((event, emit) async {

      await _playNextSong(emit);
      await saveCurrentSongData(_currentSelectedSong!);
      await readCurrentSongData();
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
    });

    on<PlayNextSongEvent>((event, emit) async {
      _currentAlbum = event.currentAlbum;
      await _playNextSong(emit);
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
      event.playlistBloc.add(SearchSongIDEvent(songID: _currentSelectedSong!.id!));
      event.playButtonStateBloc.add(SetPlayButtonStateEvent(playButtonState: true));

    });

    on<PlayNextLocalSongEvent>((event, emit) async {
      await _playNextSong(emit);
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
    });

    on<PlayPreviousSongEvent>((event, emit) async {
      _currentAlbum = event.currentAlbum;
      await _playPreviousSong(emit);
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
      event.playlistBloc.add(SearchSongIDEvent(songID: _currentSelectedSong!.id!));
      event.playButtonStateBloc.add(SetPlayButtonStateEvent(playButtonState: true));

    });

    on<PlayPreviousLocalSongEvent>((event, emit) async {
      await _playPreviousSong(emit);
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
    });

    on<AudioPlayDisposeEvent>((event, emit) async {
      await audioHandler.stop();
      emit(AudioPlayedState(songModel: _currentSelectedSong!));
    });

  }

  Future<void> saveCurrentSongData(SongDataModel songDataModel) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('songID', songDataModel.id!);
    await prefs.setInt('albumID', songDataModel.albumId!);
  }

  FutureOr<List> readCurrentSongData() async{
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final int songID = prefs.getInt('songID')!;
    final int albumID = prefs.getInt('albumID')!;
    List requirement = [songID, albumID];
    return requirement;
  }

  Future<void> _playNextSong(Emitter<AudioControlState> emit) async {
    if (_currentAlbum != null && _currentSelectedSong != null) {
      late int? currentIndex = _getCurrentSongIndex(_currentAlbum!, _currentSelectedSong!);
      if(currentIndex! < _currentAlbum!.length-1){
        final nextSong = _currentAlbum![currentIndex+1];
        _currentSelectedSong = _mapAlbumDataMusicModelToSongDataModel(nextSong);

        SaveSongModel saveSongModel = SaveSongModel(
            id: _currentSelectedSong!.id,
            singerName: _currentSelectedSong!.singerName,
            audioFileAlbumId: _currentSelectedSong!.albumId,
            audioFileMin: _currentSelectedSong!.minute,
            audioFilePath: _currentSelectedSong!.fileSource,
            audioFileSec: _currentSelectedSong!.second,
            imageFilePath: _currentSelectedSong!.imageSource,
            songName: _currentSelectedSong!.name,
            translation: _currentSelectedSong!.translation
        );

        MiniPlayerModel song = MiniPlayerModel(
            songID: _currentSelectedSong!.id,
            songName: _currentSelectedSong!.name,
            songsSingerName: _currentSelectedSong!.singerName,
            songImagePath: _currentSelectedSong!.imageSource,
            songFilePath: _currentSelectedSong!.fileSource,
            minute: _currentSelectedSong!.minute,
            second: _currentSelectedSong!.second,
            categoryID: 0,
            albumID: _currentSelectedSong!.albumId,
            songList: _currentAlbum,
            translation: _currentSelectedSong!.translation
        );

        MiniPlayerRepo().saveToMiniPlayer(song);

        await recentlyPlaySongRepository.saveRecentlyPlayedSong(saveSongModel);
        await _playCurrentSong(emit);
        await saveCurrentSongData(_currentSelectedSong!);
        await readCurrentSongData();
      }else{
        currentIndex = 0;
        final nextSong = _currentAlbum![currentIndex];
        _currentSelectedSong = _mapAlbumDataMusicModelToSongDataModel(nextSong);
        SaveSongModel saveSongModel = SaveSongModel(
            id: _currentSelectedSong!.id,
            singerName: _currentSelectedSong!.singerName,
            audioFileAlbumId: _currentSelectedSong!.albumId,
            audioFileMin: _currentSelectedSong!.minute,
            audioFilePath: _currentSelectedSong!.fileSource,
            audioFileSec: _currentSelectedSong!.second,
            imageFilePath: _currentSelectedSong!.imageSource,
            songName: _currentSelectedSong!.name,
            translation: _currentSelectedSong!.translation
        );

        MiniPlayerModel song = MiniPlayerModel(
            songID: _currentSelectedSong!.id,
            songName: _currentSelectedSong!.name,
            songsSingerName: _currentSelectedSong!.singerName,
            songImagePath: _currentSelectedSong!.imageSource,
            songFilePath: _currentSelectedSong!.fileSource,
            minute: _currentSelectedSong!.minute,
            second: _currentSelectedSong!.second,
            categoryID: 0,
            albumID: _currentSelectedSong!.albumId,
            songList: _currentAlbum,
            translation: _currentSelectedSong!.translation
        );

        MiniPlayerRepo().saveToMiniPlayer(song);

        await recentlyPlaySongRepository.saveRecentlyPlayedSong(saveSongModel);
        await _playCurrentSong(emit);
        await saveCurrentSongData(_currentSelectedSong!);
        await readCurrentSongData();
      }
      // }
    }
  }

  Future<void> _playPreviousSong(Emitter<AudioControlState> emit) async {
    if (_currentAlbum != null && _currentSelectedSong != null) {
      late int? currentIndex = _getCurrentSongIndex(_currentAlbum!, _currentSelectedSong!);
      if(currentIndex! > 0){
        final nextSong = _currentAlbum![currentIndex-1];
        _currentSelectedSong = _mapAlbumDataMusicModelToSongDataModel(nextSong);
        SaveSongModel saveSongModel = SaveSongModel(
            id: _currentSelectedSong!.id,
            singerName: _currentSelectedSong!.singerName,
            audioFileAlbumId: _currentSelectedSong!.albumId,
            audioFileMin: _currentSelectedSong!.minute,
            audioFilePath: _currentSelectedSong!.fileSource,
            audioFileSec: _currentSelectedSong!.second,
            imageFilePath: _currentSelectedSong!.imageSource,
            songName: _currentSelectedSong!.name,
            translation: _currentSelectedSong!.translation
        );

        MiniPlayerModel song = MiniPlayerModel(
            songID: _currentSelectedSong!.id,
            songName: _currentSelectedSong!.name,
            songsSingerName: _currentSelectedSong!.singerName,
            songImagePath: _currentSelectedSong!.imageSource,
            songFilePath: _currentSelectedSong!.fileSource,
            minute: _currentSelectedSong!.minute,
            second: _currentSelectedSong!.second,
            categoryID: 0,
            albumID: _currentSelectedSong!.albumId,
            songList: _currentAlbum,
            translation: _currentSelectedSong!.translation
        );

        MiniPlayerRepo().saveToMiniPlayer(song);

        await recentlyPlaySongRepository.saveRecentlyPlayedSong(saveSongModel);
        await _playCurrentSong(emit);
        await saveCurrentSongData(_currentSelectedSong!);
        await readCurrentSongData();

      }else{

        currentIndex = _currentAlbum!.length-1;
        final nextSong = _currentAlbum![currentIndex];
        _currentSelectedSong = _mapAlbumDataMusicModelToSongDataModel(nextSong);
        SaveSongModel saveSongModel = SaveSongModel(
            id: _currentSelectedSong!.id,
            singerName: _currentSelectedSong!.singerName,
            audioFileAlbumId: _currentSelectedSong!.albumId,
            audioFileMin: _currentSelectedSong!.minute,
            audioFilePath: _currentSelectedSong!.fileSource,
            audioFileSec: _currentSelectedSong!.second,
            imageFilePath: _currentSelectedSong!.imageSource,
            songName: _currentSelectedSong!.name,
            translation: _currentSelectedSong!.translation
        );

        MiniPlayerModel song = MiniPlayerModel(
            songID: _currentSelectedSong!.id,
            songName: _currentSelectedSong!.name,
            songsSingerName: _currentSelectedSong!.singerName,
            songImagePath: _currentSelectedSong!.imageSource,
            songFilePath: _currentSelectedSong!.fileSource,
            minute: _currentSelectedSong!.minute,
            second: _currentSelectedSong!.second,
            categoryID: 0,
            albumID: _currentSelectedSong!.albumId,
            songList: _currentAlbum,
            translation: _currentSelectedSong!.translation
        );

        MiniPlayerRepo().saveToMiniPlayer(song);

        await recentlyPlaySongRepository.saveRecentlyPlayedSong(saveSongModel);
        await _playCurrentSong(emit);
        await saveCurrentSongData(_currentSelectedSong!);
        await readCurrentSongData();

      }
    }
  }

  Future<void> _playCurrentSong(Emitter<AudioControlState> emit) async {
    if (_currentSelectedSong == null) return;

    // ذخیره در Recently Played
    await recentlyPlaySongRepository.saveRecentlyPlayedSong(
      SaveSongModel(
        id: _currentSelectedSong!.id,
        singerName: _currentSelectedSong!.singerName,
        audioFileAlbumId: _currentSelectedSong!.albumId,
        audioFileMin: _currentSelectedSong!.minute,
        audioFilePath: _currentSelectedSong!.fileSource,
        audioFileSec: _currentSelectedSong!.second,
        imageFilePath: _currentSelectedSong!.imageSource,
        songName: _currentSelectedSong!.name,
        translation: _currentSelectedSong!.translation,
      ),
    );

    // تبدیل آلبوم به MediaItem queue
    final List<MediaItem> mediaQueue = _currentAlbum!.map((song) {
      return MediaItem(
        id: song.id.toString(),
        album: song.albumId.toString(),
        title: song.name!,
        artist: song.singerName,
        artUri: Uri.parse(song.imageSource!),
        duration: Duration(
          minutes: int.parse(song.minute!),
          seconds: int.parse(song.second!),
        ),
        extras: {"url": song.fileSource},
      );
    }).toList();

    // بررسی index آهنگ جاری
    final nowIndex = _currentAlbum!.indexWhere((s) => s.id == _currentSelectedSong!.id);

    // اگر queue خالی است یا تغییر کرده
    bool isNewQueue = queue.isEmpty || queue.first.id != mediaQueue.first.id;
    queue = mediaQueue;

    final mediaItemToPlay = queue[nowIndex];

    try {

      // فقط وقتی آهنگ جدید است load کنیم
      if (_currentMediaItem == null || _currentMediaItem?.id != _currentSelectedSong!.id) {
        await audioHandler.setQueue(queue, nowIndex);

        final mediaItemToPlay = queue[nowIndex];
        _currentMediaItem = mediaItemToPlay;
        await audioHandler.loadSong(mediaItemToPlay); // <-- load آهنگ جدید
      }

      // همیشه play یا resume
      await audioHandler.play();

      // queue و current index را به audioHandler بدهیم
      // await audioHandler.setQueue(queue, nowIndex);
    } catch (e) {
      print("🚨 Error in play: $e");
    }
  }



  SongDataModel _mapAlbumDataMusicModelToSongDataModel(AlbumDataMusicModel song) {
    return SongDataModel(
      id: song.id,
      name: song.name,
      imageSource: song.imageSource,
      fileSource: song.fileSource,
      singerName: song.singerName,
      minute: song.minute,
      second: song.second,
      albumId: song.albumId,
    );
  }

  int? _getCurrentSongIndex(List<AlbumDataMusicModel> songs, SongDataModel song) {
    for(int i = 0; i < songs.length; i++){
      if(songs[i].name == song.name){
        return i;
      }
    }
    return songs.indexWhere((s) => s.id == song.id);
  }

  stopAudio() async {
    await audioHandler.stop();
  }

  seekTo(Duration position) async {
    await audioHandler.seek(position);
  }

  @override
  Future<void> close() async {
    if (_audioStream != null) {
      await _audioStream!.cancel(); // Use await to ensure it finishes
      _audioStream = null; // Optionally set to null for safety
    }
    await audioHandler.stop(); // Use await for proper disposal
    return super.close();
  }

  getCurrentSongIndex(List<AlbumDataMusicModel> songs, SongDataModel song) {
    for(int i = 0 ; i < songs.length ; i++){
      if(song.id == songs[i].id){
        return i;
      }
    }
  }
}