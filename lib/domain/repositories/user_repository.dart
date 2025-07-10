import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_music_app/data/model/register_model.dart';
import 'package:turkish_music_app/data/model/user_exist_model.dart';
import '../../data/model/login_model.dart';
import '../../data/model/user_model.dart';
import '../../data/network/api_base_helper.dart';

class UserRepository {

  FutureOr<String?> requestPublic(String email) async {

    ApiBaseHelper api = ApiBaseHelper();
    var body = jsonEncode({
      'email': email});

    final response = await api.post("/api/User/registerPublic",body);
    var responseModel = RegisterModel.fromJson(jsonDecode(response.body));
    if (responseModel.success!) {
      var accessToken = responseModel.data;
      await savedAccessTokenValue(accessToken!);
      return 'success';
    }
    else {
      var parsedJson = RegisterModel.fromJson(jsonDecode(response.body));
      return parsedJson.message;
    }
  }

  //alishakoori89@gmail.com


  FutureOr<String?> firstStepLogin(String email) async {
    ApiBaseHelper api = ApiBaseHelper();

    var body = jsonEncode({
      'email': email,
      "verificationToken": 'string',
    });

    print('email: $email');
    print('body: $body');

    try {
      final response = await api.post("/api/User/FirstStepLogin", body);

      print('response: $response');

      if (response['success'] == true) {
        print('Login success');
        return 'success';
      } else {
        print('Login failed response');
        var parsedJson = RegisterModel.fromJson(response);
        print('Parsed error message: ${parsedJson.message}');
        return parsedJson.message ?? 'خطایی رخ داده است';
      }
    } catch (e, stackTrace) {
      print('Exception during firstStepLogin: $e');
      print('StackTrace: $stackTrace');
      if (e is DioException) {
        // اگر از Dio استفاده می‌کنی
        print('DioException details:');
        print('Type: ${e.type}');
        print('Message: ${e.message}');
        print('Response: ${e.response?.data}');
        return e.response?.data.toString() ?? 'خطای شبکه یا سرور';
      }
      return 'خطای نامشخص: ${e.toString()}';
    }
  }

  Future<Map<String, dynamic>> userExist(String email) async{

    ApiBaseHelper api = ApiBaseHelper();

    var body = jsonEncode({'email': email, "isAdmin": false});
    final response = await api.post("/api/User/registerPublic", body);
    var responseModel = UserExistModel.fromJson(jsonDecode(response.body));
    return {"message": responseModel.message!, "statusCode": responseModel.success};
  }

  FutureOr<String?> secondLogin(String email, String verificationToken) async {
    final ApiBaseHelper api = ApiBaseHelper();

    final body = jsonEncode({
      'email': email,
      'verificationToken': verificationToken,
    });

    print('📤 secondLogin request');
    print('email: $email');
    print('body: $body');

    try {
      final response = await api.post("/api/User/SecondStepLogin", body);

      print('📥 secondLogin response: $response');

      final json = response is Map<String, dynamic>
          ? response
          : jsonDecode(response.toString());

      final responseModel = RegisterModel.fromJson(json);

      if (responseModel.success == true) {
        print('✅ Login success, saving accessToken...');
        final accessToken = responseModel.data;
        await savedAccessTokenValue(accessToken!);
        return 'success';
      } else {
        print('❌ Login failed - Message: ${responseModel.message}');
        return responseModel.message ?? 'ورود ناموفق بود';
      }
    } catch (e, stackTrace) {
      print('❗ Exception during secondLogin: $e');
      print('StackTrace: $stackTrace');

      if (e is DioException) {
        print('❗ DioException details:');
        print('Type: ${e.type}');
        print('Message: ${e.message}');
        print('Response: ${e.response?.data}');
        return e.response?.data?.toString() ?? 'خطای شبکه یا سرور';
      }

      return 'خطای غیرمنتظره: ${e.toString()}';
    }
  }

  FutureOr<UserModel> getCurrentUser() async {
    ApiBaseHelper api = ApiBaseHelper();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? accessToken = prefs.getString('accessToken');
    final response = await api.get('/api/User/testAuthorize', accessToken: accessToken!);
    final productJson = json.decode(response.body);

    return UserModel.fromJson(productJson);
  }

  saveUserInLocalStorage(UserModel user) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('userData', jsonEncode(user.toJson()));
    return true;
  }

  FutureOr<UserModel> getUserInLocalStorage() async{
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userData = prefs.getString('userData');
    UserModel user = UserModel.fromJson(jsonDecode(userData!));
    return user;
  }

  savedAccessTokenValue(String accessToken) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print(accessToken);
    prefs.setString('accessToken', accessToken);
  }

  getAccessTokenValue() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? accessToken = prefs.getString('accessToken');
    return accessToken;
  }

  removeAccessTokenValue() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove("accessToken");
    return true;
  }
}