import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/game_state.dart';

class LeagueTableScreen extends StatelessWidget {
  const LeagueTableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('LEAGUE TABLE'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Header row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: CricketColors.surfaceDark,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: const Row(
                children: [
                  SizedBox(width: 28, child: Text('#', style: TextStyle(color: CricketColors.accentGold, fontSize: 11, fontWeight: FontWeight.w700))),
                  Expanded(child: Text('TEAM', style: TextStyle(color: CricketColors.accentGold, fontSize: 11, fontWeight: FontWeight.w700))),
                  SizedBox(width: 28, child: Text('P', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 11))),
                  SizedBox(width: 28, child: Text('W', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 11))),
                  SizedBox(width: 28, child: Text('L', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 11))),
                  SizedBox(width: 32, child: Text('Pts', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 11))),
                  SizedBox(width: 50, child: Text('NRR', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 11))),
                  SizedBox(width: 50, child: Text('Form', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 11))),
                ],
              ),
            ),
            // Rows
            ...List.generate(gs.standings.length, (i) {
              final s = gs.standings[i];
              final team = gs.getTeam(s.teamId);
              if (team == null) return const SizedBox();

              final isUser = s.teamId == gs.userTeamId;
              final isPlayoff = i < 4;
              final primary = CricketColors.teamPrimary(team.shortName);

              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isUser ? primary.withValues(alpha: 0.1) : (i.isEven ? CricketColors.surfaceCard : CricketColors.surface),
                  border: isUser ? Border.all(color: CricketColors.accentGold.withValues(alpha: 0.3)) : null,
                  borderRadius: i == gs.standings.length - 1
                      ? const BorderRadius.vertical(bottom: Radius.circular(12))
                      : null,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      child: Container(
                        width: 20, height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isPlayoff ? CricketColors.accentGold.withValues(alpha: 0.15) : Colors.transparent,
                        ),
                        child: Center(
                          child: Text('${i + 1}',
                            style: TextStyle(
                              color: isPlayoff ? CricketColors.accentGold : Colors.white38,
                              fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          Text(team.logoEmoji, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          Text(team.shortName, style: TextStyle(
                            color: isUser ? Colors.white : Colors.white70,
                            fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    SizedBox(width: 28, child: Text('${s.played}', textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white54, fontSize: 12))),
                    SizedBox(width: 28, child: Text('${s.won}', textAlign: TextAlign.center,
                      style: const TextStyle(color: CricketColors.formExcellent, fontSize: 12, fontWeight: FontWeight.w600))),
                    SizedBox(width: 28, child: Text('${s.lost}', textAlign: TextAlign.center,
                      style: const TextStyle(color: CricketColors.wicketRed, fontSize: 12))),
                    SizedBox(width: 32, child: Text('${s.points}', textAlign: TextAlign.center,
                      style: const TextStyle(color: CricketColors.accentGold, fontSize: 13, fontWeight: FontWeight.w700))),
                    SizedBox(width: 50, child: Text(
                      s.nrr >= 0 ? '+${s.nrr.toStringAsFixed(2)}' : s.nrr.toStringAsFixed(2),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: s.nrr >= 0 ? CricketColors.formExcellent : CricketColors.wicketRed,
                        fontSize: 11),
                    )),
                    SizedBox(
                      width: 50,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: s.recentForm.map((f) {
                          Color c;
                          switch (f) {
                            case 'W': c = CricketColors.formExcellent; break;
                            case 'L': c = CricketColors.wicketRed; break;
                            default: c = CricketColors.dotGrey;
                          }
                          return Container(
                            width: 8, height: 8,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(shape: BoxShape.circle, color: c),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              );
            }),

            // Playoff line indicator
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Container(width: 12, height: 12,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: CricketColors.accentGold.withValues(alpha: 0.3))),
                  const SizedBox(width: 8),
                  const Text('Top 4 qualify for playoffs', style: TextStyle(color: Colors.white38, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
