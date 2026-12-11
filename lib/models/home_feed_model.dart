import 'match_model.dart';

class HomeFeedModel {
  const HomeFeedModel({
    required this.stats,
    required this.countries,
    required this.predictions,
  });

  const HomeFeedModel.empty()
    : stats = const HomeFeedStats(),
      countries = const [],
      predictions = const [];

  final HomeFeedStats stats;
  final List<CountryFeed> countries;
  final List<MatchModel> predictions;

  factory HomeFeedModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('The home-feed response has no data object.');
    }

    final rawCountries = _listValue(data['countries'], 'countries');
    final countries = rawCountries
        .map((value) {
          if (value is! Map<String, dynamic>) {
            throw const FormatException('A country entry is not an object.');
          }
          return CountryFeed.fromJson(value);
        })
        .toList(growable: false);

    final leagueNames = <String, String>{
      for (final country in countries)
        for (final league in country.leagues) league.id.toString(): league.name,
    };

    final rawPredictions = _listValue(data['predictions'], 'predictions');
    final predictions = rawPredictions
        .map((value) {
          if (value is! Map<String, dynamic>) {
            throw const FormatException('A prediction entry is not an object.');
          }
          final leagueId = value['leagueId']?.toString() ?? '';
          return MatchModel.fromHomeFeedJson(
            value,
            league: leagueNames[leagueId] ?? 'Football',
          );
        })
        .toList(growable: false);

    final rawStats = data['stats'];
    if (rawStats is! Map<String, dynamic>) {
      throw const FormatException(
        'The home-feed response has no stats object.',
      );
    }

    return HomeFeedModel(
      stats: HomeFeedStats.fromJson(rawStats),
      countries: countries,
      predictions: predictions,
    );
  }
}

class HomeFeedStats {
  const HomeFeedStats({
    this.totalPredictionsToday = 0,
    this.winRate7d = 0,
    this.settled7d = 0,
    this.activeLeagues = 0,
    this.countriesTracked = 0,
  });

  final int totalPredictionsToday;
  final double winRate7d;
  final int settled7d;
  final int activeLeagues;
  final int countriesTracked;

  factory HomeFeedStats.fromJson(Map<String, dynamic> json) {
    return HomeFeedStats(
      totalPredictionsToday: _intValue(json['totalPredictionsToday']),
      winRate7d: _doubleValue(json['winRate7d']),
      settled7d: _intValue(json['settled7d']),
      activeLeagues: _intValue(json['activeLeagues']),
      countriesTracked: _intValue(json['countriesTracked']),
    );
  }
}

class CountryFeed {
  const CountryFeed({
    required this.id,
    required this.name,
    required this.flagUrl,
    required this.leagues,
  });

  final int id;
  final String name;
  final String? flagUrl;
  final List<LeagueFeed> leagues;

  factory CountryFeed.fromJson(Map<String, dynamic> json) {
    final rawLeagues = _listValue(json['leagues'], 'country leagues');
    return CountryFeed(
      id: _intValue(json['id']),
      name: json['name']?.toString() ?? '',
      flagUrl: _nullableString(json['flag_url']),
      leagues: rawLeagues
          .map((value) {
            if (value is! Map<String, dynamic>) {
              throw const FormatException('A league entry is not an object.');
            }
            return LeagueFeed.fromJson(value);
          })
          .toList(growable: false),
    );
  }
}

class LeagueFeed {
  const LeagueFeed({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.isPinned,
    required this.predictions,
    required this.winRate,
    required this.form,
  });

  final int id;
  final String name;
  final String? logoUrl;
  final bool isPinned;
  final int predictions;
  final double winRate;
  final List<String> form;

  factory LeagueFeed.fromJson(Map<String, dynamic> json) {
    final rawForm = json['form'];
    return LeagueFeed(
      id: _intValue(json['id']),
      name: json['name']?.toString() ?? '',
      logoUrl: _nullableString(json['logo_url']),
      isPinned: json['is_pinned'] == true,
      predictions: _intValue(json['predictions']),
      winRate: _doubleValue(json['winRate']),
      form: rawForm is List
          ? rawForm.map((value) => value.toString()).toList(growable: false)
          : const [],
    );
  }
}

List<dynamic> _listValue(dynamic value, String field) {
  if (value is List) return value;
  throw FormatException('The home-feed $field field must be a list.');
}

int _intValue(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;

double _doubleValue(dynamic value) =>
    double.tryParse(value?.toString() ?? '') ?? 0;

String? _nullableString(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}
