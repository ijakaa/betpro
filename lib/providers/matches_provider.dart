import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/home_extras_model.dart';
import '../models/home_feed_model.dart';
import '../models/match_model.dart';
import '../services/match_service.dart';

class MatchesProvider extends ChangeNotifier {
  MatchesProvider({MatchService? service})
    : _service = service ?? MatchService();

  /// Used only if the categories endpoint fails or returns nothing.
  static const _fallbackCategories = [
    SportCategory(id: 'soccer', name: 'Soccer'),
    SportCategory(id: 'football', name: 'Football'),
    SportCategory(id: 'rugby', name: 'Rugby'),
    SportCategory(id: 'cricket', name: 'Cricket'),
    SportCategory(id: 'basketball', name: 'Basketball'),
  ];

  final MatchService _service;

  HomeFeedModel _homeFeed = const HomeFeedModel.empty();
  List<SportCategory> _categories = const [];
  List<AdBanner> _banners = const [];

  String _selectedCategory = '';
  DateTime _selectedDate = _dateOnly(DateTime.now());
  String _query = '';

  bool _loading = false;
  String? _error;
  bool _initialized = false;

  /// Incremented on every feed request so late responses from an older
  /// request (e.g. the user switched tab quickly) are ignored.
  int _requestId = 0;

  // ───────────── Getters ─────────────

  HomeFeedModel get homeFeed => _homeFeed;
  List<MatchModel> get matches => _homeFeed.predictions;
  List<SportCategory> get categories => _categories;
  List<AdBanner> get banners => _banners;
  String get selectedCategory => _selectedCategory;
  DateTime get selectedDate => _selectedDate;
  String get query => _query;
  bool get loading => _loading;
  String? get error => _error;

  // ───────────── Setup ─────────────

  /// Call once at startup (e.g. `MatchesProvider()..init()` in main.dart).
  /// Loads categories and banners in parallel, then the first feed.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    await Future.wait([_loadCategories(), _loadBanners()]);
    await loadMatches();
  }

  Future<void> _loadCategories() async {
    try {
      final result = await _service.fetchCategories();
      _categories = result.isEmpty ? _fallbackCategories : result;
    } on Exception {
      _categories = _fallbackCategories;
    }
    if (_selectedCategory.isEmpty ||
        !_categories.any((c) => c.id == _selectedCategory)) {
      _selectedCategory = _categories.first.id;
    }
    notifyListeners();
  }

  Future<void> _loadBanners() async {
    try {
      _banners = (await _service.fetchBanners())
          .where((b) => b.imageUrl.isNotEmpty)
          .toList();
    } on Exception {
      _banners = const []; // ads are non-critical; hide the swiper
    }
    notifyListeners();
  }

  // ───────────── Feed ─────────────

  Future<void> loadMatches() async {
    final requestId = ++_requestId;

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final feed = await _service.fetchHomeFeed(
        sport: _selectedCategory.isEmpty ? null : _selectedCategory,
        date: _selectedDate,
        query: _query.isEmpty ? null : _query,
      );
      if (requestId != _requestId) return; // a newer request superseded this
      _homeFeed = feed;
    } on Exception catch (error) {
      if (requestId != _requestId) return;
      _error = error.toString();
    } finally {
      if (requestId == _requestId) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  // ───────────── Filters ─────────────

  Future<void> selectCategory(String id) async {
    if (id == _selectedCategory) return;
    _selectedCategory = id;
    notifyListeners(); // update the selected tab immediately
    await loadMatches();
  }

  Future<void> setDate(DateTime date) async {
    final day = _dateOnly(date);
    if (day == _selectedDate) return;
    _selectedDate = day;
    notifyListeners();
    await loadMatches();
  }

  Future<void> setSearch(String value) async {
    final q = value.trim();
    if (q == _query) return;
    _query = q;
    await loadMatches();
  }

  // ───────────── Ads ─────────────

  Future<void> openBanner(AdBanner banner) async {
    final uri = Uri.tryParse(banner.targetUrl);
    if (uri == null || !uri.hasScheme) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
