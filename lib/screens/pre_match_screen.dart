import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/enums.dart';
import '../models/game_models.dart';
import '../services/game_state.dart';
import 'live_match_screen.dart';

class PreMatchScreen extends StatefulWidget {
  final MatchFixture fixture;
  const PreMatchScreen({super.key, required this.fixture});

  @override
  State<PreMatchScreen> createState() => _PreMatchScreenState();
}

class _PreMatchScreenState extends State<PreMatchScreen> {
  late List<String> _selectedXI;

  @override
  void initState() {
    super.initState();
    final gs = context.read<GameState>();
    final squad = gs.userSquad;
    // Auto-select best XI
    _selectedXI = squad.take(11).map((p) => p.id).toList();
  }

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final fixture = widget.fixture;
    final homeTeam = gs.getTeam(fixture.homeTeamId)!;
    final awayTeam = gs.getTeam(fixture.awayTeamId)!;
    final stadium = gs.getStadium(fixture.stadiumId);

    return Scaffold(
      appBar: AppBar(title: const Text('MATCH PREPARATION')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Match card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: CricketColors.surfaceCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: CricketColors.accentGold.withValues(alpha: 0.15)),
              ),
              child: Column(
                children: [
                  Text(fixture.matchType == 'league' ? 'LEAGUE MATCH' : fixture.matchType?.toUpperCase() ?? 'MATCH',
                    style: const TextStyle(color: CricketColors.accentGold, fontSize: 11,
                      fontWeight: FontWeight.w700, letterSpacing: 2)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _teamBig(homeTeam),
                      const Text('VS', style: TextStyle(color: CricketColors.accentGold, fontSize: 22, fontWeight: FontWeight.w700)),
                      _teamBig(awayTeam),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (stadium != null) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.stadium, color: Colors.white24, size: 14),
                        const SizedBox(width: 6),
                        Text(stadium.name, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _infoBadge('Pitch: ${fixture.pitchType.name}', CricketColors.formGood),
                      const SizedBox(width: 8),
                      _infoBadge('Weather: ${fixture.weather.name}', CricketColors.boundaryBlue),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Selected XI
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: CricketColors.surfaceCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('YOUR PLAYING XI', style: TextStyle(
                        color: CricketColors.accentGold, fontSize: 12,
                        fontWeight: FontWeight.w700, letterSpacing: 2)),
                      Text('${_selectedXI.length}/11', style: TextStyle(
                        color: _selectedXI.length == 11 ? CricketColors.formExcellent : CricketColors.wicketRed,
                        fontSize: 13, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...gs.userSquad.map((p) {
                    final selected = _selectedXI.contains(p.id);
                    final injured = gs.injuries.any((i) => i.playerId == p.id && i.gamesRemaining > 0);
                    return GestureDetector(
                      onTap: injured ? null : () {
                        setState(() {
                          if (selected) {
                            _selectedXI.remove(p.id);
                          } else if (_selectedXI.length < 11) {
                            _selectedXI.add(p.id);
                          }
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? CricketColors.accentGold.withValues(alpha: 0.08) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: selected ? CricketColors.accentGold.withValues(alpha: 0.3) :
                              (injured ? CricketColors.wicketRed.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.06)),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked,
                              color: selected ? CricketColors.accentGold :
                                (injured ? CricketColors.wicketRed.withValues(alpha: 0.3) : Colors.white24),
                              size: 18),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                color: _roleColor(p.role).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4)),
                              child: Text(p.role.shortName,
                                style: TextStyle(color: _roleColor(p.role), fontSize: 9, fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(p.fullName,
                              style: TextStyle(color: injured ? Colors.white24 : Colors.white70, fontSize: 13))),
                            if (injured) const Icon(Icons.local_hospital, color: CricketColors.wicketRed, size: 14),
                            if (p.isOverseas) ...[
                              const SizedBox(width: 4),
                              const Text('OS', style: TextStyle(color: CricketColors.boundaryBlue, fontSize: 9, fontWeight: FontWeight.w700)),
                            ],
                            const SizedBox(width: 8),
                            Text('${p.overallCA.round()}',
                              style: const TextStyle(color: CricketColors.accentGold, fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    );
                  }),
                  // Overseas warning
                  Builder(builder: (_) {
                    final overseasCount = _selectedXI.where((id) {
                      final p = gs.getPlayer(id);
                      return p?.isOverseas ?? false;
                    }).length;
                    if (overseasCount > 4) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('⚠️ Max 4 overseas players allowed ($overseasCount selected)',
                          style: const TextStyle(color: CricketColors.wicketRed, fontSize: 12)),
                      );
                    }
                    return const SizedBox();
                  }),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Start match
            ElevatedButton(
              onPressed: _selectedXI.length == 11 ? () => _startMatch(context, gs) : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: CricketColors.accentGold,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.sports_cricket, size: 20),
                  const SizedBox(width: 8),
                  Text('START MATCH',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700,
                      color: _selectedXI.length == 11 ? CricketColors.primaryDark : Colors.white38)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _teamBig(team) {
    final primary = CricketColors.teamPrimary(team.shortName);
    return Column(
      children: [
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [primary, primary.withValues(alpha: 0.4)]),
          ),
          child: Center(child: Text(team.logoEmoji, style: const TextStyle(fontSize: 28))),
        ),
        const SizedBox(height: 6),
        Text(team.shortName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        Text(team.homeCity, style: const TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }

  Widget _infoBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

  Color _roleColor(PlayerRole role) {
    switch (role) {
      case PlayerRole.batsman: return CricketColors.boundaryBlue;
      case PlayerRole.bowler: return CricketColors.wicketRed;
      case PlayerRole.allrounder: return CricketColors.formExcellent;
      case PlayerRole.keeper: return CricketColors.sixPurple;
    }
  }

  void _startMatch(BuildContext context, GameState gs) {
    // Simulate other matches first
    gs.simulateOtherMatches();
    // Navigate to live match
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => LiveMatchScreen(fixture: widget.fixture, userXIOrder: List.generate(11, (i) => i)),
    ));
  }
}
