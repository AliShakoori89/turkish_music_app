import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../Core/Const/base_url.dart';
import '../Data/new-song_model.dart';

class NewSongRepository {

  final cache = DefaultCacheManager();

  final String? apiKey = dotenv.env['MAP_APIKEY'];

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: BaseUrl.baseURL,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<List<NewSongDataModel>> getNewMusic() async {
    try {

      final response = await _dio.get("/api/Music/GetNewMusics",
        options: Options(
          headers: {
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data is String ? jsonDecode(response.data) : response.data;

        final newSongModel = NewSongModel.fromJson(data);

        // آخرین 4 آهنگ
        final list = <NewSongDataModel>[];
        if (newSongModel.data != null && newSongModel.data!.isNotEmpty) {
          final startIndex = newSongModel.data!.length >= 4
              ? newSongModel.data!.length - 4
              : 0;
          for (int i = startIndex; i < newSongModel.data!.length; i++) {
            list.add(newSongModel.data![i]);
          }
        }

        return list;
      } else {
        return [];
      }
    } on DioException catch (e) {
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<NewSongDataModel>> getAllNewMusic() async {
    try {

      final response = await _dio.get("/api/Music/GetNewMusics",
          options: Options(
            headers: {
              'apikey': apiKey,
              'Content-Type': 'application/json',
            },
          ));

      if (response.statusCode == 200) {
        final data = response.data is String ? jsonDecode(response.data) : response.data;

        final newSongModel = NewSongModel.fromJson(data);

        // تمام آهنگ‌ها به ترتیب معکوس
        final allSongs = newSongModel.data?.reversed.toList() ?? [];

        return allSongs;
      } else {
        return [];
      }
    } on DioException catch (e) {
      return [];
    } catch (e) {
      return [];
    }
  }

}