import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turkish_music_app/Features/Category_Songs_Page/Presentation/Bloc/category_item_bloc/state.dart';
import '../../../Domain/category_item_repository.dart';
import '../../../Data/category_model.dart';
import 'event.dart';

class CategoryItemBloc extends Bloc<CategoryItemEvent, CategoryItemState> {

  CategoryItemRepository categoryItemRepository = CategoryItemRepository();

  CategoryItemBloc(this.categoryItemRepository) : super(
      CategoryItemState.initial()){
    on<GetCategorySongsByIDEvent>(_mapGetCategorySongsByIDEventToState);
    on<ResetCategorySongsEvent>(_mapResetCategorySongsByIDEventToState);
  }

  void _mapResetCategorySongsByIDEventToState(
      ResetCategorySongsEvent event, Emitter<CategoryItemState> emit) {
    emit(CategoryItemState.initial());  // Reset the state to the initial empty state
  }

  void _mapGetCategorySongsByIDEventToState(
      GetCategorySongsByIDEvent event, Emitter<CategoryItemState> emit) async {
    try {
      emit(state.copyWith(status: CategoryItemStatus.loading));

      CategoryDataModel categoryData = await categoryItemRepository.getCategorySongs(event.categoryID);

      emit(
        state.copyWith(
            status: CategoryItemStatus.success,
            category: categoryData
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: CategoryItemStatus.error));
    }
  }
}