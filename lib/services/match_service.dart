import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/home_feed_model.dart';

class MatchService {
  MatchService({
    http.Client? client,
    String? baseUrl,
    String? homeFeedPath,
    this.date = 'today',
  }) : _client = client ?? http.Client(),
       _baseUrl =
           baseUrl ??
           const String.fromEnvironment(
             'BETPRO_API_BASE_URL',
             defaultValue: 'https://247surebets.com',
           ),
       _homeFeedPath =
           homeFeedPath ??
           const String.fromEnvironment(
             'BETPRO_HOME_FEED_PATH',
             defaultValue: '/api/v1/home-feed',
           );

  final http.Client _client;
  final String _baseUrl;
  final String _homeFeedPath;
  final String date;

  Future<HomeFeedModel> fetchHomeFeed() async {
    final endpoint = Uri.parse(_baseUrl).resolve(_homeFeedPath);
    final uri = endpoint.replace(
      queryParameters: {...endpoint.queryParameters, 'date': date},
    );
    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MatchServiceException(
        'The home feed returned HTTP ${response.statusCode}.',
      );
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const MatchServiceException('The home feed returned invalid JSON.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const MatchServiceException(
        'The home-feed response must be a JSON object.',
      );
    }

    try {
      return HomeFeedModel.fromJson(decoded);
    } on FormatException catch (error) {
      throw MatchServiceException('Invalid home-feed data: ${error.message}');
    } on TypeError {
      throw const MatchServiceException(
        'The home feed contains invalid field values.',
      );
    }
  }
}

class MatchServiceException implements Exception {
  const MatchServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
