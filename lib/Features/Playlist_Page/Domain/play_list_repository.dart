import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../Core/Const/base_url.dart';
import '../Data/playList_Song_Model.dart';

class PlayListRepository {

  List<String> playlistIDs = [];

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
      return false;
    } catch (e) {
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
        return false;
      }
    } on DioException catch (e) {
      return false;
    } catch (e) {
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
        return [];
      }
    } on DioException catch (e) {
      return [];
    } catch (e) {
      return [];
    }
  }

  getAccessTokenValue() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? accessToken = prefs.getString('accessToken');
    return accessToken;
  }

  addMusicIDToList(int id) async{
    SharedPreferences prefs = await SharedPreferences.getInstance();
    playlistIDs = prefs.getStringList('playlistIDs') ?? [];
    playlistIDs.add(id.toString());
    await prefs.setStringList('playlistIDs', playlistIDs);;
  }

  removeMusicIDFromList(int id) async{
    SharedPreferences prefs = await SharedPreferences.getInstance();
    playlistIDs = prefs.getStringList('playlistIDs') ?? [];
    playlistIDs.remove(id.toString());
    await prefs.setStringList('playlistIDs', playlistIDs);;
  }

  Future<bool> isMusicInPlaylist(int id) async{

    SharedPreferences prefs = await SharedPreferences.getInstance();
    playlistIDs = prefs.getStringList('playlistIDs') ?? [];
    print('playlistIDs');
    print(playlistIDs);
    bool exist = playlistIDs!.contains(id.toString());
    print('exist                  '+exist.toString());
    if(exist){
      return true;
    }else{
      return false;
    }
  }
}