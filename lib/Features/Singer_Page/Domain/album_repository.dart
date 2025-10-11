import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../Core/Const/base_url.dart';
import '../../Main_Page/Data/new_album_model.dart';
import '../Data/album_model.dart';

class AlbumRepository {

  final String? apiKey = dotenv.env['MAP_APIKEY'];

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: BaseUrl.baseURL,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  // ✅ دریافت همه‌ی آلبوم‌ها
  FutureOr<List<AlbumDataModel>> getAllAlbum(String char) async {

    try {
      final response = await _dio.get(
        '/api/Album/GetAll',
        queryParameters: {
          'page': '1',
          'count': '4000',
          'searchChar': char,
        },
          options: Options(
            headers: {
              'apikey': apiKey,
              'Content-Type': 'application/json',
            },
          )
      );

      if (response.statusCode == 200) {
        final data = response.data is String
            ? jsonDecode(response.data)
            : response.data;

        final List<dynamic> allAlbumList = data['data'] ?? [];

        final albums = allAlbumList
            .map((e) => AlbumDataModel.fromJson(e))
            .toList();

        return albums;
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.response?.data ?? e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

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

  FutureOr<List<AlbumDataModel>> getSingerAllAlbum(int singerID) async {
    try {
      // دریافت توکن از SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');
      if (accessToken == null) {
        throw Exception('Access token not found.');
      }

      // ارسال درخواست به سرور با هدر Authorization
      final response = await _dio.get(
        '/api/Album/GetAlbumsBySingerId/$singerID',
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'apikey': apiKey,
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data is String
            ? jsonDecode(response.data)
            : response.data;

        final singerAllAlbum = AlbumModel.fromJson(data);

        if (singerAllAlbum.data == null || singerAllAlbum.data!.isEmpty) {
          return [];
        }

        // استخراج نام آلبوم‌ها
        List<String> albumNames = singerAllAlbum.data!
            .map((album) => album.name ?? '')
            .toList();

        // مرتب‌سازی بر اساس سال داخل نام آلبوم
        albumNames.sort((a, b) {
          var yearA = extractYearOrAlbum(a);
          var yearB = extractYearOrAlbum(b);

          // اگر هر دو عدد باشند، نزولی مرتب شود
          if (int.tryParse(yearB) != null && int.tryParse(yearA) != null) {
            return int.parse(yearB).compareTo(int.parse(yearA));
          }
          return yearA.compareTo(yearB);
        });

        // بازسازی لیست آلبوم‌ها بر اساس ترتیب مرتب‌شده
        List<AlbumDataModel> sortedAlbums = [];
        for (var name in albumNames) {
          for (var album in singerAllAlbum.data!) {
            if (album.name == name) {
              sortedAlbums.add(album);
              break;
            }
          }
        }

        return sortedAlbums;
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.response?.data ?? e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  FutureOr<List<AlbumDataMusicModel>> getAlbumAllSongsByID(int albumID) async {
    try {
      // دریافت توکن از SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('accessToken');

      if (accessToken == null) {
        throw Exception('Access token not found.');
      }

      // درخواست GET با هدر Authorization
      final response = await _dio.get(
        '/api/Album/GetOneAlbum/$albumID',
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'apikey': apiKey,
            'Content-Type': 'application/json',},
        ),
      );

      if (response.statusCode == 200) {
        // بررسی نوع پاسخ (ممکن است JSON یا String باشد)
        final data = response.data is String
            ? jsonDecode(response.data)
            : response.data;

        final albumData = AlbumDataModel.fromJson(data['data']);

        // اگر musics خالی بود، لیست خالی برگردان
        return albumData.musics ?? [];
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.response?.data ?? e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  String extractYearOrAlbum(String album) {
    RegExp regExp = RegExp(r'\((\d{4})\)'); // Regular expression to match year (4 digits inside parentheses)
    Match? match = regExp.firstMatch(album);

    if (match != null) {
      return match.group(1)!; // Return the year as a string if found
    }

    return album; // Return the original album name if no year is found
  }
}