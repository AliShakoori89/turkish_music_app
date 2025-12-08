import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turkish_music_app/Features/Play_Song_Page/Presentation/Bloc/loop_button_state_bloc/state.dart';
import '../../../Domain/loop_button_state_repository.dart';
import 'event.dart';

class LoopButtonStateBloc extends Bloc<LoopButtonEvent, LoopButtonState> {

  LoopButtonStateRepository loopButtonStateRepository = LoopButtonStateRepository();

  LoopButtonStateBloc(this.loopButtonStateRepository) : super(
      LoopButtonState.initial()) {
    on<SetLoopButtonStateEvent>(_mapSetLoopButtonStateEventEventToState);
    on<GetLoopButtonStateEvent>(_mapGetLoopButtonStateEventEventToState);
  }

  void _mapSetLoopButtonStateEventEventToState(SetLoopButtonStateEvent event,
      Emitter<LoopButtonState> emit) async {
    try {
      emit(state.copyWith(status: LoopButtonStatus.loading));

      await loopButtonStateRepository.setLoopButtonState(event.loopButtonState);
      var loopButtonState = await loopButtonStateRepository.getLoopButtonState();

      emit(
        state.copyWith(
            status: LoopButtonStatus.success,
          loopButtonState: loopButtonState
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: LoopButtonStatus.error));
    }
  }

  void _mapGetLoopButtonStateEventEventToState(GetLoopButtonStateEvent event,
      Emitter<LoopButtonState> emit) async {
    try {
      emit(state.copyWith(status: LoopButtonStatus.loading));

      var loopButtonState = await loopButtonStateRepository.getLoopButtonState();

      emit(
        state.copyWith(
            status: LoopButtonStatus.success,
            loopButtonState: loopButtonState
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: LoopButtonStatus.error));
    }
  }
}