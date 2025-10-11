import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../Core/Const/base_url.dart';
import '../Data/singer_model.dart';

class SingerRepository {

  final String? apiKey = dotenv.env['MAP_APIKEY'];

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

  Future<List<SingerDataModel>> getFamousSinger() async {
    try {
      await dotenv.load();

      final response = await dio.get("/api/Singer/GetAll",
        options: Options(
          headers: {
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),);

      if (response.statusCode == 200) {
        final jsonData = response.data is String
            ? jsonDecode(response.data)
            : response.data;

        final singerModel = SingerModel.fromJson(jsonData);

        final bestSingers = singerModel.data
            .where((s) => s.isBest == true)
            .toList()
            .reversed
            .toList();

        debugPrint("✅ getFamousSinger: ${bestSingers.length} best singers found");
        return bestSingers;
      } else {
        debugPrint("❌ getFamousSinger failed with status: ${response.statusCode}");
        return [];
      }
    } on DioException catch (e) {
      debugPrint("⚠️ DioException in getFamousSinger: ${e.response?.data ?? e.message}");
      return [];
    } catch (e) {
      debugPrint("⚠️ General error in getFamousSinger: $e");
      return [];
    }
  }

  Future<List<SingerDataModel>> getAllSinger() async {
    try {
      await dotenv.load();

      final response = await dio.get("/api/Singer/GetAll",
        options: Options(
          headers: {
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),);

      if (response.statusCode == 200) {
        final jsonData = response.data is String
            ? jsonDecode(response.data)
            : response.data;

        final singerModel = SingerModel.fromJson(jsonData);

        final allSingers = singerModel.data ?? [];

        debugPrint("✅ getAllSinger: ${allSingers.length} singers found");
        return allSingers;
      } else {
        debugPrint("❌ getAllSinger failed with status: ${response.statusCode}");
        return [];
      }
    } on DioException catch (e) {
      debugPrint("⚠️ DioException in getAllSinger: ${e.response?.data ?? e.message}");
      return [];
    } catch (e) {
      debugPrint("⚠️ General error in getAllSinger: $e");
      return [];
    }
  }

  Future<List<String>> getAllSingerName() async {
    try {
      await dotenv.load();

      final response = await dio.get("/api/Singer/GetAll",
        options: Options(
          headers: {
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),);

      if (response.statusCode == 200) {
        final jsonData = response.data is String
            ? jsonDecode(response.data)
            : response.data;

        final singerModel = SingerModel.fromJson(jsonData);

        final allSingerName = singerModel.data
            ?.map((singer) => singer.name ?? '')
            .toList() ??
            [];

        debugPrint("✅ getAllSingerName: ${allSingerName.length} singers found");
        return allSingerName;
      } else {
        debugPrint(
            "❌ getAllSingerName failed with status: ${response.statusCode}");
        return [];
      }
    } on DioException catch (e) {
      debugPrint(
          "⚠️ DioException in getAllSingerName: ${e.response?.data ?? e.message}");
      return [];
    } catch (e) {
      debugPrint("⚠️ General error in getAllSingerName: $e");
      return [];
    }
  }
}