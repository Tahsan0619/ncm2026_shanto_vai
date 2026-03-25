import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/enums.dart';
import '../models/player.dart';
import '../services/game_state.dart';

class AuctionScreen extends StatefulWidget {
  const AuctionScreen({super.key});

  @override
  State<AuctionScreen> createState() => _AuctionScreenState();
}

class _AuctionScreenState extends State<AuctionScreen> {
  List<Player> _auctionPool = [];
  int _currentPlayerIndex = 0;
  int _currentBid = 0;
  String? _highestBidderId;
  bool _auctionStarted = false;
  bool _auctionDone = false;
  bool _userPassed = false; // user passed on this player
  int _round = 1; // 1 = first round, 2 = second round (unsold players)
  final _rng = Random();

  // Tracking
  final List<_AuctionRecord> _soldPlayers = [];
  final List<Player> _unsoldPlayers = [];
  final Map<String, int> _teamSpend = {}; // teamId -> total spend

  @override
  void initState() {
    super.initState();
    final gs = context.read<GameState>();
    _auctionPool = gs.freeAgents.toList()..shuffle(_rng);
    // Take up to 40 players for a larger pool
    if (_auctionPool.length > 40) _auctionPool = _auctionPool.take(40).toList();
  }

  Player? get _currentPlayer =>
      _currentPlayerIndex < _auctionPool.length ? _auctionPool[_currentPlayerIndex] : null;

