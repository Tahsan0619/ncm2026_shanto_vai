import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/enums.dart';
import '../services/game_state.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final notifications = gs.notifications
        .where((n) => n.teamId == gs.userTeamId)
        .toList()
        .reversed
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('INBOX'),
        actions: [
          TextButton(
            onPressed: () {
              for (final n in notifications) {
                n.isRead = true;
              }
              gs.refresh();
            },
            child: const Text('Mark All Read', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
      body: notifications.isEmpty
          ? const Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox, color: Colors.white12, size: 64),
                SizedBox(height: 12),
                Text('No messages', style: TextStyle(color: Colors.white38)),
              ],
            ))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: notifications.length,
              itemBuilder: (ctx, i) {
                final n = notifications[i];
                return GestureDetector(
                  onTap: () {
                    n.isRead = true;
                    gs.refresh();
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: n.isRead ? CricketColors.surfaceCard : CricketColors.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: !n.isRead ? CricketColors.accentGold.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.06)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _iconColor(n.type).withValues(alpha: 0.15),
                          ),
                          child: Icon(_icon(n.type), color: _iconColor(n.type), size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(n.title, style: TextStyle(
                                      color: n.isRead ? Colors.white54 : Colors.white,
                                      fontSize: 14, fontWeight: FontWeight.w600)),
                                  ),
                                  if (!n.isRead)
                                    Container(
                                      width: 8, height: 8,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: CricketColors.accentGold,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(n.message, style: TextStyle(
                                color: n.isRead ? Colors.white24 : Colors.white54,
                                fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  IconData _icon(NotificationType type) {
    switch (type) {
      case NotificationType.matchResult: return Icons.sports_cricket;
      case NotificationType.injury: return Icons.local_hospital;
      case NotificationType.transfer: return Icons.swap_horiz;
      case NotificationType.auction: return Icons.gavel;
      case NotificationType.scout: return Icons.search;
      case NotificationType.board: return Icons.business;
      case NotificationType.youthIntake: return Icons.child_care;
      case NotificationType.pressConference: return Icons.mic;
      case NotificationType.sponsorship: return Icons.attach_money;
      case NotificationType.contractExpiry: return Icons.description;
    }
  }

  Color _iconColor(NotificationType type) {
    switch (type) {
      case NotificationType.injury: return CricketColors.wicketRed;
      case NotificationType.board: return CricketColors.accentOrange;
      case NotificationType.matchResult: return CricketColors.formExcellent;
      case NotificationType.auction: return CricketColors.sixPurple;
      default: return CricketColors.accentGold;
    }
  }
}
