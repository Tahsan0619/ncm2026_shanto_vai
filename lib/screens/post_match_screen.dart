import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/enums.dart';
import '../models/game_models.dart';
import '../engine/match_engine.dart';
import '../services/game_state.dart';
import 'home_screen.dart';

class PostMatchScreen extends StatelessWidget {
  final MatchFixture fixture;
  final MatchResult result;
  const PostMatchScreen({super.key, required this.fixture, required this.result});

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final homeTeam = gs.getTeam(fixture.homeTeamId);
    final awayTeam = gs.getTeam(fixture.awayTeamId);
    final winner = fixture.winnerId != null ? gs.getTeam(fixture.winnerId!) : null;

    return Scaffold(
      backgroundColor: CricketColors.primaryDark,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    // Result header
                    _buildResultHeader(context, gs, homeTeam, awayTeam, winner),

                    // Tabs
                    Container(
                      color: CricketColors.surfaceDark,
                      child: const TabBar(
                        indicatorColor: CricketColors.accentGold,
                        tabs: [Tab(text: '1ST INNINGS'), Tab(text: '2ND INNINGS')],
                      ),
                    ),

                    // Scorecard
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildInningsCard(context, gs, result.innings1, 1),
                          _buildInningsCard(context, gs, result.innings2, 2),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Continue button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushAndRemoveUntil(context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (route) => false),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: const Text('CONTINUE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultHeader(BuildContext context, GameState gs, homeTeam, awayTeam, winner) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [CricketColors.surfaceDark, CricketColors.surface],
        ),
      ),
      child: Column(
        children: [
          Text('MATCH RESULT', style: TextStyle(
            color: CricketColors.accentGold, fontSize: 11,
            fontWeight: FontWeight.w700, letterSpacing: 3)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _teamScoreCol(homeTeam, fixture.innings1Score, fixture.innings1Wickets,
                fixture.innings1Overs, fixture.battingFirstTeamId == fixture.homeTeamId),
              Column(
                children: [
                  const Text('VS', style: TextStyle(color: Colors.white24, fontSize: 14)),
                ],
              ),
              _teamScoreCol(awayTeam, fixture.innings2Score, fixture.innings2Wickets,
                fixture.innings2Overs, fixture.battingFirstTeamId != fixture.homeTeamId),
            ],
          ),
          const SizedBox(height: 12),
          // Win summary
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
    final winnerName = gs.getTeamShort(fixture.winnerId);
    final margin = fixture.winMargin ?? 0;
    if (fixture.winType == WinType.runs) return '$winnerName won by $margin runs';
    if (fixture.winType == WinType.wickets) return '$winnerName won by $margin wickets';
    return '$winnerName won';
  }

