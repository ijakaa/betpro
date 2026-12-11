import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/home_feed_model.dart';
import '../providers/matches_provider.dart';
import '../widgets/matches_feed.dart';
import '../widgets/team_badge.dart';
import 'account_screen.dart';
import 'today_screen.dart';

const _ink = Color(0xFF101A2D);
const _green = Color(0xFF18B981);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _HomeTab(onTodayTap: () => setState(() => _selectedIndex = 1)),
      const TodayScreen(),
      const AccountScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        backgroundColor: Colors.white,
        indicatorColor: _green.withValues(alpha: 0.13),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.onTodayTap});

  final VoidCallback onTodayTap;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MatchesProvider>();
    final leagues =
        [
          for (final country in provider.homeFeed.countries)
            for (final league in country.leagues) (country, league),
        ]..sort((a, b) {
          if (a.$2.isPinned == b.$2.isPinned) return 0;
          return a.$2.isPinned ? -1 : 1;
        });

    return MatchesFeed(
      title: 'Today’s predictions',
      subtitle: 'Match tips and insights from 247SureBets.',
      matches: provider.matches,
      loading: provider.loading,
      error: provider.error,
      onRefresh: provider.loadMatches,
      header: _HomeHeader(
        stats: provider.homeFeed.stats,
        onTodayTap: onTodayTap,
      ),
      footer: leagues.isEmpty ? null : _FeaturedLeagues(leagues: leagues),
      emptyTitle: 'No predictions for today',
      emptyMessage: 'Check back later for new match predictions.',
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.stats, required this.onTodayTap});

  final HomeFeedStats stats;
  final VoidCallback onTodayTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _ink,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.bolt_rounded, color: _green, size: 28),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '247SUREBETS',
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                    Text(
                      'MATCH TIPS & INSIGHTS',
                      style: TextStyle(
                        color: Colors.black45,
                        fontSize: 9,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Refresh tips',
                onPressed: () => context.read<MatchesProvider>().loadMatches(),
                icon: const Icon(Icons.refresh_rounded, color: _ink),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _ink,
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [_ink, Color(0xFF1E3552)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _green.withValues(alpha: 0.17),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'YOUR DAILY EDGE',
                    style: TextStyle(
                      color: Color(0xFF70E1B7),
                      fontSize: 10,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Make every\nmatch count.',
                  style: TextStyle(
                    color: Colors.white,
                    height: 1.08,
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(Icons.sports_soccer, color: _green, size: 17),
                    const SizedBox(width: 7),
                    Text(
                      '${stats.totalPredictionsToday} predictions today',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: onTodayTap,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text('View today'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: '7-day win rate',
                  value: '${_formatRate(stats.winRate7d)}%',
                  detail: '${stats.settled7d} settled',
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _StatTile(
                  label: 'Active leagues',
                  value: '${stats.activeLeagues}',
                  detail: '${stats.countriesTracked} countries',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
        ],
      ),
    );
  }
}

String _formatRate(double rate) =>
    rate == rate.roundToDouble() ? rate.toStringAsFixed(0) : rate.toString();

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.detail,
  });

  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.black54, fontSize: 10),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: _ink,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            detail,
            style: const TextStyle(color: Colors.black45, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _FeaturedLeagues extends StatelessWidget {
  const _FeaturedLeagues({required this.leagues});

  final List<(CountryFeed, LeagueFeed)> leagues;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 4, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Featured leagues',
            style: TextStyle(
              color: _ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 132,
            child: ListView.separated(
              padding: const EdgeInsets.only(right: 20),
              scrollDirection: Axis.horizontal,
              itemCount: leagues.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final (country, league) = leagues[index];
                return Container(
                  width: 190,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: const Color(0xFFE9EDF2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          TeamBadge(
                            name: league.name,
                            imageUrl: league.logoUrl,
                            size: 34,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              league.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _ink,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (league.isPinned)
                            const Icon(
                              Icons.push_pin_rounded,
                              size: 14,
                              color: _green,
                            ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          TeamBadge(
                            name: country.name,
                            imageUrl: country.flagUrl,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              country.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          Text(
                            '${league.predictions} tips · '
                            '${_formatRate(league.winRate)}%',
                            style: const TextStyle(
                              color: _green,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      if (league.form.isNotEmpty) ...[
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            const Text(
                              'FORM',
                              style: TextStyle(
                                color: Colors.black38,
                                fontSize: 8,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                            const SizedBox(width: 6),
                            for (final result in league.form.take(5))
                              Padding(
                                padding: const EdgeInsets.only(right: 3),
                                child: _FormBadge(result: result),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FormBadge extends StatelessWidget {
  const _FormBadge({required this.result});

  final String result;

  @override
  Widget build(BuildContext context) {
    final normalized = result.toUpperCase();
    final color = switch (normalized) {
      'W' => _green,
      'L' => const Color(0xFFE95B5B),
      _ => Colors.blueGrey,
    };

    return Container(
      width: 16,
      height: 16,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Text(
        normalized,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 8,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
