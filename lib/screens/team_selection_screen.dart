import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/enums.dart';
import '../services/game_state.dart';
import 'home_screen.dart';

class TeamSelectionScreen extends StatefulWidget {
  final String managerName;
  final Difficulty difficulty;
  const TeamSelectionScreen({super.key, required this.managerName, required this.difficulty});

  @override
  State<TeamSelectionScreen> createState() => _TeamSelectionScreenState();
}

class _TeamSelectionScreenState extends State<TeamSelectionScreen> {
  String? _selectedTeamId;

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text('CHOOSE YOUR TEAM', style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: CricketColors.accentGold, letterSpacing: 3)),
                    const SizedBox(height: 4),
                    Text('Select the franchise you want to manage', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, childAspectRatio: 0.85,
                    crossAxisSpacing: 10, mainAxisSpacing: 10,
                  ),
                  itemCount: gs.teams.length,
                  itemBuilder: (ctx, i) {
                    final team = gs.teams[i];
                    final selected = _selectedTeamId == team.id;
                    final primary = CricketColors.teamPrimary(team.shortName);
                    final secondary = CricketColors.teamSecondary(team.shortName);

                    return GestureDetector(
                      onTap: () => setState(() => _selectedTeamId = team.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: selected
                                ? [primary.withValues(alpha: 0.8), primary.withValues(alpha: 0.4)]
                                : [CricketColors.surfaceCard, CricketColors.surfaceDark],
                          ),
                          border: Border.all(
                            color: selected ? CricketColors.accentGold : Colors.white10,
                            width: selected ? 2 : 1,
                          ),
                          boxShadow: selected ? [BoxShadow(color: primary.withValues(alpha: 0.3), blurRadius: 12)] : [],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Team emoji/logo
                              Container(
                                width: 56, height: 56,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(colors: [primary, secondary]),
                                ),
                                child: Center(child: Text(team.logoEmoji, style: const TextStyle(fontSize: 28))),
                              ),
                              const SizedBox(height: 10),
                              Text(team.teamName, textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: selected ? Colors.white : Colors.white70,
                                  fontWeight: FontWeight.w700, fontSize: 14,
                                )),
                              const SizedBox(height: 2),
                              Text(team.homeCity, style: TextStyle(
                                color: selected ? secondary : Colors.white38,
                                fontSize: 12,
                              )),
                              const SizedBox(height: 8),
                              // Rating stars
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(5, (s) {
                                  final starVal = (team.reputation / 20).ceil();
                                  return Icon(
                                    s < starVal ? Icons.star : Icons.star_border,
                                    color: CricketColors.accentGold,
                                    size: 14,
                                  );
                                }),
                              ),
                              const SizedBox(height: 4),
                              Text('₹${team.budgetInCrore} Cr',
                                style: TextStyle(
                                  color: selected ? CricketColors.accentGold : Colors.white38,
                                  fontSize: 12, fontWeight: FontWeight.w600,
                                )),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Confirm button
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedTeamId == null ? null : () => _confirm(gs),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: _selectedTeamId != null ? CricketColors.accentGold : CricketColors.surfaceLight,
                    ),
                    child: Text(
                      _selectedTeamId == null ? 'SELECT A TEAM' : 'CONFIRM & START',
                      style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700,
                        color: _selectedTeamId != null ? CricketColors.primaryDark : Colors.white38,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirm(GameState gs) {
    gs.startNewGame(name: widget.managerName, teamId: _selectedTeamId!, diff: widget.difficulty);
    Navigator.pushAndRemoveUntil(context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }
}
