import 'package:flutter/foundation.dart';

import '../models/home_feed_model.dart';
import '../models/match_model.dart';
import '../services/match_service.dart';

class MatchesProvider extends ChangeNotifier {
  MatchesProvider({MatchService? service})
    : _service = service ?? MatchService();

  final MatchService _service;
  HomeFeedModel _homeFeed = const HomeFeedModel.empty();
  bool _loading = false;
  String? _error;

  HomeFeedModel get homeFeed => _homeFeed;
  List<MatchModel> get matches => _homeFeed.predictions;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadMatches() async {
    if (_loading) return;

    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _homeFeed = await _service.fetchHomeFeed();
    } on Exception catch (error) {
      _error = error.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
