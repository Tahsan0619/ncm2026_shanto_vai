import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/enums.dart';
import '../models/player.dart';
import '../services/game_state.dart';

class PlayerProfileScreen extends StatelessWidget {
  final String playerId;
  const PlayerProfileScreen({super.key, required this.playerId});

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final player = gs.getPlayer(playerId);
    if (player == null) return const Scaffold(body: Center(child: Text('Player not found')));

    final stats = gs.getSeasonStats(playerId);
    final team = player.teamId != null ? gs.getTeam(player.teamId!) : null;
    final injured = gs.injuries.any((i) => i.playerId == playerId && i.gamesRemaining > 0);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [CricketColors.primaryDark, Color(0xFF0A1628)],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            // Header
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: CricketColors.surfaceDark,
              flexibleSpace: FlexibleSpaceBar(
                background: _buildHeader(context, player, team, injured),
              ),
            ),

            // Overall Rating
            SliverToBoxAdapter(child: _buildOverallCard(context, player)),

            // Season Stats
            SliverToBoxAdapter(child: _buildSeasonStats(context, player, stats)),

            // Batting Attributes
            if (player.role != PlayerRole.bowler)
              SliverToBoxAdapter(child: _buildAttributeSection(context, 'BATTING', [
                _Attr('Front Foot', player.batFrontFoot),
                _Attr('Back Foot', player.batBackFoot),
                _Attr('Aggression', player.batAggression),
                _Attr('vs Swing', player.batVsSwing),
                _Attr('vs Seam', player.batVsSeam),
                _Attr('vs Spin', player.batVsSpin),
                _Attr('Power', player.batPower),
                _Attr('Concentration', player.batConcentration),
                _Attr('Death Batting', player.batDeath),
                _Attr('Powerplay', player.batPowerplay),
                _Attr('Running', player.batRunning),
              ])),

            // Bowling Attributes
            if (player.canBowl)
              SliverToBoxAdapter(child: _buildAttributeSection(context,
                player.bowlingStyle.isPace ? 'PACE BOWLING' : 'SPIN BOWLING',
                player.bowlingStyle.isPace ? [
                  _Attr('Pace', player.bowlPace),
                  _Attr('Accuracy', player.bowlAccuracy),
                  _Attr('Swing', player.bowlSwing),
                  _Attr('Seam', player.bowlSeam),
                  _Attr('Slower Ball', player.bowlSlowerBall),
                  _Attr('Bouncer', player.bowlBouncer),
                  _Attr('Yorker', player.bowlYorker),
                  _Attr('Death Bowling', player.bowlDeath),
                  _Attr('New Ball', player.bowlNewBall),
                  _Attr('Variation', player.bowlVariation),
                ] : [
                  _Attr('Off Spin', player.bowlOffSpin),
                  _Attr('Leg Spin', player.bowlLegSpin),
                  _Attr('Googly', player.bowlGoogly),
                  _Attr('Doosra', player.bowlDoosra),
                  _Attr('Arm Ball', player.bowlArmBall),
                  _Attr('Flight', player.bowlFlight),
                  _Attr('Accuracy', player.bowlSpinAccuracy),
                  _Attr('Middle Overs', player.bowlMiddleOvers),
                ],
              )),

            // Fielding
            SliverToBoxAdapter(child: _buildAttributeSection(context, 'FIELDING', [
              _Attr('Catching', player.fieldCatching),
              _Attr('Slip Catching', player.fieldSlipCatching),
              _Attr('Ground', player.fieldGround),
              _Attr('Throwing', player.fieldThrowing),
              _Attr('Agility', player.fieldAgility),
              if (player.role == PlayerRole.keeper) _Attr('Keeping/Stumping', player.keepStumping),
            ])),

            // Mental
            SliverToBoxAdapter(child: _buildAttributeSection(context, 'MENTAL', [
              _Attr('Experience', player.experience),
              _Attr('Pressure', player.pressureHandling),
              _Attr('Personality', player.personality),
              _Attr('Determination', player.determination),
            ])),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Player player, team, bool injured) {
    final primary = team != null ? CricketColors.teamPrimary(team.shortName) : CricketColors.surfaceLight;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [primary.withValues(alpha: 0.3), CricketColors.primaryDark],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 50, 20, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _roleColor(player.role), borderRadius: BorderRadius.circular(6)),
                          child: Text(player.role.shortName,
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                        ),
                        if (player.isOverseas) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: CricketColors.boundaryBlue.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6)),
                            child: const Text('OVERSEAS', style: TextStyle(color: CricketColors.boundaryBlue, fontSize: 10, fontWeight: FontWeight.w700)),
                          ),
                        ],
                        if (injured) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: CricketColors.wicketRed.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6)),
                            child: const Text('INJURED', style: TextStyle(color: CricketColors.wicketRed, fontSize: 10, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(player.fullName, style: Theme.of(context).textTheme.displaySmall),
                    Text('${player.age} years · ${player.nationality}',
                      style: const TextStyle(color: Colors.white54, fontSize: 13)),
                  ],
                ),
              ),
              // OVR badge
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [CricketColors.accentGold, CricketColors.accentOrange],
                  ),
                ),
                child: Center(
                  child: Text('${player.overallCA.round()}',
                    style: const TextStyle(color: CricketColors.primaryDark,
                      fontSize: 22, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverallCard(BuildContext context, Player player) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _miniStat(context, 'Form', '${player.form}', _formColor(player.form)),
          const SizedBox(width: 8),
          _miniStat(context, 'Fitness', '${player.fitness}',
            player.fitness > 70 ? CricketColors.formExcellent : player.fitness > 40 ? CricketColors.formAverage : CricketColors.wicketRed),
          const SizedBox(width: 8),
          _miniStat(context, 'Morale', '${player.morale}',
            player.morale > 70 ? CricketColors.formExcellent : player.morale > 40 ? CricketColors.formAverage : CricketColors.wicketRed),
          const SizedBox(width: 8),
          _miniStat(context, 'Potential', '${player.potentialAbility}', CricketColors.sixPurple),
        ],
      ),
    );
  }

  Widget _miniStat(BuildContext context, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: CricketColors.surfaceCard,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildSeasonStats(BuildContext context, Player player, stats) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CricketColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('SEASON STATS', style: TextStyle(
            color: CricketColors.accentGold, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _statItem('Matches', '${stats.matches}')),
              Expanded(child: _statItem('Runs', '${stats.runs}')),
              Expanded(child: _statItem('Avg', stats.battingAvg.toStringAsFixed(1))),
              Expanded(child: _statItem('SR', stats.battingSR.toStringAsFixed(1))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _statItem('Highest', '${stats.highest}')),
              Expanded(child: _statItem('50s/100s', '${stats.fifties}/${stats.hundreds}')),
              Expanded(child: _statItem('Wkts', '${stats.wickets}')),
              Expanded(child: _statItem('Econ', stats.economy.toStringAsFixed(1))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ],
    );
  }

  Widget _buildAttributeSection(BuildContext context, String title, List<_Attr> attrs) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CricketColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(
            color: CricketColors.accentGold, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 12),
          ...attrs.map((a) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SizedBox(width: 120, child: Text(a.name, style: const TextStyle(color: Colors.white54, fontSize: 12))),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: a.value / 99,
                      backgroundColor: CricketColors.surfaceLight,
                      valueColor: AlwaysStoppedAnimation(_attrColor(a.value)),
                      minHeight: 6,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 28,
                  child: Text('${a.value}', textAlign: TextAlign.right,
                    style: TextStyle(color: _attrColor(a.value), fontSize: 13, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Color _attrColor(int v) {
    if (v >= 80) return CricketColors.formExcellent;
    if (v >= 65) return CricketColors.formGood;
    if (v >= 50) return CricketColors.formAverage;
    if (v >= 35) return CricketColors.formPoor;
    return CricketColors.formTerrible;
  }

  Color _formColor(int v) {
    if (v >= 80) return CricketColors.formExcellent;
    if (v >= 65) return CricketColors.formGood;
    if (v >= 50) return CricketColors.formAverage;
    if (v >= 35) return CricketColors.formPoor;
    return CricketColors.formTerrible;
  }

  Color _roleColor(PlayerRole role) {
    switch (role) {
      case PlayerRole.batsman: return CricketColors.boundaryBlue;
      case PlayerRole.bowler: return CricketColors.wicketRed;
      case PlayerRole.allrounder: return CricketColors.formExcellent;
      case PlayerRole.keeper: return CricketColors.sixPurple;
    }
  }
}

class _Attr {
  final String name;
  final int value;
  const _Attr(this.name, this.value);
}