  Widget _teamScoreCol(team, int? score, int? wickets, double? overs, bool battedFirst) {
    if (team == null) return const SizedBox();
    final primary = CricketColors.teamPrimary(team.shortName);

    final oversStr = overs != null ? '${overs.toInt()}.${((overs - overs.toInt()) * 10).round()}' : '0.0';

    return Column(
      children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [primary, primary.withValues(alpha: 0.4)]),
          ),
          child: Center(child: Text(team.logoEmoji, style: const TextStyle(fontSize: 22))),
        ),
        const SizedBox(height: 6),
        Text(team.shortName, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
        Text('${score ?? 0}/${wickets ?? 0}', style: const TextStyle(
          color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
        Text('($oversStr ov)', style: const TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }

  Widget _buildInningsCard(BuildContext context, GameState gs, InningsState innings, int inningsNum) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Batting
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: CricketColors.surfaceCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('BATTING', style: TextStyle(
                  color: CricketColors.accentGold, fontSize: 11,
                  fontWeight: FontWeight.w700, letterSpacing: 2)),
                const SizedBox(height: 8),
                // Header
                const Row(
                  children: [
                    Expanded(flex: 3, child: Text('Batter', style: TextStyle(color: Colors.white24, fontSize: 10))),
                    SizedBox(width: 35, child: Text('R', textAlign: TextAlign.center, style: TextStyle(color: Colors.white24, fontSize: 10))),
                    SizedBox(width: 35, child: Text('B', textAlign: TextAlign.center, style: TextStyle(color: Colors.white24, fontSize: 10))),
                    SizedBox(width: 25, child: Text('4s', textAlign: TextAlign.center, style: TextStyle(color: Colors.white24, fontSize: 10))),
                    SizedBox(width: 25, child: Text('6s', textAlign: TextAlign.center, style: TextStyle(color: Colors.white24, fontSize: 10))),
                    SizedBox(width: 40, child: Text('SR', textAlign: TextAlign.center, style: TextStyle(color: Colors.white24, fontSize: 10))),
                  ],
                ),
                const Divider(height: 8),
                ...innings.batterStats.values.map((b) {
                  final player = gs.getPlayer(b.playerId);
                  final isHighScore = b.runs >= 50;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(player?.shortName ?? '???',
                                style: TextStyle(
                                  color: isHighScore ? CricketColors.accentGold : Colors.white,
                                  fontSize: 12, fontWeight: isHighScore ? FontWeight.w700 : FontWeight.w500)),
                              Text(b.isOut
                                ? '${b.dismissalType?.name ?? "out"}'
                                : 'not out',
                                style: TextStyle(color: b.isOut ? CricketColors.wicketRed : CricketColors.formExcellent, fontSize: 9)),
                            ],
                          ),
                        ),
                        SizedBox(width: 35, child: Text('${b.runs}', textAlign: TextAlign.center,
                          style: TextStyle(color: isHighScore ? CricketColors.accentGold : Colors.white,
                            fontSize: 13, fontWeight: FontWeight.w700))),
                        SizedBox(width: 35, child: Text('${b.ballsFaced}', textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white54, fontSize: 12))),
                        SizedBox(width: 25, child: Text('${b.fours}', textAlign: TextAlign.center,
                          style: const TextStyle(color: CricketColors.boundaryBlue, fontSize: 12))),
                        SizedBox(width: 25, child: Text('${b.sixes}', textAlign: TextAlign.center,
                          style: const TextStyle(color: CricketColors.sixPurple, fontSize: 12))),
                        SizedBox(width: 40, child: Text(b.strikeRate.toStringAsFixed(0), textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white38, fontSize: 11))),
                      ],
                    ),
                  );
                }),
                const Divider(height: 12),
                Row(
                  children: [
                    const Expanded(flex: 3, child: Text('Total', style: TextStyle(color: Colors.white54, fontSize: 12))),
                    Text('${innings.totalRuns}/${innings.wickets} (${innings.oversDisplay})',
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Bowling
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: CricketColors.surfaceCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('BOWLING', style: TextStyle(
                  color: CricketColors.accentGold, fontSize: 11,
                  fontWeight: FontWeight.w700, letterSpacing: 2)),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Expanded(flex: 3, child: Text('Bowler', style: TextStyle(color: Colors.white24, fontSize: 10))),
                    SizedBox(width: 35, child: Text('O', textAlign: TextAlign.center, style: TextStyle(color: Colors.white24, fontSize: 10))),
                    SizedBox(width: 35, child: Text('R', textAlign: TextAlign.center, style: TextStyle(color: Colors.white24, fontSize: 10))),
                    SizedBox(width: 30, child: Text('W', textAlign: TextAlign.center, style: TextStyle(color: Colors.white24, fontSize: 10))),
                    SizedBox(width: 40, child: Text('Econ', textAlign: TextAlign.center, style: TextStyle(color: Colors.white24, fontSize: 10))),
                  ],
                ),
                const Divider(height: 8),
                ...innings.bowlerStats.values.map((b) {
                  final player = gs.getPlayer(b.playerId);
                  final isGreat = b.wickets >= 3;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(player?.shortName ?? '???',
                            style: TextStyle(
                              color: isGreat ? CricketColors.accentGold : Colors.white,
                              fontSize: 12, fontWeight: isGreat ? FontWeight.w700 : FontWeight.w500)),
                        ),
                        SizedBox(width: 35, child: Text(b.oversDisplay, textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white54, fontSize: 12))),
                        SizedBox(width: 35, child: Text('${b.runsConceded}', textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 12))),
                        SizedBox(width: 30, child: Text('${b.wickets}', textAlign: TextAlign.center,
                          style: TextStyle(color: isGreat ? CricketColors.accentGold : CricketColors.wicketRed,
                            fontSize: 13, fontWeight: FontWeight.w700))),
                        SizedBox(width: 40, child: Text(b.economy.toStringAsFixed(1), textAlign: TextAlign.center,
                          style: TextStyle(color: b.economy < 8 ? CricketColors.formExcellent : CricketColors.formPoor, fontSize: 11))),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Over-by-over
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: CricketColors.surfaceCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('OVER SUMMARY', style: TextStyle(
                  color: CricketColors.accentGold, fontSize: 11,
                  fontWeight: FontWeight.w700, letterSpacing: 2)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: innings.overSummaries.map((o) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: CricketColors.surfaceLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Column(
                        children: [
                          Text('Ov ${o.overNum}', style: const TextStyle(color: Colors.white24, fontSize: 9)),
                          Text('${o.runs}', style: TextStyle(
                            color: o.wickets > 0 ? CricketColors.wicketRed :
                                   o.runs >= 12 ? CricketColors.sixPurple :
                                   o.runs <= 4 ? CricketColors.formExcellent : Colors.white,
                            fontSize: 14, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
