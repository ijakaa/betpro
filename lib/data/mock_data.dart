import '../models/match_model.dart';


final List<MatchModel> mockMatches = [
MatchModel(
id: '1',
homeTeam: 'Barcelona',
awayTeam: 'Real Madrid',
league: 'La Liga',
matchTime: DateTime.now().add(const Duration(days: 2, hours: 4)),
stats: {
'h2h': ['2-1', '1-1', '3-2', '0-2'],
'barcelona_form': 'W-W-D-W-L',
'real_madrid_form': 'W-L-W-W-W',
'avg_goals': 3.1,
},
predictions: {
'winner': 'Barcelona',
'btts': 'Yes',
'over25': true,
'confidence': 78,
},
),
MatchModel(
id: '2',
homeTeam: 'Manchester City',
awayTeam: 'Liverpool',
league: 'Premier League',
matchTime: DateTime.now().add(const Duration(days: 1, hours: 6)),
stats: {
'h2h': ['0-0', '2-2', '1-3'],
'city_form': 'W-W-W-D-W',
'liverpool_form': 'W-L-W-D-W',
'avg_goals': 2.6,
},
predictions: {
'winner': 'Manchester City',
'btts': 'No',
'over25': false,
'confidence': 72,
},
),
];