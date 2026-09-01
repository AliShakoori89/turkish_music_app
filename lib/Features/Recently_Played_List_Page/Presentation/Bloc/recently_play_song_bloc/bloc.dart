import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/state.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/recently_play_song_repository.dart';
import '../../../../Singer_Page/Data/album_model.dart';
import 'event.dart';

class RecentlyPlaySongBloc extends Bloc<RecentlyPlaySongEvent, RecentlyPlaySongState> {

  RecentlyPlaySongRepository recentlyPlaySongRepository = RecentlyPlaySongRepository();
  StreamSubscription? _repositorySubscription;

  RecentlyPlaySongBloc(this.recentlyPlaySongRepository) : super(
      RecentlyPlaySongState.initial()){
    on<GetAllPlayedSongsEvent>(_mapGetAllSongsEventToState);
    on<SavePlayedSongIDToRecentlyPlayedEvent>(_mapSavePlaySongIDEventToState);

    // گوش دادن به تغییرات در مخزن برای بروزرسانی خودکار لیست
    _repositorySubscription = recentlyPlaySongRepository.updateStream.listen((_) {
      add(GetAllPlayedSongsEvent());
    });
  }

  @override
  Future<void> close() {
    _repositorySubscription?.cancel();
    return super.close();
  }

  void _mapGetAllSongsEventToState(
      GetAllPlayedSongsEvent event, Emitter<RecentlyPlaySongState> emit) async {
    try {
      emit(state.copyWith(status: RecentlyPlaySongStatus.loading));

      List<AlbumDataMusicModel> allRecentlySongs = await recentlyPlaySongRepository.getAllSongsRepo();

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