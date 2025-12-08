import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../Bloc/loop_button_state_bloc/bloc.dart';
import '../Bloc/loop_button_state_bloc/event.dart';
import '../Bloc/loop_button_state_bloc/state.dart';
import '../Bloc/song_control_bloc/audio_control_bloc.dart';

class loopButton extends StatefulWidget {

  @override
  State<loopButton> createState() => _loopButtonState();
}

class _loopButtonState extends State<loopButton> {

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoopButtonStateBloc, LoopButtonState>(
      builder: (context, state) {

        var loopStatus = state.loopButtonState;

        return IconButton(
          splashRadius: 24,
          onPressed: () {

            if(loopStatus){
              BlocProvider.of<AudioControlBloc>(context).add(StopRepeatingEvent());
              BlocProvider.of<LoopButtonStateBloc>(context).add(SetLoopButtonStateEvent(loopButtonState: false));
            }else{
              BlocProvider.of<AudioControlBloc>(context).add(RepeatSongEvent());
              BlocProvider.of<LoopButtonStateBloc>(context).add(SetLoopButtonStateEvent(loopButtonState: true));
            }

          },
          icon: Icon(
            size: MediaQuery.of(context).size.height / 40,
            Icons.loop,
            color: loopStatus ? Colors.white : Colors.grey
          )
        );
      }
    );
  }
}
