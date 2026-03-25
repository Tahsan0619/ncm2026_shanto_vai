import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/game_state.dart';
import 'schedule_screen.dart';
import 'training_screen.dart';
import 'finance_screen.dart';
import 'inbox_screen.dart';
import 'settings_screen.dart';
import 'auction_screen.dart';
import 'transfer_market_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('MORE'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _menuTile(context, Icons.calendar_month, 'Schedule', 'View all fixtures & results',
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScheduleScreen()))),

          _menuTile(context, Icons.fitness_center, 'Training', 'Train your players',
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TrainingScreen()))),

          _menuTile(context, Icons.account_balance, 'Finances', 'Budget & sponsorships',
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FinanceScreen()))),

          _menuTile(context, Icons.gavel, 'Auction', 'Player auction room',
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuctionScreen()))),

          _menuTile(context, Icons.swap_horiz, 'Transfers', 'Buy, sell & scout players',
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransferMarketScreen()))),

          _menuTile(context, Icons.inbox, 'Inbox', '${gs.unreadNotifications} unread',
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InboxScreen()))),

          _menuTile(context, Icons.settings, 'Settings', 'Save, load & preferences',
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),

          const SizedBox(height: 20),
          // Board Confidence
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
                    const Text('BOARD CONFIDENCE', style: TextStyle(
                      color: CricketColors.accentGold, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1)),
                    Text('${gs.boardConfidence}%', style: TextStyle(
                      color: _confidenceColor(gs.boardConfidence),
                      fontSize: 16, fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: gs.boardConfidence / 100,
                    backgroundColor: CricketColors.surfaceLight,
                    valueColor: AlwaysStoppedAnimation(_confidenceColor(gs.boardConfidence)),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuTile(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: CricketColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: CricketColors.accentGold, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(
                        color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                      Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white24, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _confidenceColor(int v) {
    if (v >= 70) return CricketColors.formExcellent;
    if (v >= 45) return CricketColors.formAverage;
    return CricketColors.wicketRed;
  }
}
