import 'dart:async';
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_music_app/Core/Const/base_url.dart';
import '../../Play_Song_Page/Data/song_model.dart';
import '../../Singer_Page/Data/album_model.dart';
import 'package:dio/dio.dart';

class SongRepository {

  final String? apiKey = dotenv.env['MAP_APIKEY'];

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: BaseUrl.baseURL,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  FutureOr<List<SongDataModel>> getAllSongs(String char) async {
    try {
      final response = await _dio.get(
        '/api/Music/GetAll',
        queryParameters: {
          "page": "1",
          "count": "10162",
          "searchChar": char,
        },
        options: Options(
          headers: {
            'apikey': apiKey,
            'Content-Type': 'application/json',},
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;

        // اگر response.data رشته بود، تبدیل به JSON کن
        final parsedData =
        data is String ? jsonDecode(data) : data;

        final List<dynamic> allSongList = parsedData['data'] ?? [];

        final List<SongDataModel> allSongs =
        allSongList.map((e) => SongDataModel.fromJson(e)).toList();

        return allSongs;
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      // مدیریت خطاهای شبکه
      throw Exception('Dio error: ${e.message}');
    } catch (e) {
      // مدیریت سایر خطاها
      throw Exception('Unexpected error: $e');
    }
  }

  FutureOr<AlbumDataMusicModel> getSongByID(int id) async {
    try {
      // دریافت توکن از SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');

      if (accessToken == null) {
        throw Exception('Access token not found.');
      }

      // ارسال درخواست GET با هدر Authorization
      final response = await _dio.get(
        '/api/Music/GetOneMusic/$id',
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'apikey': apiKey,
            'Content-Type': 'application/json',},
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;

        // اگر response به‌صورت رشته برگشت، تبدیلش کن
        final parsedData = data is String ? jsonDecode(data) : data;
        final song = parsedData['data'];

        // ساخت SongDataModel
        final song1 = SongDataModel(
          singerName: song['singerName'],
          second: song['second'],
          name: song['name'],
          minute: song['minute'],
          imageSource: song['imageSource'],
          id: song['id'],
          fileSource: song['fileSource'],
          albumId: song['albumId'],
        );

        // تبدیل به AlbumDataMusicModel
        final song2 = AlbumDataMusicModel(
          singerName: song1.singerName,
          second: song1.second,
          name: song1.name,
          minute: song1.minute,
          imageSource: song1.imageSource,
          id: song1.id,
          fileSource: song1.fileSource,
          albumId: song1.albumId,
        );

        return song2;
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.response?.data ?? e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }}