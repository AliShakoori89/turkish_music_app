import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turkish_music_app/Features/Song_Page/Presentation/Bloc/song_bloc/state.dart';
import 'package:turkish_music_app/Features/Song_Page/Domain/song_repository.dart';
import '../../../../Play_Song_Page/Data/song_model.dart';
import '../../../../Singer_Page/Data/album_model.dart';
import 'event.dart';

class SongBloc extends Bloc<SongEvent, SongState> {

  SongRepository songRepo = SongRepository();

  SongBloc(this.songRepo) : super(
      SongState.initial()){
    on<FetchAllSongsEvent>(_mapFetchAllSongsEventToState);
    on<FetchSongEvent>(_mapFetchSongEventToState);
  }

  void _mapFetchAllSongsEventToState(
      FetchAllSongsEvent event, Emitter<SongState> emit) async {
    try {
      emit(state.copyWith(status: SongStatus.loading));
      final List<SongDataModel> allSongs = [];
      final List<SongDataModel> songsList = await songRepo.getAllSongs(event.char);
      allSongs.addAll(songsList);

      emit(
        state.copyWith(
            status: SongStatus.success,
            allSongList: allSongs
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: SongStatus.error));
    }
  }

  void _mapFetchSongEventToState(
      FetchSongEvent event, Emitter<SongState> emit) async {
    try {
      // emit(state.copyWith(status: SongStatus.loading));

      AlbumDataMusicModel song = await songRepo.getSongByID(event.songID);

      emit(
        state.copyWith(
            status: SongStatus.success,
            song: song
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: SongStatus.error));
    }
  }
}