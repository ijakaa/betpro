import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

const _ink = Color(0xFF101A2D);
const _green = Color(0xFF18B981);

class VipBetslipsScreen extends StatefulWidget {
  const VipBetslipsScreen({super.key});

  @override
  State<VipBetslipsScreen> createState() => _VipBetslipsScreenState();
}

class _VipBetslipsScreenState extends State<VipBetslipsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthProvider>().loadVipBetslips();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final slips = _extractSlips(auth.vipBetslips);

    return Scaffold(
      appBar: AppBar(title: const Text('VIP bet slips')),
      body: RefreshIndicator(
        onRefresh: auth.loadVipBetslips,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (auth.loadingVipBetslips)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 50),
                child: Center(child: CircularProgressIndicator(color: _green)),
              )
            else if (auth.vipError != null)
              _VipError(message: auth.vipError!, onRetry: auth.loadVipBetslips)
            else if (slips.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 60),
                child: Column(
                  children: [
                    Icon(Icons.lock_open_rounded, color: _green, size: 44),
                    SizedBox(height: 12),
                    Text(
                      'No VIP bet slips available',
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              Text(
                '${slips.length} ${slips.length == 1 ? 'BET SLIP' : 'BET SLIPS'}',
                style: const TextStyle(
                  color: Colors.black45,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 10),
              for (final slip in slips) _BetslipCard(slip: slip),
            ],
          ],
        ),
      ),
    );
  }
}

class _VipError extends StatelessWidget {
  const _VipError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(
          Icons.lock_outline_rounded,
          color: Colors.deepOrange,
          size: 40,
        ),
        const SizedBox(height: 12),
        const Text(
          'VIP feed unavailable',
          style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Try again'),
        ),
      ],
    );
  }
}

class _BetslipCard extends StatelessWidget {
  const _BetslipCard({required this.slip});

  final Map<String, dynamic> slip;

  @override
  Widget build(BuildContext context) {
    final match = _firstValue(slip, const ['match', 'fixture', 'title']);
    final pick = _firstValue(slip, const ['pick', 'selection', 'prediction']);
    final market = _firstValue(slip, const ['market', 'market_name']);
    final odds = _firstValue(slip, const ['odds', 'price']);
    final status = _firstValue(slip, const ['status', 'result']);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE9EDF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            match.isEmpty ? 'VIP bet slip' : match,
            style: const TextStyle(
              color: _ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (pick.isNotEmpty || market.isNotEmpty || odds.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                if (pick.isNotEmpty) _DetailChip(label: 'Pick', value: pick),
                if (market.isNotEmpty)
                  _DetailChip(label: 'Market', value: market),
                if (odds.isNotEmpty) _DetailChip(label: 'Odds', value: odds),
              ],
            ),
          ],
          if (status.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              status.toUpperCase(),
              style: const TextStyle(
                color: _green,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label: $value',
      style: const TextStyle(color: Colors.black54, fontSize: 12),
    );
  }
}

List<Map<String, dynamic>> _extractSlips(dynamic payload) {
  if (payload is List) {
    return payload.whereType<Map<String, dynamic>>().toList(growable: false);
  }
  if (payload is! Map<String, dynamic>) return const [];

  for (final key in const ['betslips', 'bet_slips', 'slips', 'data']) {
    if (payload.containsKey(key)) {
      final nested = _extractSlips(payload[key]);
      if (nested.isNotEmpty) return nested;
    }
  }
  return payload.containsKey('match') || payload.containsKey('fixture')
      ? [payload]
      : const [];
}

String _firstValue(Map<String, dynamic> data, List<String> keys) {
  for (final key in keys) {
    final value = data[key];
    if (value != null && value.toString().isNotEmpty) return value.toString();
  }
  return '';
}
