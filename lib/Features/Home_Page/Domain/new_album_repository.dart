import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:turkish_music_app/Features/Home_Page/Data/new_album_model.dart';
import '../../../Core/Const/base_url.dart';

class NewAlbumRepository {

  final String? apiKey = dotenv.env['MAP_APIKEY'];

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: BaseUrl.baseURL,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  // ✅ دریافت جدیدترین آلبوم‌ها
  FutureOr<List<NewAlbumDataModel>> getNewAlbum() async {
    try {
      final response = await _dio.get('/api/Album/GetNewAlbums',
        options: Options(
          headers: {
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),);

      if (response.statusCode == 200) {
        final data = response.data is String
            ? jsonDecode(response.data)
            : response.data;

        final newAlbumModel = NewAlbumModel.fromJson(data);

        // آخرین ۴ آلبوم
        final albums = newAlbumModel.data ?? [];
        final startIndex = albums.length > 4 ? albums.length - 4 : 0;

        final recentAlbums = albums.sublist(startIndex);

        return recentAlbums;
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.response?.data ?? e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
}