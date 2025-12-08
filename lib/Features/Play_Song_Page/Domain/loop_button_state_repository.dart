import 'package:shared_preferences/shared_preferences.dart';

class LoopButtonStateRepository{

  Future<bool> getLoopButtonState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool('loopButtonState') ?? false; // یا true، بسته به نیازت
  }

  setLoopButtonState(bool loopButtonState) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('loopButtonState', loopButtonState);
  }
}