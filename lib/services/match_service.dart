import 'dart:async';
import '../models/match_model.dart';
import '../data/mock_data.dart';


class MatchService {
// simulate network delay
Future<List<MatchModel>> fetchUpcomingMatches() async {
await Future.delayed(const Duration(milliseconds: 700));
return mockMatches;
}


Future<MatchModel?> fetchMatchById(String id) async {
await Future.delayed(const Duration(milliseconds: 400));
return mockMatches.firstWhere((m) => m.id == id);
}
}