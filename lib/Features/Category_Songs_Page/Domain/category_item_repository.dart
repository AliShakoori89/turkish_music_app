import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../Core/Const/base_url.dart';
import '../Data/category_model.dart';

class CategoryItemRepository {

  final String? apiKey = dotenv.env['MAP_APIKEY'];

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: BaseUrl.baseURL,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<CategoryDataModel> getCategorySongs(int categoryID) async {
    try {
      final accessToken = await getAccessTokenValue();
      if (accessToken.isEmpty) {
        throw Exception("Access token not found");
      }

      final response = await _dio.get("/api/Category/GetOneCategory/$categoryID",
        options: Options(
          headers: {
            'apikey': apiKey,
            'Authorization': 'Bearer $accessToken',
            'Content-Type': 'application/json',
          },
        ),);

      if (response.statusCode == 200) {
        final data = response.data is String ? jsonDecode(response.data) : response.data;
        final categoryModel = CategoryDataModel.fromJson(data["data"]);
        debugPrint("✅ getCategorySongs success for categoryID: $categoryID");
        return categoryModel;
      } else {
        throw Exception(
            "Failed to load category. Status code: ${response.statusCode}");
      }
    } on DioException catch (e) {
      debugPrint(
          "⚠️ DioException in getCategorySongs: ${e.response?.data ?? e.message}");
      rethrow;
    } catch (e) {
      debugPrint("⚠️ General error in getCategorySongs: $e");
      rethrow;
    }
  }

  getAccessTokenValue() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? accessToken = prefs.getString('accessToken');
    return accessToken;
  }
}