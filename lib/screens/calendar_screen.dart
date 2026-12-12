import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/matches_provider.dart';
import '../widgets/matches_feed.dart';

const _ink = Color(0xFF101A2D);
const _green = Color(0xFF18B981);

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _pickDate(BuildContext context, DateTime current) async {
    final provider = context.read<MatchesProvider>();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: _green,
            onSurface: _ink,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) provider.setDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MatchesProvider>();
    final selected = provider.selectedDate;
    final today = DateTime.now();
    // Strip: 3 days back to 10 days ahead of today.
    final strip = [
      for (var i = -3; i <= 10; i++)
        DateTime(today.year, today.month, today.day + i),
    ];

    return MatchesFeed(
      title: _same(selected, today)
          ? 'Today’s predictions'
          : 'Predictions for ${selected.day} ${_months[selected.month - 1]} ${selected.year}',
      subtitle: 'Pick a date to browse tips.',
      matches: provider.matches,
      loading: provider.loading,
      error: provider.error,
      onRefresh: provider.loadMatches,
      header: Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Calendar',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => provider.setDate(today),
                    icon: const Icon(Icons.today_rounded, size: 16),
                    label: const Text('Today'),
                    style: TextButton.styleFrom(foregroundColor: _green),
                  ),
                  IconButton.filled(
                    tooltip: 'Pick a date',
                    onPressed: () => _pickDate(context, selected),
                    style: IconButton.styleFrom(backgroundColor: _ink),
                    icon: const Icon(Icons.calendar_month_rounded, size: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 74,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: strip.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final d = strip[i];
                  final isSel = _same(d, selected);
                  return GestureDetector(
                    onTap: () => provider.setDate(d),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 54,
                      decoration: BoxDecoration(
                        color: isSel ? _ink : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSel ? _ink : const Color(0xFFE9EDF2),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _days[d.weekday - 1].toUpperCase(),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: isSel ? _green : Colors.black45,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${d.day}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: isSel ? Colors.white : _ink,
                            ),
                          ),
                          if (_same(d, today))
                            Container(
                              margin: const EdgeInsets.only(top: 3),
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                color: _green,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      emptyTitle: 'No predictions on this date',
      emptyMessage: 'Try a different day from the calendar.',
    );
  }
}
