import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/home_extras_model.dart';
import '../models/home_feed_model.dart';

class MatchService {
  MatchService({
    http.Client? client,
    String? baseUrl,
    String? homeFeedPath,
    String? categoriesPath,
    String? bannersPath,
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
           ),
       _categoriesPath =
           categoriesPath ??
           const String.fromEnvironment(
             'BETPRO_CATEGORIES_PATH',
             defaultValue: '/api/v1/categories',
           ),
       _bannersPath =
           bannersPath ??
           const String.fromEnvironment(
             'BETPRO_BANNERS_PATH',
             defaultValue: '/api/v1/banners',
           );

  // Query-string names. Change these if your API uses different ones.
  static const _sportParam = 'sport';
  static const _dateParam = 'date';
  static const _searchParam = 'q';

  final http.Client _client;
  final String _baseUrl;
  final String _homeFeedPath;
  final String _categoriesPath;
  final String _bannersPath;

  /// Default date used when [fetchHomeFeed] is called without one.
  final String date;

  // ───────────── Public API ─────────────

  Future<HomeFeedModel> fetchHomeFeed({
    String? sport,
    DateTime? date,
    String? query,
  }) async {
    final decoded = await _getJson(_homeFeedPath, {
      _dateParam: date == null ? this.date : _formatDate(date),
      if (sport != null && sport.isNotEmpty) _sportParam: sport,
      if (query != null && query.isNotEmpty) _searchParam: query,
    }, label: 'home feed');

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

  Future<List<SportCategory>> fetchCategories() async {
    final decoded = await _getJson(
      _categoriesPath,
      const {},
      label: 'categories',
    );
    try {
      return _asList(
        decoded,
        'categories',
      ).map(SportCategory.fromJson).toList();
    } on FormatException catch (error) {
      throw MatchServiceException('Invalid category data: ${error.message}');
    } on TypeError {
      throw const MatchServiceException('Categories contain invalid values.');
    }
  }

  Future<List<AdBanner>> fetchBanners() async {
    final decoded = await _getJson(_bannersPath, const {}, label: 'banners');
    try {
      return _asList(decoded, 'banners').map(AdBanner.fromJson).toList();
    } on TypeError {
      throw const MatchServiceException('Banners contain invalid values.');
    }
  }

  // ───────────── Helpers ─────────────

  /// Today's date is sent as the literal `today` (what the backend already
  /// understands); any other day is sent as yyyy-MM-dd.
  String _formatDate(DateTime d) {
    final now = DateTime.now();
    if (d.year == now.year && d.month == now.month && d.day == now.day) {
      return 'today';
    }
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }

  Future<dynamic> _getJson(
    String path,
    Map<String, String> params, {
    required String label,
  }) async {
    final endpoint = Uri.parse(_baseUrl).resolve(path);
    final uri = endpoint.replace(
      queryParameters: {...endpoint.queryParameters, ...params},
    );
    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MatchServiceException(
        'The $label returned HTTP ${response.statusCode}.',
      );
    }

    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw MatchServiceException('The $label returned invalid JSON.');
    }
  }

  /// Accepts either a bare JSON array or an object wrapping it
  /// (`{"data": [...]}` or `{"<key>": [...]}`).
  List<Map<String, dynamic>> _asList(dynamic decoded, String key) {
    final dynamic list = decoded is Map<String, dynamic>
        ? (decoded['data'] ?? decoded[key])
        : decoded;
    if (list is! List) {
      throw MatchServiceException('The $key response must be a JSON array.');
    }
    return list.whereType<Map<String, dynamic>>().toList();
  }

  void dispose() => _client.close();
}

class MatchServiceException implements Exception {
  const MatchServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
