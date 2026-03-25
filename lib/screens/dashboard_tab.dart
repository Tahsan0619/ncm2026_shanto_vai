import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/enums.dart';
import '../services/game_state.dart';
import 'match_detail_screen.dart';
import 'pre_match_screen.dart';
import 'schedule_screen.dart';
import 'inbox_screen.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final team = gs.userTeam;
    if (team == null) return const Center(child: Text('No team selected'));

    final primary = CricketColors.teamPrimary(team.shortName);
    final standing = gs.standings.firstWhere(
      (s) => s.teamId == team.id,
      orElse: () => gs.standings.first,
    );
    final rank = gs.standings.indexOf(standing) + 1;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [CricketColors.primaryDark, Color(0xFF0A1628)],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: _buildHeader(context, gs, team, primary, rank),
              ),

              // Next Match
              if (gs.nextMatch != null)
                SliverToBoxAdapter(
                  child: _buildNextMatchCard(context, gs, gs.nextMatch!),
                ),

              // Quick Stats
              SliverToBoxAdapter(
                child: _buildQuickStats(context, standing),
              ),

              // Recent Results
              SliverToBoxAdapter(
                child: _buildRecentResults(context, gs),
              ),

              // Notifications
              if (gs.notifications.where((n) => n.teamId == gs.userTeamId && !n.isRead).isNotEmpty)
                SliverToBoxAdapter(
                  child: _buildNotifications(context, gs),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 20)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, GameState gs, team, Color primary, int rank) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [primary, primary.withValues(alpha: 0.5)]),
            ),
            child: Center(child: Text(team.logoEmoji, style: const TextStyle(fontSize: 26))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(team.teamName, style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white)),
                Row(
                  children: [
                    Text('Season ${gs.currentSeason}', style: TextStyle(color: Colors.white54, fontSize: 13)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: CricketColors.accentGold.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('#$rank', style: const TextStyle(
                        color: CricketColors.accentGold, fontWeight: FontWeight.w700, fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Inbox
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InboxScreen())),
            child: Stack(
              children: [
                const Icon(Icons.notifications_outlined, color: Colors.white54, size: 26),
                if (gs.unreadNotifications > 0)
                  Positioned(
                    right: 0, top: 0,
                    child: Container(
                      width: 16, height: 16,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: CricketColors.wicketRed,
                      ),
                      child: Center(child: Text('${gs.unreadNotifications}',
                        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white))),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextMatchCard(BuildContext context, GameState gs, fixture) {
    final homeTeam = gs.getTeam(fixture.homeTeamId);
    final awayTeam = gs.getTeam(fixture.awayTeamId);
    if (homeTeam == null || awayTeam == null) return const SizedBox();

    final isHome = fixture.homeTeamId == gs.userTeamId;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [CricketColors.surfaceCard, CricketColors.surface],
        ),
        border: Border.all(color: CricketColors.accentGold.withValues(alpha: 0.3)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => PreMatchScreen(fixture: fixture),
          )),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('NEXT MATCH', style: TextStyle(
                      color: CricketColors.accentGold, fontSize: 11,
                      fontWeight: FontWeight.w700, letterSpacing: 2)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: CricketColors.accentOrange.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('Match Day ${fixture.matchDay}',
                        style: const TextStyle(color: CricketColors.accentOrange, fontSize: 11)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _teamColumn(context, homeTeam),
                    Column(
                      children: [
                        Text('VS', style: TextStyle(
                          color: CricketColors.accentGold,
                          fontSize: 20, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(isHome ? 'HOME' : 'AWAY',
                          style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 1)),
                      ],
                    ),
                    _teamColumn(context, awayTeam),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => PreMatchScreen(fixture: fixture),
                    )),
                    child: const Text('PREPARE FOR MATCH'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _teamColumn(BuildContext context, team) {
    final primary = CricketColors.teamPrimary(team.shortName);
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
        Text(team.shortName, style: const TextStyle(
          color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
      ],
    );
  }

  Widget _buildQuickStats(BuildContext context, standing) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _statBox(context, 'Played', '${standing.played}', CricketColors.boundaryBlue),
          const SizedBox(width: 8),
          _statBox(context, 'Won', '${standing.won}', CricketColors.formExcellent),
          const SizedBox(width: 8),
          _statBox(context, 'Lost', '${standing.lost}', CricketColors.wicketRed),
          const SizedBox(width: 8),
          _statBox(context, 'NRR', standing.nrr.toStringAsFixed(2), CricketColors.accentGold),
        ],
      ),
    );
  }

  Widget _statBox(BuildContext context, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: CricketColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(
              color: color, fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentResults(BuildContext context, GameState gs) {
    final userMatches = gs.completedMatches
        .where((m) => m.homeTeamId == gs.userTeamId || m.awayTeamId == gs.userTeamId)
        .take(5)
        .toList();

    if (userMatches.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: CricketColors.surfaceCard,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(child: Text('No matches played yet',
            style: TextStyle(color: Colors.white38))),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('RECENT RESULTS', style: TextStyle(
                color: CricketColors.accentGold, fontSize: 12,
                fontWeight: FontWeight.w700, letterSpacing: 2)),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScheduleScreen())),
                child: const Text('VIEW ALL', style: TextStyle(color: Colors.white38, fontSize: 11)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...userMatches.map((m) => _resultRow(context, gs, m)),
        ],
      ),
    );
  }

  Widget _resultRow(BuildContext context, GameState gs, fixture) {
    final isHome = fixture.homeTeamId == gs.userTeamId;
    final opponent = isHome ? gs.getTeam(fixture.awayTeamId) : gs.getTeam(fixture.homeTeamId);
    if (opponent == null) return const SizedBox();

    final won = fixture.winnerId == gs.userTeamId;
    final lost = fixture.winnerId != null && fixture.winnerId != gs.userTeamId;

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => MatchDetailScreen(fixture: fixture))),
      child: Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: CricketColors.surfaceCard,
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(
          color: won ? CricketColors.formExcellent : (lost ? CricketColors.wicketRed : CricketColors.dotGrey),
          width: 3,
        )),
      ),
      child: Row(
        children: [
          // Opponent emoji
          Text(opponent.logoEmoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('vs ${opponent.shortName}', style: const TextStyle(
                  color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                Text('${fixture.innings1Score}/${fixture.innings1Wickets} vs ${fixture.innings2Score}/${fixture.innings2Wickets}',
                  style: const TextStyle(color: Colors.white38, fontSize: 11)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: (won ? CricketColors.formExcellent : (lost ? CricketColors.wicketRed : CricketColors.dotGrey))
                  .withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(won ? 'WON' : (lost ? 'LOST' : 'TIE'),
              style: TextStyle(
                color: won ? CricketColors.formExcellent : (lost ? CricketColors.wicketRed : CricketColors.dotGrey),
                fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildNotifications(BuildContext context, GameState gs) {
    final unread = gs.notifications
        .where((n) => n.teamId == gs.userTeamId && !n.isRead)
        .take(3)
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('NOTIFICATIONS', style: TextStyle(
            color: CricketColors.accentGold, fontSize: 12,
            fontWeight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 8),
          ...unread.map((n) => Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: CricketColors.surfaceCard,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  n.type == NotificationType.injury ? Icons.local_hospital :
                  n.type == NotificationType.matchResult ? Icons.sports_cricket :
                  n.type == NotificationType.board ? Icons.business :
                  Icons.info_outline,
                  color: n.priority == NotificationPriority.urgent ? CricketColors.wicketRed : CricketColors.accentGold,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n.title, style: const TextStyle(
                        color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                      Text(n.message, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white38, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
