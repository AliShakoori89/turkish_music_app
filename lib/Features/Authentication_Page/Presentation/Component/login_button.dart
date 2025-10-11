import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:otp_timer_button/otp_timer_button.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../Main_Page/Presentation/main_page.dart';
import '../../../Profile_Page/Presentation/Bloc/user_bloc/login_user_bloc/bloc.dart';
import '../../../Profile_Page/Presentation/Bloc/user_bloc/login_user_bloc/event.dart';
import '../../../Profile_Page/Presentation/Bloc/user_bloc/login_user_bloc/state.dart';

class LoginButton extends StatefulWidget {
  LoginButton({
    super.key,
    required this.buttonTitle,
    required this.width,
    required this.emailFormKey,
    required this.emailController,
    required this.state,
    required this.controller,
  });

  final String buttonTitle;
  final double width;
  final GlobalKey<FormState> emailFormKey;
  final TextEditingController emailController;
  final int state;
  final OtpTimerButtonController controller;

  @override
  State<LoginButton> createState() => _LoginButtonState();
}

class _LoginButtonState extends State<LoginButton> {
  bool _isLoading = false;
  String message = '';

  void _handleFirstStepSuccess(BuildContext context) {
    Fluttertoast.showToast(
      msg: 'Sent code to your email successfully.',
      backgroundColor: const Color(0xFF00B01E),
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          title: SizedBox(
            width: 300,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Enter Code:'),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Text(
                  "Please check your email and enter the code",
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
          content: BlocListener<LoginUserBloc, LoginUserState>(
            listener: (context, state) {
              if (state.status.isLoading) return;

              setState(() {
                _isLoading = false;
              });

              if (state.status.isSuccess && state.secondRegisterStatus) {
                Fluttertoast.showToast(
                  msg: "Authentication Success... Welcome.",
                  backgroundColor: const Color(0xFF00B01E),
                );
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => MainPage()),
                );
              } else if (state.status.isSuccess && !state.secondRegisterStatus) {
                Fluttertoast.showToast(
                  msg: "Verification code is not true.",
                  backgroundColor: const Color(0xFFC20808),
                );
              } else if (state.status.isError) {
                Fluttertoast.showToast(
                  msg: "Something went wrong.",
                  backgroundColor: const Color(0xFFC20808),
                );
              }
            },
            child: SizedBox(
              height: 200,
              child: Column(
                children: [
                  const Spacer(),
                  PinCodeTextField(
                    appContext: context,
                    length: 6,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    autoFocus: true,
                    textStyle: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.box,
                      borderRadius: BorderRadius.circular(5),
                      fieldHeight: 40,
                      fieldWidth: 35,
                      activeColor: const Color(0xffb188ef),
                      selectedColor: Colors.white,
                      inactiveColor: Colors.white.withOpacity(0.5),
                      activeFillColor: Colors.white,
                      selectedFillColor: Colors.white,
                      inactiveFillColor: Colors.white.withOpacity(0.5),
                    ),
                    animationType: AnimationType.fade,
                    animationDuration: const Duration(milliseconds: 300),
                    enableActiveFill: true,
                    onCompleted: (code) {
                      context.read<LoginUserBloc>().add(
                        SecondLoginEvent(
                          email: widget.emailController.text,
                          verificationToken: code,
                        ),
                      );
                      setState(() {
                        _isLoading = true;
                      });
                    },
                    onChanged: (_) {},
                  ),
                  const Spacer(),
                  OtpTimerButton(
                    controller: widget.controller,
                    onPressed: () {
                      widget.controller.startTimer();
                      context.read<LoginUserBloc>().add(
                        FirstLoginEvent(email: widget.emailController.text),
                      );
                    },
                    text: const Text('Resend OTP'),
                    duration: 120,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginUserBloc, LoginUserState>(
      listener: (context, state) {
        if (state.status.isLoading) {
          setState(() {
            _isLoading = true;
          });
        } else if (state.status.isSuccess) {
          setState(() {
            _isLoading = false;
          });

          if (state.firstLoginStatus) {
            _handleFirstStepSuccess(context);
          } else {

            if (state.firstLoginMessage.contains('رکورد با مشخصات وارد شده یافت نشد')) {
              message = 'No user found with this email.';
            }

            Fluttertoast.showToast(
              msg: message,
              backgroundColor: const Color(0xFFC20808),
            );
          }
        } else if (state.status.isError) {
          setState(() {
            _isLoading = false;
          });

          Fluttertoast.showToast(
            msg:state.firstLoginMessage,
            backgroundColor: const Color(0xFFC20808),
          );
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaY: 15, sigmaX: 15),
          child: InkWell(
            onTap: _isLoading
                ? null
                : () {
              if (widget.emailFormKey.currentState!.validate()) {
                context.read<LoginUserBloc>().add(
                  FirstLoginEvent(email: widget.emailController.text),
                );
                setState(() {
                  _isLoading = true;
                });
              }
            },
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: Container(
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.buttonTitle,
                    style: TextStyle(color: Colors.white.withAlpha(200)),
                  ),
                  if (_isLoading) ...[
                    const SizedBox(width: 10),
                    LoadingAnimationWidget.staggeredDotsWave(
                      color: Colors.white,
                      size: 16,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
