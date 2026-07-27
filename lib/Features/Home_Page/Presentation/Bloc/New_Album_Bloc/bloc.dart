import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turkish_music_app/Features/Home_Page/Data/new_album_model.dart';
import 'package:turkish_music_app/Features/Home_Page/Domain/new_album_repository.dart';
import 'package:turkish_music_app/Features/Home_Page/Presentation/Bloc/New_Album_Bloc/state.dart';
import 'event.dart';

class NewAlbumBloc extends Bloc<NewAlbumEvent, NewAlbumState> {

  NewAlbumRepository newAlbumRepository = NewAlbumRepository();

  NewAlbumBloc(this.newAlbumRepository) : super(
      NewAlbumState.initial()){
    on<GetNewAlbumEvent>(_mapGetNewAlbumEventToState);
  }

  void _mapGetNewAlbumEventToState(
      GetNewAlbumEvent event, Emitter<NewAlbumState> emit) async {
    try {
      emit(state.copyWith(status: NewAlbumStatus.loading));
      List<NewAlbumDataModel> newAlbum = await newAlbumRepository.getNewAlbum();
      emit(
        state.copyWith(
            status: NewAlbumStatus.success,
            newAlbum: newAlbum
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: NewAlbumStatus.error));
    }
  }
}