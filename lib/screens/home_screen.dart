import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/matches_provider.dart';
import '../widgets/match_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Just for UI demo purposes - to highlight the selected filter
  int _selectedIndex = 0;
  final List<String> _categories = ["All", "Football", "Basketball", "Tennis", "Live"];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MatchesProvider>(context, listen: false).loadMatches();
    });
  }

  Future<void> _refreshMatches() async {
    await Provider.of<MatchesProvider>(context, listen: false).loadMatches();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MatchesProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Light grey/blue background
      body: RefreshIndicator(
        onRefresh: _refreshMatches,
        color: Colors.indigo,
        child: CustomScrollView(
          slivers: [
            // --- 1. Modern Collapsing App Bar ---
            SliverAppBar(
              expandedHeight: 120.0,
              floating: true,
              pinned: true,
              backgroundColor: Colors.indigo,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'TipsterPro',
                  style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0),
                ),
                centerTitle: false,
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.indigo, Colors.blueAccent],
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_none_rounded, color: Colors.white),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.calendar_today_rounded, color: Colors.white),
                  onPressed: () {},
                ),
              ],
            ),

            // --- 2. Horizontal Filter Chips ---
            SliverToBoxAdapter(
              child: Container(
                height: 60,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final isSelected = _selectedIndex == index;
                    return ChoiceChip(
                      label: Text(
                        _categories[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: Colors.indigo,
                      backgroundColor: Colors.white,
                      onSelected: (bool selected) {
                        setState(() {
                          _selectedIndex = index;
                          // Add logic here to filter provider.matches if needed
                        });
                      },
                    );
                  },
                ),
              ),
            ),

            // --- 3. Section Title ---
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 5),
                child: Text(
                  "Today's Top Picks",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),

            // --- 4. The Match List ---
            _buildMatchList(provider),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchList(MatchesProvider provider) {
    if (provider.loading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator(color: Colors.indigo)),
      );
    }

    if (provider.matches.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.sports_soccer, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                "No matches found",
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final match = provider.matches[index];
          // Use the MatchCard we improved previously
          return Padding(
            padding: const EdgeInsets.only(bottom: 4.0), 
            child: MatchCard(match: match),
          );
        },
        childCount: provider.matches.length,
      ),
    );
    

  }

}