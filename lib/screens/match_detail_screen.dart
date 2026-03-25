import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/enums.dart';
import '../models/game_models.dart';
import '../services/game_state.dart';

/// Screen shown when tapping a completed match from Recent Results or Schedule.
/// Displays the scorecard summary for a past match (no live ball data available).
class MatchDetailScreen extends StatelessWidget {
  final MatchFixture fixture;
  const MatchDetailScreen({super.key, required this.fixture});

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final homeTeam = gs.getTeam(fixture.homeTeamId);
    final awayTeam = gs.getTeam(fixture.awayTeamId);

    final battingFirstTeam = fixture.battingFirstTeamId == fixture.homeTeamId ? homeTeam : awayTeam;
    final bowlingFirstTeam = fixture.battingFirstTeamId == fixture.homeTeamId ? awayTeam : homeTeam;

    return Scaffold(
      backgroundColor: CricketColors.primaryDark,
      appBar: AppBar(title: const Text('MATCH DETAILS')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Result header
            _buildResultHeader(context, gs, homeTeam, awayTeam),
            const SizedBox(height: 12),

            // Player of the match (if data available from season stats)
            _buildPlayerOfMatch(context, gs),
            const SizedBox(height: 12),

            // First innings summary
            _buildInningsSummary(
              context, gs,
              teamName: battingFirstTeam?.shortName ?? '???',
              teamEmoji: battingFirstTeam?.logoEmoji ?? '🏏',
              score: fixture.innings1Score ?? 0,
              wickets: fixture.innings1Wickets ?? 0,
              overs: fixture.innings1Overs ?? 0,
              inningsNum: 1,
            ),
            const SizedBox(height: 12),

            // Second innings summary
            _buildInningsSummary(
              context, gs,
              teamName: bowlingFirstTeam?.shortName ?? '???',
              teamEmoji: bowlingFirstTeam?.logoEmoji ?? '🏏',
              score: fixture.innings2Score ?? 0,
              wickets: fixture.innings2Wickets ?? 0,
              overs: fixture.innings2Overs ?? 0,
              inningsNum: 2,
            ),
            const SizedBox(height: 12),

            // Match info
            _buildMatchInfo(context, gs),
            const SizedBox(height: 12),

            // Top performers from both teams
            _buildTopPerformers(context, gs),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildResultHeader(BuildContext context, GameState gs, homeTeam, awayTeam) {

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [CricketColors.surfaceDark, CricketColors.surface],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CricketColors.accentGold.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(
            '${fixture.matchType == 'league' ? 'LEAGUE MATCH' : fixture.matchType?.toUpperCase() ?? 'MATCH'} #${fixture.matchNumber}',
            style: const TextStyle(
              color: CricketColors.accentGold, fontSize: 11,
              fontWeight: FontWeight.w700, letterSpacing: 3),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _teamScoreCol(homeTeam, fixture.battingFirstTeamId == fixture.homeTeamId
                  ? fixture.innings1Score : fixture.innings2Score,
                  fixture.battingFirstTeamId == fixture.homeTeamId
                  ? fixture.innings1Wickets : fixture.innings2Wickets,
                  fixture.battingFirstTeamId == fixture.homeTeamId
                  ? fixture.innings1Overs : fixture.innings2Overs),
              const Text('VS', style: TextStyle(color: Colors.white24, fontSize: 14)),
              _teamScoreCol(awayTeam, fixture.battingFirstTeamId == fixture.awayTeamId
                  ? fixture.innings1Score : fixture.innings2Score,
                  fixture.battingFirstTeamId == fixture.awayTeamId
                  ? fixture.innings1Wickets : fixture.innings2Wickets,
                  fixture.battingFirstTeamId == fixture.awayTeamId
                  ? fixture.innings1Overs : fixture.innings2Overs),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: CricketColors.accentGold.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _buildWinText(gs),
              style: const TextStyle(color: CricketColors.accentGold, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String _buildWinText(GameState gs) {
    if (fixture.winnerId == null) return 'Match Tied';
    final winnerName = gs.getTeamName(fixture.winnerId);
    final margin = fixture.winMargin ?? 0;
    if (fixture.winType == WinType.runs) return '$winnerName won by $margin runs';
    if (fixture.winType == WinType.wickets) return '$winnerName won by $margin wickets';
    if (fixture.winType == WinType.superOver) return '$winnerName won via Super Over';
    return '$winnerName won';
  }

  Widget _teamScoreCol(team, int? score, int? wickets, double? overs) {
    if (team == null) return const SizedBox();
    final primary = CricketColors.teamPrimary(team.shortName);
    final oversStr = overs != null
        ? '${overs.toInt()}.${((overs - overs.toInt()) * 10).round()}'
        : '0.0';

    return Column(
      children: [
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [primary, primary.withValues(alpha: 0.4)]),
          ),
          child: Center(child: Text(team.logoEmoji, style: const TextStyle(fontSize: 24))),
        ),
        const SizedBox(height: 6),
        Text(team.shortName, style: const TextStyle(
          color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
        Text('${score ?? 0}/${wickets ?? 0}', style: const TextStyle(
          color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
        Text('($oversStr ov)', style: const TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }

  Widget _buildInningsSummary(BuildContext context, GameState gs, {
    required String teamName, required String teamEmoji,
    required int score, required int wickets, required double overs, required int inningsNum,
  }) {
    final oversStr = '${overs.toInt()}.${((overs - overs.toInt()) * 10).round()}';
    final runRate = overs > 0 ? (score / overs).toStringAsFixed(2) : '0.00';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CricketColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(teamEmoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text('$teamName — ${inningsNum == 1 ? "1ST" : "2ND"} INNINGS', style: const TextStyle(
                color: CricketColors.accentGold, fontSize: 12,
                fontWeight: FontWeight.w700, letterSpacing: 1)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _infoTile('Score', '$score/$wickets')),
              Expanded(child: _infoTile('Overs', oversStr)),
              Expanded(child: _infoTile('Run Rate', runRate)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(
          color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }

  Widget _buildMatchInfo(BuildContext context, GameState gs) {
    final stadium = gs.getStadium(fixture.stadiumId);
    final tossWinner = fixture.tossWinnerId != null ? gs.getTeamShort(fixture.tossWinnerId) : '???';
    final tossDecision = fixture.tossDecision == TossDecision.bat ? 'bat first' : 'bowl first';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CricketColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('MATCH INFO', style: TextStyle(
            color: CricketColors.accentGold, fontSize: 11,
            fontWeight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 12),
          _infoRow('Venue', stadium?.name ?? 'Unknown'),
          _infoRow('Toss', '$tossWinner elected to $tossDecision'),
          _infoRow('Pitch', fixture.pitchType.name.toUpperCase()),
          _infoRow('Weather', fixture.weather.name.toUpperCase()),
          _infoRow('Match Day', '${fixture.matchDay}'),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(color: Colors.white38, fontSize: 12))),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.white70, fontSize: 12))),
        ],
      ),
    );
  }

  Widget _buildPlayerOfMatch(BuildContext context, GameState gs) {
    // Find the best performer from this match based on season stats change
    // We use a heuristic based on the match teams
    final homePlayers = gs.getSquad(fixture.homeTeamId);
    final awayPlayers = gs.getSquad(fixture.awayTeamId);
    final allPlayers = [...homePlayers, ...awayPlayers];

    // Find top run scorer and top wicket taker
    PlayerSeasonStats? topBatStats;
    PlayerSeasonStats? topBowlStats;
    String topBatName = '';
    String topBowlName = '';

    for (final p in allPlayers) {
      final stats = gs.seasonStats[p.id];
      if (stats == null) continue;
      if (topBatStats == null || stats.runs > topBatStats.runs) {
        topBatStats = stats;
        topBatName = p.shortName;
      }
      if (stats.wickets > 0 && (topBowlStats == null || stats.wickets > topBowlStats.wickets)) {
        topBowlStats = stats;
        topBowlName = p.shortName;
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CricketColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CricketColors.accentGold.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('TOP PERFORMERS (SEASON)', style: TextStyle(
            color: CricketColors.accentGold, fontSize: 11,
            fontWeight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 10),
          if (topBatStats != null) Row(
            children: [
              const Icon(Icons.sports_cricket, color: CricketColors.accentOrange, size: 16),
              const SizedBox(width: 8),
              Text(topBatName, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
              const Spacer(),
              Text('${topBatStats.runs} runs (SR ${topBatStats.battingSR.toStringAsFixed(0)})',
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
          if (topBowlStats != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.gps_fixed, color: CricketColors.sixPurple, size: 16),
                const SizedBox(width: 8),
                Text(topBowlName, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                const Spacer(),
                Text('${topBowlStats.wickets} wickets (Econ ${topBowlStats.economy.toStringAsFixed(1)})',
                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTopPerformers(BuildContext context, GameState gs) {
    // Show top 3 run scorers and top 3 wicket takers from both teams in season
    final homePlayers = gs.getSquad(fixture.homeTeamId);
    final awayPlayers = gs.getSquad(fixture.awayTeamId);
    final allPlayers = [...homePlayers, ...awayPlayers];

    // Sort by season runs
    final batters = allPlayers.where((p) {
      final s = gs.seasonStats[p.id];
      return s != null && s.inningsBatted > 0;
    }).toList()
      ..sort((a, b) {
        final sa = gs.seasonStats[a.id]!;
        final sb = gs.seasonStats[b.id]!;
        return sb.runs.compareTo(sa.runs);
      });

    final bowlers = allPlayers.where((p) {
      final s = gs.seasonStats[p.id];
      return s != null && s.wickets > 0;
    }).toList()
      ..sort((a, b) {
        final sa = gs.seasonStats[a.id]!;
        final sb = gs.seasonStats[b.id]!;
        return sb.wickets.compareTo(sa.wickets);
      });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CricketColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('SEASON STATS — MATCH TEAMS', style: TextStyle(
            color: CricketColors.accentGold, fontSize: 11,
            fontWeight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 12),

          // Top batters
          const Text('Top Run Scorers', style: TextStyle(color: Colors.white54, fontSize: 11)),
          const SizedBox(height: 6),
          ...batters.take(5).map((p) {
            final s = gs.seasonStats[p.id]!;
            final teamShort = gs.getTeamShort(p.teamId);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(width: 30, child: Text(teamShort, style: const TextStyle(color: Colors.white24, fontSize: 10))),
                  const SizedBox(width: 6),
                  Expanded(child: Text(p.shortName, style: const TextStyle(color: Colors.white70, fontSize: 12))),
                  Text('${s.runs}', style: const TextStyle(color: CricketColors.accentGold, fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 6),
                  SizedBox(width: 50, child: Text('SR ${s.battingSR.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.white38, fontSize: 10))),
                ],
              ),
            );
          }),

          const SizedBox(height: 14),
          const Text('Top Wicket Takers', style: TextStyle(color: Colors.white54, fontSize: 11)),
          const SizedBox(height: 6),
          ...bowlers.take(5).map((p) {
            final s = gs.seasonStats[p.id]!;
            final teamShort = gs.getTeamShort(p.teamId);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(width: 30, child: Text(teamShort, style: const TextStyle(color: Colors.white24, fontSize: 10))),
                  const SizedBox(width: 6),
                  Expanded(child: Text(p.shortName, style: const TextStyle(color: Colors.white70, fontSize: 12))),
                  Text('${s.wickets}', style: const TextStyle(color: CricketColors.sixPurple, fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 6),
                  SizedBox(width: 50, child: Text('Econ ${s.economy.toStringAsFixed(1)}',
                    style: const TextStyle(color: Colors.white38, fontSize: 10))),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
