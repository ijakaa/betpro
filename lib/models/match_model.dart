class MatchModel {
  const MatchModel({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    required this.league,
    required this.matchTime,
    required this.stats,
    required this.predictions,
    this.pick = '',
    this.market = '',
    this.odds,
    this.status = 'pending',
    this.homeFlagUrl,
    this.awayFlagUrl,
    this.url,
    this.homeScore,
    this.awayScore,
  });

  final String id;
  final String homeTeam;
  final String awayTeam;
  final String league;
  final DateTime matchTime;
  final Map<String, dynamic> stats;
  final Map<String, dynamic> predictions;
  final String pick;
  final String market;
  final String? odds;
  final String status;
  final String? homeFlagUrl;
  final String? awayFlagUrl;
  final String? url;
  final int? homeScore;
  final int? awayScore;

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    final homeTeam = _stringValue(json['homeTeam'] ?? json['home_team']);
    final awayTeam = _stringValue(json['awayTeam'] ?? json['away_team']);
    final league = _stringValue(json['league'] ?? json['competition']);
    final dateValue =
        json['matchTime'] ??
        json['match_time'] ??
        json['kickoff'] ??
        json['date'];
    final matchTime = DateTime.tryParse(dateValue?.toString() ?? '');

    if (homeTeam.isEmpty ||
        awayTeam.isEmpty ||
        league.isEmpty ||
        matchTime == null) {
      throw const FormatException(
        'Each match needs homeTeam, awayTeam, league, and a valid matchTime.',
      );
    }

    final id = _stringValue(json['id']);
    return MatchModel(
      id: id.isEmpty
          ? '$homeTeam-$awayTeam-${matchTime.toIso8601String()}'
          : id,
      homeTeam: homeTeam,
      awayTeam: awayTeam,
      league: league,
      matchTime: matchTime,
      stats: _mapValue(json['stats']),
      predictions: _mapValue(json['predictions']),
      pick: _stringValue(json['pick'] ?? json['winner']),
      market: _stringValue(json['market']),
      odds: _nullableString(json['odds']),
      status: _stringValue(json['status']).isEmpty
          ? 'pending'
          : _stringValue(json['status']),
      homeFlagUrl: _nullableString(json['home_flag'] ?? json['homeFlagUrl']),
      awayFlagUrl: _nullableString(json['away_flag'] ?? json['awayFlagUrl']),
      url: _nullableString(json['url']),
      homeScore: _nullableInt(json['home_score']),
      awayScore: _nullableInt(json['away_score']),
    );
  }

  factory MatchModel.fromHomeFeedJson(
    Map<String, dynamic> json, {
    required String league,
  }) {
    final match = _stringValue(json['match']);
    final teams = match.split(RegExp(r'\s+vs\.?\s+', caseSensitive: false));
    final homeTeam = _stringValue(json['homeTeam'] ?? json['home_team']);
    final awayTeam = _stringValue(json['awayTeam'] ?? json['away_team']);
    final resolvedHomeTeam = homeTeam.isNotEmpty
        ? homeTeam
        : teams.length == 2
        ? teams.first.trim()
        : '';
    final resolvedAwayTeam = awayTeam.isNotEmpty
        ? awayTeam
        : teams.length == 2
        ? teams.last.trim()
        : '';
    final matchTime = DateTime.tryParse(
      (json['kickoff'] ?? json['matchTime'] ?? '').toString(),
    );

    if (resolvedHomeTeam.isEmpty ||
        resolvedAwayTeam.isEmpty ||
        matchTime == null) {
      throw const FormatException(
        'Each prediction needs a match name and valid kickoff time.',
      );
    }

    final id = _stringValue(json['id']);
    return MatchModel(
      id: id.isEmpty ? '$resolvedHomeTeam-$resolvedAwayTeam' : id,
      homeTeam: resolvedHomeTeam,
      awayTeam: resolvedAwayTeam,
      league: league,
      matchTime: matchTime,
      stats: const {},
      predictions: Map<String, dynamic>.from(json),
      pick: _stringValue(json['pick']),
      market: _stringValue(json['market']),
      odds: _nullableString(json['odds']),
      status: _stringValue(json['status']).isEmpty
          ? 'pending'
          : _stringValue(json['status']),
      homeFlagUrl: _nullableString(json['home_flag']),
      awayFlagUrl: _nullableString(json['away_flag']),
      url: _nullableString(json['url']),
      homeScore: _nullableInt(json['home_score']),
      awayScore: _nullableInt(json['away_score']),
    );
  }

  static String _stringValue(dynamic value) => value?.toString().trim() ?? '';

  static String? _nullableString(dynamic value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  static int? _nullableInt(dynamic value) =>
      int.tryParse(value?.toString() ?? '');

  static Map<String, dynamic> _mapValue(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return const {};
  }
}
