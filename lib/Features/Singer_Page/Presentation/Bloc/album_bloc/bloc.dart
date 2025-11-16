import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turkish_music_app/Features/Singer_Page/Presentation/Bloc/album_bloc/state.dart';
import '../../../../Play_Song_Page/Presentation/Bloc/play_button_state_bloc/event.dart';
import '../../../Domain/album_repository.dart';
import '../../../../Main_Page/Data/new_album_model.dart';
import '../../../Data/album_model.dart';
import 'event.dart';

class AlbumBloc extends Bloc<AlbumEvent, AlbumState> {

  AlbumRepository albumRepository = AlbumRepository();

  AlbumBloc(this.albumRepository) : super(
      AlbumState.initial()){
    on<GetAllAlbumEvent>(_mapGetAllAlbumEventToState);
    on<GetNewAlbumEvent>(_mapGetNewAlbumEventToState);
    on<GetSingerAllAlbumEvent>(_mapGetSingerAllAlbumEventToState);
    on<GetAlbumAllSongsEvent>(_mapGetAlbumAllSongsEventToState);
    on<ResetAlbumStateEvent>(_mapResetAlbumStateEventToState);
  }

  void _mapResetAlbumStateEventToState(
      ResetAlbumStateEvent event, Emitter<AlbumState> emit) {
    emit(AlbumState.initial());  // Reset the state to the initial empty state
  }

  void _mapGetAllAlbumEventToState(
      GetAllAlbumEvent event, Emitter<AlbumState> emit) async {
    try {
      emit(state.copyWith(status: AlbumStatus.loading));
      final List<AlbumDataModel> allAlbum = [];
      final List<AlbumDataModel> albumList = await albumRepository.getAllAlbum(event.char);
      allAlbum.addAll(albumList);

      emit(
        state.copyWith(
            status: AlbumStatus.success,
            allAlbum: allAlbum
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: AlbumStatus.error));
    }
  }

  void _mapGetNewAlbumEventToState(
      GetNewAlbumEvent event, Emitter<AlbumState> emit) async {
    try {
      emit(state.copyWith(status: AlbumStatus.loading));
      List<NewAlbumDataModel> newAlbum = await albumRepository.getNewAlbum();
      emit(
        state.copyWith(
            status: AlbumStatus.success,
            newAlbum: newAlbum
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: AlbumStatus.error));
    }
  }

  void _mapGetSingerAllAlbumEventToState(
      GetSingerAllAlbumEvent event, Emitter<AlbumState> emit) async {
    try {
      emit(state.copyWith(status: AlbumStatus.loading));
      List<AlbumDataModel> singerAllAlbum = await albumRepository.getSingerAllAlbum(event.id);
      emit(
        state.copyWith(
            status: AlbumStatus.success,
            singerAllAlbum: singerAllAlbum
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: AlbumStatus.error));
    }
  }

  void _mapGetAlbumAllSongsEventToState(
      GetAlbumAllSongsEvent event, Emitter<AlbumState> emit) async {
    try {
      emit(state.copyWith(status: AlbumStatus.loading));
      List<AlbumDataMusicModel> albumAllSongs = await albumRepository.getAlbumAllSongsByID(event.albumId);
      event.playButtonStateBloc.add(SetPlayButtonStateEvent(playButtonState: true));
      emit(
        state.copyWith(
            status: AlbumStatus.success,
            albumAllSongs: albumAllSongs
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: AlbumStatus.error));
    }
  }
}