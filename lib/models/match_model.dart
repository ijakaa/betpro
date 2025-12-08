class MatchModel {
final String id;
final String homeTeam;
final String awayTeam;
final String league;
final DateTime matchTime;
final Map<String, dynamic> stats; // flexible for H2H, goals, etc.
final Map<String, dynamic> predictions; // winner, btts, over25, confidence


MatchModel({
required this.id,
required this.homeTeam,
required this.awayTeam,
required this.league,
required this.matchTime,
required this.stats,
required this.predictions,
});


factory MatchModel.fromJson(Map<String, dynamic> json) {
return MatchModel(
id: json['id'] ?? '${json['homeTeam']}-${json['awayTeam']}-${json['matchTime']}',
homeTeam: json['homeTeam'],
awayTeam: json['awayTeam'],
league: json['league'],
matchTime: DateTime.parse(json['matchTime']),
stats: Map<String, dynamic>.from(json['stats'] ?? {}),
predictions: Map<String, dynamic>.from(json['predictions'] ?? {}),
);
}
}