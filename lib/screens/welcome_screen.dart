import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/enums.dart';
import '../services/game_state.dart';
import 'team_selection_screen.dart';
import 'home_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _nameController = TextEditingController();
  String _difficulty = 'Medium';
  List<int> _savedSlots = [];

  @override
  void initState() {
    super.initState();
    _checkSaves();
  }

  Future<void> _checkSaves() async {
    final gs = context.read<GameState>();
    final saves = await gs.getAvailableSaves();
    setState(() => _savedSlots = saves);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                // Logo
                Center(
                  child: Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [CricketColors.accentGold, CricketColors.accentOrange],
                      ),
                      boxShadow: [BoxShadow(color: CricketColors.accentGold.withValues(alpha: 0.2), blurRadius: 20)],
                    ),
                    child: const Center(child: Text('🏏', style: TextStyle(fontSize: 40))),
                  ),
                ),
                const SizedBox(height: 16),
                Text('CRICKET MANAGER', textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: CricketColors.accentGold, letterSpacing: 3)),

                const SizedBox(height: 48),

                // New Game Section
                _sectionCard(
                  title: 'NEW GAME',
                  icon: Icons.add_circle_outline,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Manager name
                      TextField(
                        controller: _nameController,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                        decoration: InputDecoration(
                          labelText: 'Manager Name',
                          labelStyle: const TextStyle(color: Colors.white38),
                          prefixIcon: const Icon(Icons.person, color: CricketColors.accentGold),
                          filled: true,
                          fillColor: CricketColors.surfaceDark,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: CricketColors.accentGold, width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Difficulty
                      Text('DIFFICULTY', style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: CricketColors.accentGold, letterSpacing: 2)),
                      const SizedBox(height: 8),
                      Row(
                        children: ['Easy', 'Medium', 'Hard', 'Legend'].map((d) {
                          final selected = _difficulty == d;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _difficulty = d),
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: selected ? CricketColors.accentGold : CricketColors.surfaceDark,
                                  border: Border.all(
                                    color: selected ? CricketColors.accentGold : Colors.white12,
                                  ),
                                ),
                                child: Text(d, textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: selected ? CricketColors.primaryDark : Colors.white54,
                                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                    fontSize: 12,
                                  )),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // Start button
                      ElevatedButton(
                        onPressed: _nameController.text.trim().isEmpty ? null : () => _startNewGame(),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: CricketColors.accentGold,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.sports_cricket, size: 20),
                            const SizedBox(width: 8),
                            Text('START NEW CAREER', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: CricketColors.primaryDark, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Continue Game
                if (_savedSlots.isNotEmpty)
                  _sectionCard(
                    title: 'CONTINUE',
                    icon: Icons.save,
                    child: Column(
                      children: _savedSlots.map((slot) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: OutlinedButton(
                            onPressed: () => _loadGame(slot),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.folder_open, size: 18),
                                const SizedBox(width: 12),
                                Text('Save Slot $slot', style: const TextStyle(fontSize: 15)),
                                const Spacer(),
                                const Icon(Icons.chevron_right, size: 18),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: CricketColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: CricketColors.accentGold, size: 20),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(
                color: CricketColors.accentGold, fontSize: 14,
                fontWeight: FontWeight.w700, letterSpacing: 2)),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  void _startNewGame() {
    final name = _nameController.text.trim().isEmpty ? 'Manager' : _nameController.text.trim();
    final gs = context.read<GameState>();

    gs.generateWorld();

    Navigator.push(context, MaterialPageRoute(
      builder: (_) => TeamSelectionScreen(
        managerName: name,
        difficulty: _difficultyFromString(_difficulty),
      ),
    ));
  }

  Future<void> _loadGame(int slot) async {
    final gs = context.read<GameState>();
    final success = await gs.loadGame(slot);
    if (success && mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    }
  }

  Difficulty _difficultyFromString(String s) {
    switch (s) {
      case 'Easy': return Difficulty.easy;
      case 'Hard': return Difficulty.hard;
      case 'Legend': return Difficulty.legend;
      default: return Difficulty.medium;
    }
  }
}
