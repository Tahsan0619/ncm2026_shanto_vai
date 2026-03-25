import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/enums.dart';
import '../models/player.dart';
import '../services/game_state.dart';
import 'player_profile_screen.dart';

class TransferMarketScreen extends StatefulWidget {
  const TransferMarketScreen({super.key});

  @override
  State<TransferMarketScreen> createState() => _TransferMarketScreenState();
}

class _TransferMarketScreenState extends State<TransferMarketScreen> {
  PlayerRole? _filterRole;
  String _sortBy = 'overall';

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    var freeAgents = gs.freeAgents.toList();

    if (_filterRole != null) {
      freeAgents = freeAgents.where((p) => p.role == _filterRole).toList();
    }

    switch (_sortBy) {
      case 'overall': freeAgents.sort((a, b) => b.overallCA.compareTo(a.overallCA)); break;
      case 'age': freeAgents.sort((a, b) => a.age.compareTo(b.age)); break;
      case 'value': freeAgents.sort((a, b) => b.marketValue.compareTo(a.marketValue)); break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('TRANSFER MARKET'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort, size: 20),
            onSelected: (v) => setState(() => _sortBy = v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'overall', child: Text('By Rating')),
              const PopupMenuItem(value: 'age', child: Text('By Age')),
              const PopupMenuItem(value: 'value', child: Text('By Value')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _filterChip('All', _filterRole == null, () => setState(() => _filterRole = null)),
                _filterChip('BAT', _filterRole == PlayerRole.batsman, () => setState(() => _filterRole = PlayerRole.batsman)),
                _filterChip('BOWL', _filterRole == PlayerRole.bowler, () => setState(() => _filterRole = PlayerRole.bowler)),
                _filterChip('AR', _filterRole == PlayerRole.allrounder, () => setState(() => _filterRole = PlayerRole.allrounder)),
                _filterChip('WK', _filterRole == PlayerRole.keeper, () => setState(() => _filterRole = PlayerRole.keeper)),
              ],
            ),
          ),

          Expanded(
            child: freeAgents.isEmpty
                ? const Center(child: Text('No free agents available',
                    style: TextStyle(color: Colors.white38)))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: freeAgents.length,
                    itemBuilder: (ctx, i) => _playerRow(ctx, gs, freeAgents[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? CricketColors.accentGold : CricketColors.surfaceLight,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(
          color: selected ? CricketColors.primaryDark : Colors.white54,
          fontSize: 12, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _playerRow(BuildContext context, GameState gs, Player player) {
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
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: _roleColor(player.role).withValues(alpha: 0.15),
              ),
              child: Center(child: Text(player.role.shortName,
                style: TextStyle(color: _roleColor(player.role), fontSize: 11, fontWeight: FontWeight.w700))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(player.fullName, style: const TextStyle(
                        color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                      if (player.isOverseas) ...[
                        const SizedBox(width: 6),
                        const Text('OS', style: TextStyle(color: CricketColors.boundaryBlue, fontSize: 9, fontWeight: FontWeight.w700)),
                      ],
                    ],
                  ),
                  Text('${player.age}y · ${player.bowlingStyle != BowlingStyle.none ? player.bowlingStyle.displayName : player.battingStyle == BattingStyle.right ? "RHB" : "LHB"}',
                    style: const TextStyle(color: Colors.white30, fontSize: 11)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${player.overallCA.round()}',
                  style: const TextStyle(color: CricketColors.accentGold, fontSize: 15, fontWeight: FontWeight.w700)),
                Text('₹${(player.marketValue / 100).toStringAsFixed(1)}Cr',
                  style: const TextStyle(color: Colors.white30, fontSize: 11)),
              ],
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: CricketColors.accentGold, size: 20),
              onPressed: () => _signPlayer(gs, player),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }

  void _signPlayer(GameState gs, Player player) {
    final cost = player.marketValue;
    if (gs.userTeam != null && gs.userTeam!.budget >= cost) {
      player.teamId = gs.userTeamId;
      gs.userTeam!.budget -= cost;
      gs.refresh();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${player.fullName} signed for ₹${(cost / 100).toStringAsFixed(1)} Cr!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Insufficient budget!')),
      );
    }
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
