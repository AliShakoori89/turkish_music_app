import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../Core/Const/base_url.dart';
import '../Data/category_model.dart';

class CategoryRepository {

  final String? apiKey = dotenv.env['MAP_APIKEY'];

  Future<List<CategoryDataModel>> getAllCategory() async {
    try {

      // 🔹 گرفتن توکن از SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');

      final dio = Dio(
        BaseOptions(
          baseUrl: BaseUrl.baseURL,
          headers: {
            "Content-Type": "application/json",
          },
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        ),
      );

      final response = await dio.get("/api/Category/GetAll",
        options: Options(
          headers: {
            'apikey': apiKey,
            'Authorization': 'Bearer $accessToken',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data is String ? jsonDecode(response.data) : response.data;
        final categoryModel = CategoryModel.fromJson(data);

        debugPrint("✅ getAllCategory success: ${categoryModel.data?.length ?? 0} categories found");

        return categoryModel.data ?? [];
      } else {
        throw Exception("Failed to load categories. Status code: ${response.statusCode}");
      }
    } on DioException catch (e) {
      debugPrint("⚠️ DioException in getAllCategory: ${e.response?.data ?? e.message}");
      rethrow;
    } catch (e) {
      debugPrint("⚠️ General error in getAllCategory: $e");
      rethrow;
    }
  }

  getAccessTokenValue() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? accessToken = prefs.getString('accessToken');
    return accessToken;
  }
}