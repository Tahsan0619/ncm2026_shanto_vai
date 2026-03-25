import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/enums.dart';
import '../services/game_state.dart';
import 'welcome_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();

    return Scaffold(
      appBar: AppBar(title: const Text('SETTINGS')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Save / Load
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: CricketColors.surfaceCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('SAVE / LOAD', style: TextStyle(
                    color: CricketColors.accentGold, fontSize: 12,
                    fontWeight: FontWeight.w700, letterSpacing: 2)),
                  const SizedBox(height: 12),
                  ...List.generate(3, (i) {
                    final slot = i + 1;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text('Slot $slot', style: const TextStyle(
                              color: Colors.white, fontSize: 14)),
                          ),
                          OutlinedButton(
                            onPressed: () async {
                              await gs.saveGame(slot);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Game saved to Slot $slot')),
                                );
                              }
                            },
                            child: const Text('SAVE'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () async {
                              final success = await gs.loadGame(slot);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(success ? 'Game loaded from Slot $slot' : 'No save found')),
                                );
                              }
                            },
                            child: const Text('LOAD'),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Simulation mode
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: CricketColors.surfaceCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('SIMULATION', style: TextStyle(
                    color: CricketColors.accentGold, fontSize: 12,
                    fontWeight: FontWeight.w700, letterSpacing: 2)),
                  const SizedBox(height: 12),
                  ...SimulationMode.values.map((mode) {
                    final selected = gs.simMode == mode;
                    return GestureDetector(
                      onTap: () {
                        gs.simMode = mode;
                        gs.refresh();
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: selected ? CricketColors.accentGold.withValues(alpha: 0.1) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: selected ? CricketColors.accentGold : Colors.white10),
                        ),
                        child: Row(
                          children: [
                            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                              color: selected ? CricketColors.accentGold : Colors.white24, size: 18),
                            const SizedBox(width: 10),
                            Text(
                              mode == SimulationMode.fullCommentary ? 'Full Commentary' :
                              mode == SimulationMode.overSummary ? 'Over Summary' : 'Instant Result',
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.white54,
                                fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Game info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: CricketColors.surfaceCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('GAME INFO', style: TextStyle(
                    color: CricketColors.accentGold, fontSize: 12,
                    fontWeight: FontWeight.w700, letterSpacing: 2)),
                  const SizedBox(height: 12),
                  _infoRow('Manager', gs.managerName),
                  _infoRow('Team', gs.userTeam?.teamName ?? 'None'),
                  _infoRow('Season', '${gs.currentSeason}'),
                  _infoRow('Difficulty', gs.difficulty.displayName),
                  _infoRow('Phase', gs.seasonPhase.name),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Exit to menu
            OutlinedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: CricketColors.surfaceCard,
                    title: const Text('Exit to Menu?', style: TextStyle(color: Colors.white)),
                    content: const Text('Unsaved progress will be lost.',
                      style: TextStyle(color: Colors.white54)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('CANCEL'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.pushAndRemoveUntil(context,
                            MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                            (route) => false);
                        },
                        child: const Text('EXIT'),
                      ),
                    ],
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: CricketColors.wicketRed,
                side: const BorderSide(color: CricketColors.wicketRed),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('EXIT TO MENU', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 13)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
