import 'package:flutter/foundation.dart';
import '../models/match_model.dart';
import '../services/match_service.dart';


class MatchesProvider extends ChangeNotifier {
final MatchService _service = MatchService();
List<MatchModel> _matches = [];
bool _loading = false;


List<MatchModel> get matches => _matches;
bool get loading => _loading;


Future<void> loadMatches() async {
_loading = true;
notifyListeners();
try {
final fetched = await _service.fetchUpcomingMatches();
_matches = fetched;
} catch (e) {
// handle errors
} finally {
_loading = false;
notifyListeners();
}
}
}