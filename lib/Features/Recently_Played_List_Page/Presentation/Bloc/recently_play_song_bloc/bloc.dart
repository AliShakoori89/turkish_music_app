import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turkish_music_app/Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/state.dart';
import 'package:turkish_music_app/Features/Recently_Played_List_Page/Domain/recently_play_song_repository.dart';
import '../../../../Singer_Page/Data/album_model.dart';
import 'event.dart';

class RecentlyPlaySongBloc extends Bloc<RecentlyPlaySongEvent, RecentlyPlaySongState> {

  RecentlyPlaySongRepository recentlyPlaySongRepository = RecentlyPlaySongRepository();

  RecentlyPlaySongBloc(this.recentlyPlaySongRepository) : super(
      RecentlyPlaySongState.initial()){
    on<GetAllPlayedSongsEvent>(_mapGetAllSongsEventToState);
    on<SavePlayedSongIDToRecentlyPlayedEvent>(_mapSavePlaySongIDEventToState);
  }

  void _mapGetAllSongsEventToState(
      GetAllPlayedSongsEvent event, Emitter<RecentlyPlaySongState> emit) async {
    try {
      emit(state.copyWith(status: RecentlyPlaySongStatus.loading));

      List<AlbumDataMusicModel> allRecentlySongs = await recentlyPlaySongRepository.getAllSongsRepo();

      for(int i=0 ; i < allRecentlySongs.length ; i++){
        print(allRecentlySongs[i].name);
        print(allRecentlySongs[i].imageSource);
        print(allRecentlySongs[i].id);
        print(allRecentlySongs[i].singerName);
      }



      emit(
        state.copyWith(
          status: RecentlyPlaySongStatus.success,
          allRecentlySongs: allRecentlySongs
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: RecentlyPlaySongStatus.error));
    }
  }

  void _mapSavePlaySongIDEventToState(
      SavePlayedSongIDToRecentlyPlayedEvent event, Emitter<RecentlyPlaySongState> emit) async {
    try {
      emit(state.copyWith(status: RecentlyPlaySongStatus.loading));

      await recentlyPlaySongRepository.saveRecentlyPlayedSong(event.recentlyPlayedSongIdModel);

      emit(
        state.copyWith(
          status: RecentlyPlaySongStatus.success,
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: RecentlyPlaySongStatus.error));
    }
  }
}