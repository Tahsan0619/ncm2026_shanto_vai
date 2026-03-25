import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/enums.dart';
import '../services/game_state.dart';

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key});

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  String? _selectedPlayerId;
  String? _selectedAttribute;

  final _trainableAttrs = [
    ('bat_power', 'Power Hitting', Icons.flash_on),
    ('bat_front_foot', 'Front Foot', Icons.sports_cricket),
    ('bat_aggression', 'Aggression', Icons.local_fire_department),
    ('bowl_accuracy', 'Bowl Accuracy', Icons.gps_fixed),
    ('bowl_pace', 'Bowl Pace', Icons.speed),
    ('bowl_death', 'Death Bowling', Icons.sports),
    ('field_catching', 'Catching', Icons.pan_tool),
    ('fitness', 'Fitness', Icons.fitness_center),
  ];

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final squad = gs.userSquad;

    return Scaffold(
      appBar: AppBar(title: const Text('TRAINING')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Select player
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: CricketColors.surfaceCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('SELECT PLAYER', style: TextStyle(
                    color: CricketColors.accentGold, fontSize: 12,
                    fontWeight: FontWeight.w700, letterSpacing: 2)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: squad.length,
                      itemBuilder: (ctx, i) {
                        final p = squad[i];
                        final selected = _selectedPlayerId == p.id;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedPlayerId = p.id),
                          child: Container(
                            width: 64,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: selected ? CricketColors.accentGold.withValues(alpha: 0.15) : CricketColors.surfaceLight,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected ? CricketColors.accentGold : Colors.transparent,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(p.role.shortName, style: TextStyle(
                                  color: selected ? CricketColors.accentGold : Colors.white38,
                                  fontSize: 10, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 2),
                                Text(p.shortName, textAlign: TextAlign.center,
                                  maxLines: 2, overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: selected ? Colors.white : Colors.white54,
                                    fontSize: 10)),
                                Text('${p.overallCA.round()}',
                                  style: TextStyle(
                                    color: CricketColors.accentGold,
                                    fontSize: 12, fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Training attributes
            if (_selectedPlayerId != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: CricketColors.surfaceCard,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('TRAINING FOCUS', style: TextStyle(
                      color: CricketColors.accentGold, fontSize: 12,
                      fontWeight: FontWeight.w700, letterSpacing: 2)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _trainableAttrs.map((attr) {
                        final selected = _selectedAttribute == attr.$1;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedAttribute = attr.$1),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected ? CricketColors.accentGold.withValues(alpha: 0.15) : CricketColors.surfaceLight,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: selected ? CricketColors.accentGold : Colors.transparent),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(attr.$3, size: 16,
                                  color: selected ? CricketColors.accentGold : Colors.white38),
                                const SizedBox(width: 6),
                                Text(attr.$2, style: TextStyle(
                                  color: selected ? Colors.white : Colors.white54,
                                  fontSize: 12, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Player info
              Builder(builder: (_) {
                final player = gs.getPlayer(_selectedPlayerId!);
                if (player == null) return const SizedBox();

                final atCeiling = player.overallCA >= player.potentialAbility;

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
                          Text(player.fullName, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                          Text('CA: ${player.overallCA.round()} / PA: ${player.potentialAbility}',
                            style: const TextStyle(color: Colors.white38, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (atCeiling)
                        const Text('Player is at their potential ceiling — training has limited effect.',
                          style: TextStyle(color: CricketColors.formAverage, fontSize: 12)),
                      Row(
                        children: [
                          Text('Age: ${player.age}', style: const TextStyle(color: Colors.white38, fontSize: 12)),
                          const SizedBox(width: 12),
                          Text('Form: ${player.form}', style: const TextStyle(color: Colors.white38, fontSize: 12)),
                          const SizedBox(width: 12),
                          Text('Fitness: ${player.fitness}', style: const TextStyle(color: Colors.white38, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),

              // Train button
              ElevatedButton(
                onPressed: _selectedAttribute != null ? () {
                  gs.trainPlayer(_selectedPlayerId!, _selectedAttribute!);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Training session completed for ${_trainableAttrs.firstWhere((a) => a.$1 == _selectedAttribute).$2}')),
                  );
                } : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16)),
                child: const Text('TRAIN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
