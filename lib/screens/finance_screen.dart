import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/game_state.dart';

class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final team = gs.userTeam;
    if (team == null) return const Scaffold(body: Center(child: Text('No team')));

    final stadium = gs.getStadium(team.stadiumId);
    final squadCost = gs.contracts
        .where((c) => c.teamId == team.id && c.status.index == 0)
        .fold<int>(0, (sum, c) => sum + c.baseSalary);

    return Scaffold(
      appBar: AppBar(title: const Text('FINANCES')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Budget card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [CricketColors.surfaceCard, CricketColors.surface],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: CricketColors.accentGold.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  const Text('TEAM BUDGET', style: TextStyle(
                    color: CricketColors.accentGold, fontSize: 12,
                    fontWeight: FontWeight.w700, letterSpacing: 2)),
                  const SizedBox(height: 12),
                  Text('₹${team.budgetInCrore} Cr',
                    style: const TextStyle(color: CricketColors.accentGold,
                      fontSize: 40, fontWeight: FontWeight.w800)),
                  Text('${team.budget} Lakhs',
                    style: const TextStyle(color: Colors.white38, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Financial summary
            _financeRow('Squad Wages', '₹${(squadCost / 100).toStringAsFixed(1)} Cr', CricketColors.wicketRed),
            _financeRow('Match Revenue (est.)', '₹${((stadium?.avgTicketPrice ?? 0) * (stadium?.capacity ?? 0) * 0.7 / 10000000).toStringAsFixed(1)} Cr', CricketColors.formExcellent),
            _financeRow('Stadium', stadium?.name ?? 'Unknown', CricketColors.boundaryBlue),
            _financeRow('Capacity', '${stadium?.capacity ?? 0}', CricketColors.boundaryBlue),
            _financeRow('Avg Ticket', '₹${stadium?.avgTicketPrice ?? 0}', CricketColors.boundaryBlue),

            const SizedBox(height: 16),

            // Squad contracts
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: CricketColors.surfaceCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PLAYER CONTRACTS', style: TextStyle(
                    color: CricketColors.accentGold, fontSize: 12,
                    fontWeight: FontWeight.w700, letterSpacing: 2)),
                  const SizedBox(height: 12),
                  ...gs.contracts
                      .where((c) => c.teamId == team.id && c.status.index == 0)
                      .map((c) {
                    final player = gs.getPlayer(c.playerId);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Expanded(child: Text(player?.shortName ?? '???',
                            style: const TextStyle(color: Colors.white70, fontSize: 13))),
                          Text('₹${(c.baseSalary / 100).toStringAsFixed(1)} Cr',
                            style: const TextStyle(color: CricketColors.accentGold, fontSize: 12)),
                          const SizedBox(width: 8),
                          Text('S${c.startSeason}-S${c.endSeason}',
                            style: const TextStyle(color: Colors.white24, fontSize: 11)),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _financeRow(String label, String value, Color valueColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: CricketColors.surfaceCard,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
          Text(value, style: TextStyle(color: valueColor, fontSize: 14, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
