import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_music_app/Features/Authentication_Page/Data/register_model.dart';
import 'package:turkish_music_app/Features/Authentication_Page/Data/user_exist_model.dart';
import '../../../Core/Const/base_url.dart';
import '../Data/user_model.dart';

class UserRepository {

  final String? apiKey = dotenv.env['MAP_APIKEY'];

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: BaseUrl.baseURL,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<String?> requestPublic(String email) async {
    try {

      final body = {
        'email': email,
      };

      final response = await _dio.post(
        "/api/User/registerPublic",
        data: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = response.data is String ? jsonDecode(response.data) : response.data;
        final responseModel = RegisterModel.fromJson(data);

        if (responseModel.success == true) {
          // در صورت نیاز می‌توان توکن را ذخیره کرد:
          // await savedAccessTokenValue(responseModel.data!);
          return 'success';
        } else {
          return responseModel.message;
        }
      } else {
        debugPrint("❌ requestPublic failed with status: ${response.statusCode}");
        return "Server error: ${response.statusCode}";
      }
    } on DioException catch (e) {
      debugPrint("⚠️ DioException in requestPublic: ${e.response?.data ?? e.message}");
      return "Network error";
    } catch (e) {
      debugPrint("⚠️ General error in requestPublic: $e");
      return "Unexpected error";
    }
  }

  //alishakoori89@gmail.com

  Future<String?> firstStepLogin(String email) async {
    final body = {
      'email': email,
      'verificationToken': 'string',
    };

    print('Loaded API Key: $apiKey');


    try {
      final response = await _dio.post(
        "/api/User/FirstStepLogin",
        data: jsonEncode(body),
        options: Options(
          headers: {
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      //sdfsd@gmail.com

      final Map<String, dynamic> data =
      response.data is String ? jsonDecode(response.data) : response.data;

      if (data['success'] == true) {
        debugPrint('✅ firstStepLogin success');
        return 'success';
      } else {
        // 🔹 مستقیماً پیام سرور رو برگردون
        return data['message'] ?? 'خطا از سمت سرور بدون پیام مشخص';
      }
    } on DioException catch (e) {
      debugPrint("⚠️ DioException in firstStepLogin: ${e.response?.data ?? e.message}");
      return e.response?.data?['message'] ?? 'خطای شبکه';
    } catch (e, stackTrace) {
      debugPrint('⚠️ General error in firstStepLogin: $e');
      debugPrint('StackTrace: $stackTrace');
      return 'خطای غیرمنتظره: ${e.toString()}';
    }
  }

  Future<Map<String, dynamic>> userExist(String email) async {
    try {

      final body = {
        'email': email,
        "isAdmin": false,
      };

      final response = await _dio.post(
        "/api/User/registerPublic",
        data: jsonEncode(body),
      );

      final data = response.data is String ? jsonDecode(response.data) : response.data;
      final responseModel = UserExistModel.fromJson(data);

      return {
        "message": responseModel.message ?? "No message",
        "statusCode": responseModel.success
      };
    } on DioException catch (e) {
      debugPrint("⚠️ DioException in userExist: ${e.response?.data ?? e.message}");
      return {
        "message": "خطای شبکه",
        "statusCode": false
      };
    } catch (e) {
      debugPrint("⚠️ General error in userExist: $e");
      return {
        "message": "خطای نامشخص: ${e.toString()}",
        "statusCode": false
      };
    }
  }

  Future<String?> secondLogin(String email, String verificationToken) async {

    final body = {
      'email': email,
      'verificationToken': verificationToken,
    };

    debugPrint('📤 secondLogin request body: $body');

    try {
      final response = await _dio.post(
        "/api/User/SecondStepLogin",
        data: jsonEncode(body),
        options: Options(
          headers: {
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      debugPrint('📥 secondLogin response: ${response.data}');

      final data = response.data is String ? jsonDecode(response.data) : response.data;
      final responseModel = RegisterModel.fromJson(data);

      if (responseModel.success == true) {
        debugPrint('✅ secondLogin success');

        final accessToken = responseModel.data;
        await savedAccessTokenValue(accessToken!);

        return 'success';
      } else {
        debugPrint('❌ secondLogin failed: ${responseModel.message}');
        return responseModel.message ?? 'ورود ناموفق بود';
      }
    } on DioException catch (e) {
      debugPrint("⚠️ DioException in secondLogin: ${e.response?.data ?? e.message}");
      return "خطای شبکه";
    } catch (e, stackTrace) {
      debugPrint('⚠️ General error in secondLogin: $e');
      debugPrint('StackTrace: $stackTrace');
      return 'خطای غیرمنتظره: ${e.toString()}';
    }
  }

  Future<UserModel> getCurrentUser() async {
    try {
      final accessToken = await getAccessTokenValue();
      if (accessToken.isEmpty) {
        throw Exception("Access token not found");
      }

      final response = await _dio.get("/api/User/testAuthorize");

      if (response.statusCode == 200) {
        final data = response.data is String ? jsonDecode(response.data) : response.data;
        debugPrint("✅ getCurrentUser success");
        return UserModel.fromJson(data);
      } else {
        throw Exception("Failed to get current user. Status: ${response.statusCode}");
      }
    } on DioException catch (e) {
      debugPrint("⚠️ DioException in getCurrentUser: ${e.response?.data ?? e.message}");
      rethrow;
    } catch (e) {
      debugPrint("⚠️ General error in getCurrentUser: $e");
      rethrow;
    }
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