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

        return bestSingers;
      } else {
        return [];
      }
    } on DioException catch (e) {
      return [];
    } catch (e) {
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

        return allSingers;
      } else {
        return [];
      }
    } on DioException catch (e) {
      return [];
    } catch (e) {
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

        return allSingerName;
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