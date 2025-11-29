import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../Bloc/user_bloc/fetch_user_bloc/bloc.dart';
import '../Bloc/user_bloc/fetch_user_bloc/state.dart';

class ProfileEmail extends StatelessWidget {
  const ProfileEmail({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FetchUserBloc, FetchUserState>(
      builder: (context, state) {

        print(state.user.data?.email);
        if (state.status.isLoading) {
          return CircularProgressIndicator();
        } else if (state.status.isSuccess) {
          return Padding(
            padding: EdgeInsets.only(right: 10),
            child: Text(state.user.data?.email ?? "No Email",
                style: TextStyle(color: Colors.grey)),
          );
        } else if (state.status.isSuccess){
          return Text("Error", style: TextStyle(color: Colors.red));
        }
        return Text("Error", style: TextStyle(color: Colors.red));

      },
    );
  }
}
