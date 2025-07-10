import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'http_exception.dart';

class ApiBaseHelper {

  final String baseUrl = 'api.turkishmusicapi.ir';
  // final String baseUrl = '194.5.195.145';

  FutureOr<dynamic> get(String url,
      {String accessToken = "", String query = "", String page = "", String count = "", String searchChar = ""}) async {
    try {

      await dotenv.load();
      final String? apiKey = dotenv.get("apiKey");

      final queryParameters = {
        "page": page,
        "count": count,
        "searchChar": searchChar
      };

      Map<String, String> headers;

      headers = {
        'Content-Type': 'application/json',
        'ApiKey': '$apiKey',
        'Authorization': 'bearer $accessToken',
      };

      final Uri address = Uri(
          host: baseUrl, scheme: "https", query: query, path: url, queryParameters: queryParameters);

      final response = await http.get(address, headers: headers);
      return response;
    } on SocketException {
      throw FetchDataException('No Internet connection');
    }
  }

  Future<dynamic> post(String url, dynamic body, {String accessToken = '', String query = ''}) async {
    await dotenv.load();
    final String? apiKey = dotenv.get("apiKey");

    try {
      final Uri address = Uri(
          host: baseUrl, scheme: "https", query: query, path: url);

      Map<String, String> headers = {
        'Content-Type': 'application/json',
        'ApiKey': apiKey ?? '',
        if (accessToken.isNotEmpty) 'Authorization': 'Bearer $accessToken',
      };

      final response = await http.post(
        address,
        body: body, // already encoded as JSON
        headers: headers,
      ).timeout(Duration(seconds: 10));

      return response;
    } on SocketException {
      throw FetchDataException('No Internet connection');
    } catch (e, stack) {
      print('Unexpected error: $e');
      print('STACKTRACE:\n$stack');
      rethrow;
    }
  }
}

http.Response _returnResponse(http.Response response) {
  return response;
}