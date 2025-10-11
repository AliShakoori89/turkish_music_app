import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../Authentication_Page/Domain/user_repository.dart';
import 'login_user_event.dart';
import 'login_user_state.dart';

class LoginUserExistBloc extends Bloc<LoginUserExistEvent, LoginUserExistState> {

  UserRepository userRepository = UserRepository();

  LoginUserExistBloc(this.userRepository) : super(

      LoginUserExistState.initial()){
    on<CheckUserExistEvent>(_mapCheckUserExistEventToState);
  }

  void _mapCheckUserExistEventToState(
      CheckUserExistEvent event, Emitter<LoginUserExistState> emit) async {
    try {
      emit(state.copyWith(status: LoginUserExistStatus.loading));

      final Map<String, dynamic> userExist = await userRepository.userExist(event.email);

      emit(
        state.copyWith(
          status: LoginUserExistStatus.success,
          userExist: userExist["message"],
          userStatus: userExist["statusCode"]

        ),
      );
    } catch (error) {
      emit(state.copyWith(status: LoginUserExistStatus.error));
    }
  }
}