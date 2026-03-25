import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/enums.dart';
import '../models/game_models.dart';
import '../engine/match_engine.dart';
import '../services/game_state.dart';
import 'post_match_screen.dart';

class LiveMatchScreen extends StatefulWidget {
  final MatchFixture fixture;
  final List<int> userXIOrder;
  const LiveMatchScreen({super.key, required this.fixture, required this.userXIOrder});

  @override
  State<LiveMatchScreen> createState() => _LiveMatchScreenState();
}

class _LiveMatchScreenState extends State<LiveMatchScreen> with TickerProviderStateMixin {
  MatchResult? _result;
  int _currentBallIndex = 0;
  bool _finished = false;
  Timer? _timer;
  bool _fastForward = false;
  int _displayInnings = 1; // 1 or 2

  // For live display
  int _liveScore = 0;
  int _liveWickets = 0;
  int _liveBalls = 0;
  String _lastCommentary = '';
  BallOutcome? _lastOutcome;
  String _batterName = '';
  String _bowlerName = '';
  int _batterRuns = 0;
  int _batterBalls = 0;
  int _bowlerWickets = 0;
  String _bowlerOvers = '0.0';
  int _bowlerRuns = 0;

  // Second innings
  int _targetScore = 0;

  @override
  void initState() {
    super.initState();
    // Start simulation
    Future.microtask(() => _simulateMatch());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _simulateMatch() {
    final gs = context.read<GameState>();

    // Actually simulate the match
    _result = gs.simulateMatch(widget.fixture, userBattingOrder: widget.userXIOrder);

    // Now animate through the balls
    _displayInnings = 1;
    _currentBallIndex = 0;
    _animateBalls();
  }

  void _animateBalls() {
    if (_result == null) return;

    final innings = _displayInnings == 1 ? _result!.innings1 : _result!.innings2;
    final balls = innings.balls;

    _timer = Timer.periodic(Duration(milliseconds: _fastForward ? 50 : 400), (timer) {
      if (_currentBallIndex >= balls.length) {
        timer.cancel();
        if (_displayInnings == 1) {
          // Switch to innings 2
          setState(() {
            _displayInnings = 2;
            _targetScore = _result!.innings1.totalRuns + 1;
            _currentBallIndex = 0;
            _liveScore = 0;
            _liveWickets = 0;
            _liveBalls = 0;
          });
          _animateBalls();
        } else {
          setState(() => _finished = true);
        }
        return;
      }

      final ball = balls[_currentBallIndex];
      setState(() {
        if (ball.outcome == BallOutcome.wicket) {
          _liveWickets++;
        }
        _liveScore += ball.runs;
        if (ball.extraType == ExtraType.none) _liveBalls++;
        _lastCommentary = ball.commentary;
        _lastOutcome = ball.outcome;
        _currentBallIndex++;

        // Update batter/bowler display from innings state
        _updateLiveStatsFromInnings(innings);
      });
    });
  }

  void _updateLiveStatsFromInnings(InningsState innings) {
    // Get current batter/bowler stats
    final batStats = innings.batterStats.values.where((b) => !b.isOut).toList();
    if (batStats.isNotEmpty) {
      final gs = context.read<GameState>();
      final batter = gs.getPlayer(batStats.last.playerId);
      _batterName = batter?.shortName ?? '???';
      _batterRuns = batStats.last.runs;
      _batterBalls = batStats.last.ballsFaced;
    }

    final bowlStats = innings.bowlerStats.values.toList();
    if (bowlStats.isNotEmpty) {
      final gs = context.read<GameState>();
      final bowler = gs.getPlayer(bowlStats.last.playerId);
      _bowlerName = bowler?.shortName ?? '???';
      _bowlerWickets = bowlStats.last.wickets;
      _bowlerOvers = bowlStats.last.oversDisplay;
      _bowlerRuns = bowlStats.last.runsConceded;
    }
  }

  void _skipToEnd() {
    _timer?.cancel();
    if (_result != null) {
      setState(() {
        _finished = true;
        _liveScore = _result!.innings2.totalRuns;
        _liveWickets = _result!.innings2.wickets;
        _liveBalls = _result!.innings2.legalDeliveries;
        _displayInnings = 2;
      });
    }
  }

  String get _oversDisplay {
    final full = _liveBalls ~/ 6;
    final rem = _liveBalls % 6;
    return '$full.$rem';
  }

  double get _currentRunRate => _liveBalls > 0 ? (_liveScore / (_liveBalls / 6)) : 0;

  double get _requiredRunRate {
    if (_displayInnings != 2 || _targetScore <= 0) return 0;
    final remaining = 120 - _liveBalls;
    if (remaining <= 0) return 0;
    final needed = _targetScore - _liveScore;
    return needed / (remaining / 6);
  }

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final fixture = widget.fixture;
    final homeTeam = gs.getTeam(fixture.homeTeamId);
    final awayTeam = gs.getTeam(fixture.awayTeamId);

    return Scaffold(
      backgroundColor: CricketColors.primaryDark,
      body: SafeArea(
        child: Column(
          children: [
            // Scoreboard header
            _buildScoreboard(context, gs, homeTeam, awayTeam),

            // Live ball outcome
            _buildBallOutcome(),

            // Commentary
            Expanded(child: _buildCommentary()),

            // Controls
            _buildControls(context),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreboard(BuildContext context, GameState gs, homeTeam, awayTeam) {
    final battingTeam = _displayInnings == 1
        ? (widget.fixture.battingFirstTeamId == widget.fixture.homeTeamId ? homeTeam : awayTeam)
        : (widget.fixture.battingFirstTeamId == widget.fixture.homeTeamId ? awayTeam : homeTeam);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [CricketColors.surfaceDark, CricketColors.surface],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Teams row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${battingTeam?.shortName ?? "???"} BATTING',
                style: const TextStyle(color: CricketColors.accentGold, fontSize: 12,
                  fontWeight: FontWeight.w700, letterSpacing: 1)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: CricketColors.accentOrange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6)),
                child: Text('INN $_displayInnings',
                  style: const TextStyle(color: CricketColors.accentOrange, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Score
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$_liveScore', style: const TextStyle(
                color: Colors.white, fontSize: 52, fontWeight: FontWeight.w800)),
              Text('/$_liveWickets', style: const TextStyle(
                color: Colors.white54, fontSize: 28, fontWeight: FontWeight.w600)),
              const SizedBox(width: 12),
              Text('($_oversDisplay)', style: const TextStyle(
                color: Colors.white38, fontSize: 18)),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('CRR: ${_currentRunRate.toStringAsFixed(1)}',
                    style: const TextStyle(color: CricketColors.boundaryBlue, fontSize: 13, fontWeight: FontWeight.w600)),
                  if (_displayInnings == 2 && _targetScore > 0)
                    Text('RRR: ${_requiredRunRate.toStringAsFixed(1)}',
                      style: const TextStyle(color: CricketColors.accentOrange, fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
            ],
          ),

          if (_displayInnings == 2 && _targetScore > 0 && !_finished) ...[
            const SizedBox(height: 8),
            Text('Target: $_targetScore · Need ${_targetScore - _liveScore} from ${120 - _liveBalls} balls',
              style: const TextStyle(color: CricketColors.accentGold, fontSize: 12)),
          ],

          if (_result != null && _displayInnings == 2 && !_finished) ...[
            const SizedBox(height: 4),
            Text('1st Inn: ${_result!.innings1.totalRuns}/${_result!.innings1.wickets} (${_result!.innings1.oversDisplay})',
              style: const TextStyle(color: Colors.white38, fontSize: 11)),
          ],

          const SizedBox(height: 12),

          // Batter & Bowler
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: CricketColors.surfaceLight.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      const Icon(Icons.sports_cricket, color: CricketColors.accentGold, size: 14),
                      const SizedBox(width: 6),
                      Text(_batterName.isEmpty ? '---' : _batterName,
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      const Spacer(),
                      Text('$_batterRuns($_batterBalls)',
                        style: const TextStyle(color: CricketColors.accentGold, fontSize: 12, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: CricketColors.surfaceLight.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      const Icon(Icons.gps_fixed, color: CricketColors.wicketRed, size: 14),
                      const SizedBox(width: 6),
                      Text(_bowlerName.isEmpty ? '---' : _bowlerName,
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      const Spacer(),
                      Text('$_bowlerWickets/$_bowlerRuns ($_bowlerOvers)',
                        style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBallOutcome() {
    if (_lastOutcome == null) return const SizedBox(height: 60);

    Color bgColor;
    String label;
    double size = 50;

    switch (_lastOutcome!) {
      case BallOutcome.dot: bgColor = CricketColors.dotGrey; label = '0'; break;
      case BallOutcome.single: bgColor = CricketColors.runGreen; label = '1'; break;
      case BallOutcome.two: bgColor = CricketColors.runGreen; label = '2'; break;
      case BallOutcome.three: bgColor = CricketColors.runGreen; label = '3'; break;
      case BallOutcome.four: bgColor = CricketColors.boundaryBlue; label = '4'; size = 58; break;
      case BallOutcome.six: bgColor = CricketColors.sixPurple; label = '6'; size = 64; break;
      case BallOutcome.wicket: bgColor = CricketColors.wicketRed; label = 'W'; size = 58; break;
      case BallOutcome.extra: bgColor = CricketColors.formAverage; label = 'EX'; break;
    }

    return Container(
      height: 80,
      alignment: Alignment.center,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: size, height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: bgColor,
          boxShadow: [BoxShadow(color: bgColor.withValues(alpha: 0.4), blurRadius: 16)],
        ),
        child: Center(
          child: Text(label, style: TextStyle(
            color: Colors.white, fontSize: size * 0.4, fontWeight: FontWeight.w800)),
        ),
      ),
    );
  }

  Widget _buildCommentary() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CricketColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('COMMENTARY', style: TextStyle(
            color: CricketColors.accentGold, fontSize: 11,
            fontWeight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              reverse: true,
              child: Text(
                _lastCommentary.isEmpty ? 'Waiting for the match to begin...' : _lastCommentary,
                style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (!_finished) ...[
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => setState(() {
                  _fastForward = !_fastForward;
                  if (_timer != null && _timer!.isActive) {
                    _timer!.cancel();
                    _animateBalls();
                  }
                }),
                icon: Icon(_fastForward ? Icons.fast_forward : Icons.play_arrow, size: 18),
                label: Text(_fastForward ? 'NORMAL' : 'FAST'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _skipToEnd,
                icon: const Icon(Icons.skip_next, size: 18),
                label: const Text('SKIP'),
              ),
            ),
          ] else ...[
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(context, MaterialPageRoute(
                    builder: (_) => PostMatchScreen(fixture: widget.fixture, result: _result!),
                  ));
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('VIEW SCORECARD', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
