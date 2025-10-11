import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../Core/Const/base_url.dart';
import '../Data/playList_Song_Model.dart';

class PlayListRepository {

  List playlistIDs = [];

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: BaseUrl.baseURL, // آدرس سرور خودت را بگذار
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<bool> addToPlayList(int musicID) async {
    try {
      // 🔹 بارگذاری dotenv برای apiKey
      await dotenv.load();
      final String? apiKey = dotenv.env['MAP_APIKEY'];

      // 🔹 گرفتن توکن از SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');
      if (accessToken == null) {
        throw Exception('Access token not found.');
      }

      // 🔹 ساخت بدنه درخواست
      final body = {
        "musicId": musicID,
        "apiKey": apiKey,
      };

      // 🔹 ارسال درخواست POST
      final response = await _dio.post(
        '/api/PlayList/AddToPlayList',
        data: jsonEncode(body),
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'Content-Type': 'application/json',
            'apikey': apiKey,
          },
        ),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } on DioException catch (e) {
      print('Dio error: ${e.response?.data ?? e.message}');
      return false;
    } catch (e) {
      print('Unexpected error: $e');
      return false;
    }
  }

  Future<bool> removeFromPlayList(int musicID) async {
    try {
      // بارگذاری dotenv برای apiKey
      await dotenv.load();
      final String? apiKey = dotenv.env['MAP_APIKEY'];

      // 🔹 گرفتن توکن از SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');

      if (apiKey == null || apiKey.isEmpty) {
        throw Exception("API key not found in .env file");
      }

      // ساخت بدنه درخواست
      final body = {
        "musicId": musicID,
        "apiKey": apiKey,
      };

      // ارسال درخواست POST
      final response = await _dio.post(
        "/api/PlayList/RemoveFromPlayList",
        data: jsonEncode(body),
        options: Options(
          headers: {
            'apikey': apiKey,
            'Authorization': 'Bearer $accessToken',
            'Content-Type': 'application/json',},
        ),
      );

      if (response.statusCode == 200) {
        debugPrint("✅ removeFromPlayList success");
        return true;
      } else {
        debugPrint(
            "❌ removeFromPlayList failed — Status: ${response.statusCode}, Data: ${response.data}");
        return false;
      }
    } on DioException catch (e) {
      debugPrint(
          "⚠️ DioException in removeFromPlayList: ${e.response?.data ?? e.message}");
      return false;
    } catch (e) {
      debugPrint("⚠️ General error in removeFromPlayList: $e");
      return false;
    }
  }

  Future<List<PlaylistMusicModel>> getMusicFromPlayList() async {
    try {

      // 🔹 بارگذاری dotenv برای apiKey
      await dotenv.load();
      final String? apiKey = dotenv.env['MAP_APIKEY'];

      final accessToken = await getAccessTokenValue();
      if (accessToken.isEmpty) {
        throw Exception("Access token not found");
      }

      final response = await _dio.get("/api/PlayList/GetPlayListOfCurrentUser",
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'apikey': apiKey,
            'Content-Type': 'application/json',},
        ),);

      if (response.statusCode == 200) {
        final data = response.data is String ? jsonDecode(response.data) : response.data;

        final playlistData = PlaylistModel.fromJson(data);

        if (playlistData.data != null && playlistData.data!.musics != null) {
          return playlistData.data!.musics!;
        } else {
          return [];
        }
      } else {
        debugPrint("❌ getMusicFromPlayList failed with status: ${response.statusCode}");
        return [];
      }
    } on DioException catch (e) {
      debugPrint("⚠️ DioException in getMusicFromPlayList: ${e.response?.data ?? e.message}");
      return [];
    } catch (e) {
      debugPrint("⚠️ General error in getMusicFromPlayList: $e");
      return [];
    }
  }

  getAccessTokenValue() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? accessToken = prefs.getString('accessToken');
    return accessToken;
  }

  addMusicIDToList(int id){
    playlistIDs.add(id);
  }

  removeMusicIDFromList(int id){
    playlistIDs.remove(id);
  }

  bool isMusicInPlaylist(int id){
    print(id);
    print(playlistIDs);
    bool exist = playlistIDs.contains(id);
    print('exist                  '+exist.toString());
    if(exist){
      return true;
    }else{
      return false;
    }
  }
}