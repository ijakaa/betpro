import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/home_feed_model.dart';
import '../providers/matches_provider.dart';
import '../widgets/matches_feed.dart';
import '../widgets/team_badge.dart';
import 'account_screen.dart';
import 'calendar_screen.dart';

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
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: const [_HomeTab(), CalendarScreen(), AccountScreen()],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        backgroundColor: Colors.white,
        indicatorColor: _green.withValues(alpha: 0.13),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Calendar',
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
  const _HomeTab();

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
      header: const _HomeHeader(),
      footer: leagues.isEmpty ? null : _FeaturedLeagues(leagues: leagues),
      emptyTitle: 'No predictions found',
      emptyMessage: 'Try another sport, date or search term.',
    );
  }
}

// ───────────────────────── Header ─────────────────────────

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(0, 12, 0, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: _TopBar(),
          ),
          SizedBox(height: 14),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: _SearchBar(),
          ),
          SizedBox(height: 14),
          _AdSwiper(),
          SizedBox(height: 14),
          _SportTabs(),
          SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}

// ───────────────────────── Search ─────────────────────────

class _SearchBar extends StatefulWidget {
  const _SearchBar();

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {}); // refresh clear button
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) context.read<MatchesProvider>().setSearch(value.trim());
    });
  }

  void _clear() {
    _controller.clear();
    setState(() {});
    context.read<MatchesProvider>().setSearch('');
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: _onChanged,
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 14, color: _ink),
      decoration: InputDecoration(
        hintText: 'Search teams, leagues or countries',
        hintStyle: const TextStyle(color: Colors.black38, fontSize: 13),
        prefixIcon: const Icon(Icons.search_rounded, color: Colors.black45),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: _clear,
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE9EDF2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _green, width: 1.4),
        ),
      ),
    );
  }
}

// ───────────────────────── Ad swiper ─────────────────────────

class _AdSwiper extends StatefulWidget {
  const _AdSwiper();

  @override
  State<_AdSwiper> createState() => _AdSwiperState();
}

class _AdSwiperState extends State<_AdSwiper> {
  final _controller = PageController(viewportFraction: 0.92);
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_controller.hasClients) return;
      final count = context.read<MatchesProvider>().banners.length;
      if (count < 2) return;
      _controller.animateToPage(
        (_page + 1) % count,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banners = context.watch<MatchesProvider>().banners;
    if (banners.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SizedBox(
          height: 96,
          child: PageView.builder(
            controller: _controller,
            itemCount: banners.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, i) {
              final ad = banners[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        ad.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [_ink, Color(0xFF1E3552)],
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.campaign_rounded,
                            color: _green,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 6,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'AD',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => context
                              .read<MatchesProvider>()
                              .openBanner(ad), // launch ad.targetUrl
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (banners.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < banners.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 2.5),
                  width: i == _page ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _page ? _green : const Color(0xFFD5DBE3),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

// ───────────────────────── Sport tabs ─────────────────────────

class _SportTabs extends StatelessWidget {
  const _SportTabs();

  static IconData _icon(String name) {
    final n = name.toLowerCase();
    if (n.contains('basket')) return Icons.sports_basketball_rounded;
    if (n.contains('cricket')) return Icons.sports_cricket_rounded;
    if (n.contains('rugby')) return Icons.sports_rugby_rounded;
    if (n.contains('football')) return Icons.sports_football_rounded;
    if (n.contains('soccer')) return Icons.sports_soccer_rounded;
    return Icons.emoji_events_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MatchesProvider>();
    final categories = provider.categories; // loaded dynamically from API
    if (categories.isEmpty) return const SizedBox(height: 40);

    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = categories[i];
          final selected = c.id == provider.selectedCategory;
          return GestureDetector(
            onTap: () => context.read<MatchesProvider>().selectCategory(c.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: selected ? _ink : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? _ink : const Color(0xFFE9EDF2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _icon(c.name),
                    size: 16,
                    color: selected ? _green : Colors.black45,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    c.name,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : _ink,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ───────────────────────── Featured leagues ─────────────────────────

String _formatRate(double rate) =>
    rate == rate.roundToDouble() ? rate.toStringAsFixed(0) : rate.toString();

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
