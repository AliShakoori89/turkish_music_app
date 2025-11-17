import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turkish_music_app/Features/Playlist_Page/Presentation/Bloc/play_list_bloc/state.dart';
import '../../../Domain/play_list_repository.dart';
import '../../../Data/playList_Song_Model.dart';
import 'event.dart';

class PlaylistBloc extends Bloc<PlayListEvent, PlaylistState> {

  PlayListRepository playListRepository = PlayListRepository();

  PlaylistBloc(this.playListRepository) : super(
      PlaylistState.initial()){
    on<AddMusicToPlaylistEvent>(_mapAddMusicToPlaylistEventToState);
    on<RemoveMusicFromPlaylistEvent>(_mapRemoveMusicFromPlaylistEventToState);
    on<GetAllMusicInPlaylistEvent>(_mapGetAllMusicInPlaylistEventToState);
    on<SaveSongIDEvent>(_mapSaveSongIDEventToState);
    on<RemoveSongIDEvent>(_mapRemoveSongIDEventToState);
    on<SearchSongIDEvent>(_mapSearchSongIDEventToState);
  }

  void _mapAddMusicToPlaylistEventToState(
      AddMusicToPlaylistEvent event, Emitter<PlaylistState> emit) async {
    try {

      await playListRepository.addToPlayList(event.songID);
      playListRepository.addMusicIDToList(event.songID);
      List<PlaylistMusicModel> playlistSongs = await playListRepository.getMusicFromPlayList();
      bool isFavorite =  await playListRepository.isMusicInPlaylist(event.songID);

      emit(
        state.copyWith(
          status: PlayListStatus.success,
          playlistSongs: playlistSongs,
          isFavorite: isFavorite
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: PlayListStatus.error));
    }
  }

  void _mapRemoveMusicFromPlaylistEventToState(
      RemoveMusicFromPlaylistEvent event, Emitter<PlaylistState> emit) async {
    try {

      await playListRepository.removeFromPlayList(event.songID);
      playListRepository.removeMusicIDFromList(event.songID);
      List<PlaylistMusicModel> playlistSongs = await playListRepository.getMusicFromPlayList();
      bool isFavorite =  await playListRepository.isMusicInPlaylist(event.songID);

      emit(
        state.copyWith(
          status: PlayListStatus.success,
          playlistSongs: playlistSongs,
          isFavorite: isFavorite
        ),
      );
    } catch (error, stackTrace) {
      emit(state.copyWith(status: PlayListStatus.error));
    }
  }

  void _mapGetAllMusicInPlaylistEventToState(
      GetAllMusicInPlaylistEvent event, Emitter<PlaylistState> emit) async {
    try {

      List<PlaylistMusicModel> playlistSongs = await playListRepository.getMusicFromPlayList();

      emit(
        state.copyWith(
          status: PlayListStatus.success,
          playlistSongs: playlistSongs
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: PlayListStatus.error));
    }
  }

  void _mapSaveSongIDEventToState(
      SaveSongIDEvent event, Emitter<PlaylistState> emit) async {
    try {
      playListRepository.addMusicIDToList(event.songID);
      bool isFavorite = await playListRepository.isMusicInPlaylist(event.songID);

      emit(
        state.copyWith(
          isFavorite: isFavorite,
          status: PlayListStatus.success,

        ),
      );
    } catch (error) {
      emit(state.copyWith(status: PlayListStatus.error));
    }
  }

  void _mapRemoveSongIDEventToState(
      RemoveSongIDEvent event, Emitter<PlaylistState> emit) async {
    try {
      playListRepository.removeMusicIDFromList(event.songID);
      bool isFavorite =  await playListRepository.isMusicInPlaylist(event.songID);

      emit(
        state.copyWith(
          status: PlayListStatus.success,
          isFavorite: isFavorite
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: PlayListStatus.error));
    }
  }

  void _mapSearchSongIDEventToState(
      SearchSongIDEvent event, Emitter<PlaylistState> emit) async {
    try {
      bool isFavorite = await playListRepository.isMusicInPlaylist(event.songID);

      print("111111111111111111111111111111111111");
      print(isFavorite);
      emit(
        state.copyWith(
          status: PlayListStatus.success,
          isFavorite: isFavorite
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: PlayListStatus.error));
    }
  }
}