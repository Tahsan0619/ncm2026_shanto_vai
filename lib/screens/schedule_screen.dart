import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/game_state.dart';
import 'match_detail_screen.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final userMatches = gs.schedule
        .where((m) => m.homeTeamId == gs.userTeamId || m.awayTeamId == gs.userTeamId)
        .toList()
      ..sort((a, b) => a.matchDay.compareTo(b.matchDay));

    return Scaffold(
      appBar: AppBar(title: const Text('SCHEDULE')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: userMatches.length,
        itemBuilder: (ctx, i) {
          final m = userMatches[i];
          final isHome = m.homeTeamId == gs.userTeamId;
          final opponent = gs.getTeam(isHome ? m.awayTeamId : m.homeTeamId);
          if (opponent == null) return const SizedBox();

          final isCompleted = m.isCompleted;
          final won = m.winnerId == gs.userTeamId;
          final lost = m.winnerId != null && m.winnerId != gs.userTeamId;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: CricketColors.surfaceCard,
              borderRadius: BorderRadius.circular(12),
              border: isCompleted ? Border(left: BorderSide(
                color: won ? CricketColors.formExcellent : (lost ? CricketColors.wicketRed : CricketColors.dotGrey),
                width: 3,
              )) : null,
            ),
            child: ListTile(
              onTap: isCompleted ? () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => MatchDetailScreen(fixture: m))) : null,
              leading: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: CricketColors.teamPrimary(opponent.shortName).withValues(alpha: 0.2),
                ),
                child: Center(child: Text(opponent.logoEmoji, style: const TextStyle(fontSize: 20))),
              ),
              title: Text('${isHome ? "vs" : "@"} ${opponent.shortName}',
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: Text(
                isCompleted
                    ? '${m.innings1Score}/${m.innings1Wickets} vs ${m.innings2Score}/${m.innings2Wickets}'
                    : 'Match Day ${m.matchDay}',
                style: const TextStyle(color: Colors.white38, fontSize: 12)),
              trailing: isCompleted
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: (won ? CricketColors.formExcellent : (lost ? CricketColors.wicketRed : CricketColors.dotGrey))
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(won ? 'WON' : (lost ? 'LOST' : 'TIE'),
                        style: TextStyle(
                          color: won ? CricketColors.formExcellent : (lost ? CricketColors.wicketRed : CricketColors.dotGrey),
                          fontSize: 11, fontWeight: FontWeight.w700)),
                    )
                  : Text('#${m.matchNumber}',
                      style: const TextStyle(color: Colors.white24, fontSize: 12)),
            ),
          );
        },
      ),
    );
  }
}
