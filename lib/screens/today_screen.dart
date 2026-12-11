import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/match_model.dart';
import '../providers/matches_provider.dart';
import '../widgets/matches_feed.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MatchesProvider>();
    final todayMatches = provider.matches.where(_isToday).toList()
      ..sort((a, b) => a.matchTime.compareTo(b.matchTime));

    return MatchesFeed(
      title: 'Today’s tips',
      subtitle: 'Kick-off times are shown in your local timezone.',
      matches: todayMatches,
      loading: provider.loading,
      error: provider.error,
      onRefresh: provider.loadMatches,
      emptyTitle: 'No tips for today',
      emptyMessage: 'Check back later for today’s match predictions.',
    );
  }

  bool _isToday(MatchModel match) {
    final now = DateTime.now();
    final date = match.matchTime.toLocal();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}
