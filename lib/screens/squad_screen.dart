import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/enums.dart';
import '../models/player.dart';
import '../services/game_state.dart';
import 'player_profile_screen.dart';

class SquadScreen extends StatefulWidget {
  const SquadScreen({super.key});

  @override
  State<SquadScreen> createState() => _SquadScreenState();
}

class _SquadScreenState extends State<SquadScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _sortBy = 'role';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final squad = gs.userSquad;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SQUAD'),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: CricketColors.accentGold,
          tabs: const [
            Tab(text: 'ALL'),
            Tab(text: 'BATSMEN'),
            Tab(text: 'BOWLERS'),
            Tab(text: 'ALL-ROUNDERS'),
            Tab(text: 'KEEPERS'),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort, size: 20),
            onSelected: (v) => setState(() => _sortBy = v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'role', child: Text('Sort by Role')),
              const PopupMenuItem(value: 'overall', child: Text('Sort by Rating')),
              const PopupMenuItem(value: 'form', child: Text('Sort by Form')),
              const PopupMenuItem(value: 'age', child: Text('Sort by Age')),
            ],
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPlayerList(gs, squad),
          _buildPlayerList(gs, squad.where((p) => p.role == PlayerRole.batsman).toList()),
          _buildPlayerList(gs, squad.where((p) => p.role == PlayerRole.bowler).toList()),
          _buildPlayerList(gs, squad.where((p) => p.role == PlayerRole.allrounder).toList()),
          _buildPlayerList(gs, squad.where((p) => p.role == PlayerRole.keeper).toList()),
        ],
      ),
    );
  }

  List<Player> _sortPlayers(List<Player> players) {
    final sorted = List<Player>.from(players);
    switch (_sortBy) {
      case 'overall':
        sorted.sort((a, b) => b.overallCA.compareTo(a.overallCA));
        break;
      case 'form':
        sorted.sort((a, b) => b.form.compareTo(a.form));
        break;
      case 'age':
        sorted.sort((a, b) => a.age.compareTo(b.age));
        break;
      default:
        sorted.sort((a, b) {
          final roleOrder = {PlayerRole.keeper: 0, PlayerRole.batsman: 1, PlayerRole.allrounder: 2, PlayerRole.bowler: 3};
          return (roleOrder[a.role] ?? 4).compareTo(roleOrder[b.role] ?? 4);
        });
    }
    return sorted;
  }

  Widget _buildPlayerList(GameState gs, List<Player> players) {
    final sorted = _sortPlayers(players);

    if (sorted.isEmpty) {
      return const Center(child: Text('No players in this category',
        style: TextStyle(color: Colors.white38)));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: sorted.length,
      itemBuilder: (ctx, i) => _playerCard(ctx, gs, sorted[i]),
    );
  }

  Widget _playerCard(BuildContext context, GameState gs, Player player) {
    final injured = gs.injuries.any((inj) => inj.playerId == player.id && inj.gamesRemaining > 0);

    Color formColor;
    if (player.form >= 80) formColor = CricketColors.formExcellent;
    else if (player.form >= 65) formColor = CricketColors.formGood;
    else if (player.form >= 50) formColor = CricketColors.formAverage;
    else if (player.form >= 35) formColor = CricketColors.formPoor;
    else formColor = CricketColors.formTerrible;

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => PlayerProfileScreen(playerId: player.id),
      )),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: CricketColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: injured ? CricketColors.wicketRed.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            // Role icon + OVR
            Column(
              children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: _roleColor(player.role).withValues(alpha: 0.15),
                  ),
                  child: Center(
                    child: Text(player.role.shortName,
                      style: TextStyle(color: _roleColor(player.role),
                        fontSize: 13, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 4),
                Text('${player.overallCA.round()}',
                  style: TextStyle(
                    color: CricketColors.accentGold, fontSize: 13, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(width: 12),
            // Name & info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(player.fullName, style: const TextStyle(
                        color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                      if (player.isOverseas) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: CricketColors.boundaryBlue.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('OS', style: TextStyle(
                            color: CricketColors.boundaryBlue, fontSize: 9, fontWeight: FontWeight.w700)),
                        ),
                      ],
                      if (injured) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.local_hospital, color: CricketColors.wicketRed, size: 14),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text('${player.age}y · ${player.battingStyle == BattingStyle.right ? "RHB" : "LHB"}'
                      '${player.bowlingStyle != BowlingStyle.none ? " · ${player.bowlingStyle.displayName}" : ""}',
                    style: const TextStyle(color: Colors.white38, fontSize: 11)),
                ],
              ),
            ),
            // Form + Fitness
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: formColor),
                    ),
                    const SizedBox(width: 4),
                    Text('${player.form}', style: TextStyle(color: formColor, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: 50,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: player.fitness / 100,
                      backgroundColor: CricketColors.surfaceLight,
                      valueColor: AlwaysStoppedAnimation(
                        player.fitness > 70 ? CricketColors.formExcellent :
                        player.fitness > 40 ? CricketColors.formAverage : CricketColors.wicketRed,
                      ),
                      minHeight: 4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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
}
