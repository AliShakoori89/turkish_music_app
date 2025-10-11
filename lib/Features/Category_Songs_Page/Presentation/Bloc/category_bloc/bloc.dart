import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turkish_music_app/Features/Category_Songs_Page/Presentation/Bloc/category_bloc/state.dart';
import '../../../Domain/category_repository.dart';
import '../../../Data/category_model.dart';
import 'event.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {

  CategoryRepository categoryRepository = CategoryRepository();

  CategoryBloc(this.categoryRepository) : super(
      CategoryState.initial()){
    on<GetCategoryEvent>(_mapGetCategoryEventToState);
  }

  void _mapGetCategoryEventToState(
      GetCategoryEvent event, Emitter<CategoryState> emit) async {
    try {
      emit(state.copyWith(status: CategoryStatus.loading));

      List<CategoryDataModel> categoryData = await categoryRepository.getAllCategory();

      emit(
        state.copyWith(
          status: CategoryStatus.success,
          allCategory: categoryData
        ),
      );
    } catch (error) {
      emit(state.copyWith(status: CategoryStatus.error));
    }
  }

}