  int _basePrice(Player p) {
    final base = (p.marketValue * 0.5 ~/ 10) * 10;
    final price = _round == 2 ? (base * 0.6).round() : base;
    return price.clamp(20, 5000);
  }

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('AUCTION ROOM'),
        actions: [
          if (_auctionStarted && !_auctionDone)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '₹${(gs.userTeam!.budget / 100).toStringAsFixed(1)} Cr',
                  style: const TextStyle(color: CricketColors.accentGold, fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_auctionStarted && !_auctionDone) ...[
              _buildPreAuction(gs),
            ] else if (_auctionDone) ...[
              _buildAuctionSummary(gs),
            ] else if (_currentPlayer != null) ...[
              _buildPlayerCard(gs, _currentPlayer!),
              const SizedBox(height: 16),
              _buildBiddingPanel(gs),
              const SizedBox(height: 12),
              _buildProgressBar(),
              const SizedBox(height: 8),
              _buildRecentSales(gs),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPreAuction(GameState gs) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: CricketColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text('🏏', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          const Text('PLAYER AUCTION', style: TextStyle(
            color: CricketColors.accentGold, fontSize: 20,
            fontWeight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 8),
          Text('${_auctionPool.length} players available',
            style: const TextStyle(color: Colors.white54)),
          const SizedBox(height: 6),
          Text('Your budget: ₹${(gs.userTeam!.budget / 100).toStringAsFixed(1)} Cr',
            style: const TextStyle(color: CricketColors.accentGold, fontSize: 14)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => setState(() {
              _auctionStarted = true;
              _currentBid = _basePrice(_currentPlayer!);
              _highestBidderId = null;
              _userPassed = false;
            }),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32)),
            child: const Text('START AUCTION', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildBiddingPanel(GameState gs) {
    final canBid = !_userPassed && gs.userTeam!.budget >= _currentBid + 25;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CricketColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('ROUND $_round', style: const TextStyle(
                color: Colors.white38, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1)),
              const Text('CURRENT BID', style: TextStyle(
                color: CricketColors.accentGold, fontSize: 12,
                fontWeight: FontWeight.w700, letterSpacing: 2)),
            ],
          ),
          const SizedBox(height: 8),
          Text('₹${(_currentBid / 100).toStringAsFixed(2)} Cr',
            style: const TextStyle(color: CricketColors.accentGold,
              fontSize: 32, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          if (_highestBidderId != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _highestBidderId == gs.userTeamId
                    ? CricketColors.formExcellent.withValues(alpha: 0.15)
                    : CricketColors.wicketRed.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6)),
              child: Text(
                _highestBidderId == gs.userTeamId
                    ? '✓ YOUR BID'
                    : '${gs.getTeamShort(_highestBidderId)} leading',
                style: TextStyle(
                  color: _highestBidderId == gs.userTeamId ? CricketColors.formExcellent : CricketColors.wicketRed,
                  fontSize: 12, fontWeight: FontWeight.w700),
              ),
            )
          else
            const Text('No bids yet', style: TextStyle(color: Colors.white24, fontSize: 12)),
          const SizedBox(height: 16),

          if (!_userPassed) ...[
            Row(
              children: [
                Expanded(child: OutlinedButton(
                  onPressed: canBid ? () => _placeBid(gs, 25) : null,
                  child: const Text('+25L'),
                )),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton(
                  onPressed: canBid ? () => _placeBid(gs, 50) : null,
                  child: const Text('+50L'),
                )),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(
                  onPressed: gs.userTeam!.budget >= _currentBid + 100 ? () => _placeBid(gs, 100) : null,
                  child: const Text('+1Cr'),
                )),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => _passOnPlayer(gs),
                child: const Text('PASS', style: TextStyle(color: CricketColors.wicketRed, fontWeight: FontWeight.w700)),
              ),
            ),
          ] else ...[
            // User passed — show what's happening
            const Text('You passed — AI teams are bidding...',
              style: TextStyle(color: Colors.white38, fontSize: 13)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _finalizeBidding(gs),
                style: ElevatedButton.styleFrom(backgroundColor: CricketColors.accentOrange),
                child: Text(
                  _highestBidderId != null ? 'SOLD →' : 'UNSOLD — NEXT →',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = (_currentPlayerIndex + 1) / _auctionPool.length;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white.withValues(alpha: 0.06),
            valueColor: const AlwaysStoppedAnimation(CricketColors.accentGold),
            minHeight: 4,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Player ${_currentPlayerIndex + 1} of ${_auctionPool.length}',
              style: const TextStyle(color: Colors.white24, fontSize: 11)),
            Text('Sold: ${_soldPlayers.length}  Unsold: ${_unsoldPlayers.length}',
              style: const TextStyle(color: Colors.white24, fontSize: 11)),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentSales(GameState gs) {
    if (_soldPlayers.isEmpty) return const SizedBox();
    final recent = _soldPlayers.reversed.take(3).toList();
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CricketColors.surfaceCard,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('RECENT SALES', style: TextStyle(
            color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1)),
          const SizedBox(height: 6),
          ...recent.map((r) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Expanded(child: Text(r.player.shortName,
                  style: const TextStyle(color: Colors.white70, fontSize: 12))),
                Text('→ ${gs.getTeamShort(r.teamId)}',
                  style: const TextStyle(color: Colors.white38, fontSize: 11)),
                const SizedBox(width: 8),
                Text('₹${(r.price / 100).toStringAsFixed(1)}Cr',
                  style: const TextStyle(color: CricketColors.accentGold, fontSize: 11, fontWeight: FontWeight.w600)),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildAuctionSummary(GameState gs) {
    // Sort sold by price descending
    final sortedSold = List<_AuctionRecord>.from(_soldPlayers)
      ..sort((a, b) => b.price.compareTo(a.price));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [CricketColors.surfaceDark, CricketColors.surface]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: CricketColors.accentGold.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              const Text('✅', style: TextStyle(fontSize: 40)),
              const SizedBox(height: 8),
              const Text('AUCTION COMPLETE', style: TextStyle(
                color: CricketColors.accentGold, fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _summaryCircle('SOLD', '${_soldPlayers.length}', CricketColors.formExcellent),
                  _summaryCircle('UNSOLD', '${_unsoldPlayers.length}', CricketColors.wicketRed),
                  _summaryCircle('TOTAL', '${_auctionPool.length}', CricketColors.accentGold),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Your team purchases
        _buildTeamPurchases(gs, gs.userTeamId!, 'YOUR PURCHASES'),
        const SizedBox(height: 12),

        // All team spending
        _buildTeamSpending(gs),
        const SizedBox(height: 12),

        // Top buys
        if (sortedSold.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: CricketColors.surfaceCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TOP BUYS', style: TextStyle(
                  color: CricketColors.accentGold, fontSize: 11,
                  fontWeight: FontWeight.w700, letterSpacing: 2)),
                const SizedBox(height: 8),
                ...sortedSold.take(8).map((r) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.player.shortName, style: const TextStyle(
                            color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                          Text('${r.player.role.displayName} · OVR ${r.player.overallCA.round()}',
                            style: const TextStyle(color: Colors.white38, fontSize: 10)),
                        ],
                      )),
                      Text(gs.getTeamShort(r.teamId),
                        style: const TextStyle(color: Colors.white54, fontSize: 11)),
                      const SizedBox(width: 10),
                      Text('₹${(r.price / 100).toStringAsFixed(1)} Cr',
                        style: const TextStyle(color: CricketColors.accentGold, fontSize: 13, fontWeight: FontWeight.w700)),
                    ],
                  ),
                )),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Unsold players
        if (_unsoldPlayers.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: CricketColors.surfaceCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('UNSOLD PLAYERS (${_unsoldPlayers.length})', style: const TextStyle(
                  color: CricketColors.wicketRed, fontSize: 11,
                  fontWeight: FontWeight.w700, letterSpacing: 1)),
                const SizedBox(height: 8),
                ..._unsoldPlayers.map((p) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text('${p.shortName} (${p.role.displayName}, OVR ${p.overallCA.round()})',
                    style: const TextStyle(color: Colors.white38, fontSize: 12)),
                )),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        ElevatedButton(
          onPressed: () {
            gs.startLeaguePhase();
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16)),
          child: const Text('CONTINUE TO LEAGUE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _summaryCircle(String label, String value, Color color) {
    return Column(
      children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.15),
          ),
          child: Center(child: Text(value, style: TextStyle(
            color: color, fontSize: 20, fontWeight: FontWeight.w800))),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ],
    );
  }

  Widget _buildTeamPurchases(GameState gs, String teamId, String title) {
    final purchases = _soldPlayers.where((r) => r.teamId == teamId).toList();
    if (purchases.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: CricketColors.surfaceCard, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(
              color: CricketColors.accentGold, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 2)),
            const SizedBox(height: 8),
            const Text('No players purchased', style: TextStyle(color: Colors.white38, fontSize: 12)),
          ],
        ),
      );
    }

    final totalSpend = purchases.fold<int>(0, (s, r) => s + r.price);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: CricketColors.surfaceCard, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(
                color: CricketColors.accentGold, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 2)),
              Text('Total: ₹${(totalSpend / 100).toStringAsFixed(1)} Cr',
                style: const TextStyle(color: CricketColors.accentGold, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 8),
          ...purchases.map((r) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Expanded(child: Text(r.player.shortName, style: const TextStyle(color: Colors.white70, fontSize: 12))),
                Text(r.player.role.displayName, style: const TextStyle(color: Colors.white24, fontSize: 10)),
                const SizedBox(width: 10),
                Text('₹${(r.price / 100).toStringAsFixed(1)} Cr',
                  style: const TextStyle(color: CricketColors.accentGold, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildTeamSpending(GameState gs) {
    final entries = _teamSpend.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: CricketColors.surfaceCard, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('TEAM SPENDING', style: TextStyle(
            color: CricketColors.accentGold, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 8),
          ...entries.map((e) {
            final count = _soldPlayers.where((r) => r.teamId == e.key).length;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(width: 40, child: Text(gs.getTeamShort(e.key),
                    style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: entries.first.value > 0 ? e.value / entries.first.value : 0,
                        backgroundColor: Colors.white.withValues(alpha: 0.06),
                        valueColor: AlwaysStoppedAnimation(
                          e.key == gs.userTeamId ? CricketColors.accentGold : CricketColors.boundaryBlue),
                        minHeight: 6,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('$count players',
                    style: const TextStyle(color: Colors.white38, fontSize: 10)),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 60,
                    child: Text('₹${(e.value / 100).toStringAsFixed(1)}Cr',
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPlayerCard(GameState gs, Player player) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [CricketColors.surfaceCard, CricketColors.surface],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CricketColors.accentGold.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: CricketColors.accentGold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6)),
                child: Text(player.role.displayName,
                  style: const TextStyle(color: CricketColors.accentGold, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
              if (player.isOverseas) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  decoration: BoxDecoration(
                    color: CricketColors.boundaryBlue.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6)),
                  child: const Text('OVERSEAS', style: TextStyle(color: CricketColors.boundaryBlue, fontSize: 10, fontWeight: FontWeight.w700)),
                ),
              ],
              const Spacer(),
              Container(
                width: 48, height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [CricketColors.accentGold, CricketColors.accentOrange]),
                ),
                child: Center(child: Text('${player.overallCA.round()}',
                  style: const TextStyle(color: CricketColors.primaryDark, fontSize: 18, fontWeight: FontWeight.w800))),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(player.fullName, style: const TextStyle(
            color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('${player.age}y · ${player.battingStyle == BattingStyle.right ? "RHB" : "LHB"}'
              '${player.bowlingStyle != BowlingStyle.none ? " · ${player.bowlingStyle.displayName}" : ""}',
            style: const TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 6),
          Text('Base: ₹${(_basePrice(player) / 100).toStringAsFixed(2)} Cr',
            style: const TextStyle(color: Colors.white38, fontSize: 12)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _miniStat('BAT', player.battingCA.round()),
              _miniStat('BOWL', player.bowlingCA.round()),
              _miniStat('FIELD', ((player.fieldCatching + player.fieldGround + player.fieldAgility) / 3).round()),
              _miniStat('EXP', player.experience),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, int value) {
    return Column(
      children: [
        Text('$value', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ],
    );
  }

  void _placeBid(GameState gs, int increment) {
    setState(() {
      _currentBid += increment;
      _highestBidderId = gs.userTeamId;
      _userPassed = false;

      // AI teams may counter-bid
      _runAIBidRound(gs, excludeUser: false);
    });
  }

  void _passOnPlayer(GameState gs) {
    setState(() {
      _userPassed = true;

      // If user had highest bid, that still stands — but user is "passing" on raising further
      // AI teams can still bid
      _runAIBidRound(gs, excludeUser: true);
    });
  }

  void _runAIBidRound(GameState gs, {required bool excludeUser}) {
    // Multiple rounds of AI bidding
    int rounds = 2 + _rng.nextInt(3); // 2-4 rounds of AI bidding
    for (int r = 0; r < rounds; r++) {
      bool anyBid = false;
      for (final team in gs.teams) {
        if (team.id == gs.userTeamId) continue;
        if (team.id == _highestBidderId) continue; // already leading
        final squadSize = gs.getSquad(team.id).length;
        if (squadSize >= 18) continue; // squad full
        if (team.budget < _currentBid + 25) continue;

        // AI interest based on player quality, team need, budget
        final ovr = _currentPlayer!.overallCA;
        final budgetRatio = team.budget / (_currentBid + 25);
        final needFactor = squadSize < 14 ? 1.5 : 1.0;
        final interest = (ovr / 100) * 0.5 * needFactor * (budgetRatio > 3 ? 1.2 : budgetRatio > 1.5 ? 1.0 : 0.5);

        if (_rng.nextDouble() < interest * 0.45) {
          final inc = [25, 25, 50][_rng.nextInt(3)];
          _currentBid += inc;
          _highestBidderId = team.id;
          anyBid = true;
        }
      }
      if (!anyBid) break;
    }
  }

  void _finalizeBidding(GameState gs) {
    _sellOrUnsell(gs);
    _advanceToNext(gs);
  }

  void _sellOrUnsell(GameState gs) {
    final player = _currentPlayer;
    if (player == null) return;

    if (_highestBidderId != null) {
      // SOLD
      player.teamId = _highestBidderId;
      final team = gs.getTeam(_highestBidderId!);
      if (team != null) team.budget -= _currentBid;
      _soldPlayers.add(_AuctionRecord(player: player, teamId: _highestBidderId!, price: _currentBid));
      _teamSpend[_highestBidderId!] = (_teamSpend[_highestBidderId!] ?? 0) + _currentBid;
    } else {
      // UNSOLD
      if (_round == 1) {
        _unsoldPlayers.add(player);
      }
      // In round 2, stay unsold permanently (already in list)
    }
  }

  void _advanceToNext(GameState gs) {
    setState(() {
      _currentPlayerIndex++;
      if (_currentPlayerIndex >= _auctionPool.length) {
        if (_round == 1 && _unsoldPlayers.isNotEmpty) {
          // Start second round with unsold players at lower prices
          _round = 2;
          _auctionPool = List.from(_unsoldPlayers);
          _unsoldPlayers.clear();
          _currentPlayerIndex = 0;
          _currentBid = _basePrice(_currentPlayer!);
          _highestBidderId = null;
          _userPassed = false;
        } else {
          _auctionDone = true;
        }
      } else {
        _currentBid = _basePrice(_currentPlayer!);
        _highestBidderId = null;
        _userPassed = false;
      }
    });
    gs.refresh();
  }
}

class _AuctionRecord {
  final Player player;
  final String teamId;
  final int price;
  _AuctionRecord({required this.player, required this.teamId, required this.price});
}
