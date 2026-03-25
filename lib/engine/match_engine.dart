import 'dart:math';
import '../models/enums.dart';
import '../models/player.dart';
import '../models/game_models.dart';

class BallResult {
  final BallOutcome outcome;
  final int runs;
  final WicketType? wicketType;
  final String? fielderId;
  final String? dismissedPlayerId;
  final ExtraType extraType;
  final String commentary;
  final bool isFreeHit;

  BallResult({
    required this.outcome,
    required this.runs,
    this.wicketType,
    this.fielderId,
    this.dismissedPlayerId,
    this.extraType = ExtraType.none,
    required this.commentary,
    this.isFreeHit = false,
  });
}

class InningsState {
  int totalRuns = 0;
  int wickets = 0;
  int currentOver = 1;
  int ballInOver = 0;
  int legalDeliveries = 0;
  int extras = 0;
  List<BallResult> balls = [];
  List<OverSummary> overSummaries = [];

  int currentBatterIndex = 0;
  int nonStrikerIndex = 1;
  int nextBatterIndex = 2;

  Map<String, BatterInningsStats> batterStats = {};
  Map<String, BowlerInningsStats> bowlerStats = {};
  List<PartnershipEntry> partnerships = [];
  int partnershipRuns = 0;
  int partnershipBalls = 0;

  double get currentRunRate => legalDeliveries > 0 ? (totalRuns / (legalDeliveries / 6)) : 0;
  double get oversCompleted {
    final full = legalDeliveries ~/ 6;
    final rem = legalDeliveries % 6;
    return full + (rem / 10);
  }

  String get oversDisplay {
    final full = legalDeliveries ~/ 6;
    final rem = legalDeliveries % 6;
    return '$full.$rem';
  }

  bool get isComplete => wickets >= 10 || legalDeliveries >= 120;
}

class BatterInningsStats {
  String playerId;
  int runs = 0;
  int ballsFaced = 0;
  int fours = 0;
  int sixes = 0;
  bool isOut = false;
  WicketType? dismissalType;
  String? bowlerOnDismissal;

  BatterInningsStats({required this.playerId});

  double get strikeRate => ballsFaced > 0 ? (runs / ballsFaced) * 100 : 0;
}

class BowlerInningsStats {
  String playerId;
  int ballsBowled = 0;
  int runsConceded = 0;
  int wickets = 0;
  int extras = 0;
  int dots = 0;
  int fours = 0;
  int sixes = 0;
  List<int> overRuns = [];

  BowlerInningsStats({required this.playerId});

  int get oversBowledComplete => ballsBowled ~/ 6;
  String get oversDisplay {
    final full = ballsBowled ~/ 6;
    final rem = ballsBowled % 6;
    return '$full.$rem';
  }
  double get economy => ballsBowled > 0 ? (runsConceded / (ballsBowled / 6)) : 0;
  bool get canBowlMore => oversBowledComplete < 4;
}

class OverSummary {
  int overNum;
  String bowlerId;
  int runs;
  int wickets;
  List<String> ballResults; // "0", "1", "4", "6", "W", "Wd", "Nb"

  OverSummary({
    required this.overNum,
    required this.bowlerId,
    this.runs = 0,
    this.wickets = 0,
    List<String>? ballResults,
  }) : ballResults = ballResults ?? [];
}

class PartnershipEntry {
  String batter1Id;
  String batter2Id;
  int runs;
  int balls;
  int wicket; // which wicket fell

  PartnershipEntry({
    required this.batter1Id,
    required this.batter2Id,
    this.runs = 0,
    this.balls = 0,
    required this.wicket,
  });
}

class MatchResult {
  final InningsState innings1;
  final InningsState innings2;
  final String winnerTeamId;
  final int winMargin;
  final WinType winType;
  final List<PlayerMatchStats> playerStats;
  final String playerOfMatch;

  MatchResult({
    required this.innings1,
    required this.innings2,
    required this.winnerTeamId,
    required this.winMargin,
    required this.winType,
    required this.playerStats,
    this.playerOfMatch = '',
  });
}

class MatchEngine {
  late Random _rng;
  late List<Player> _battingTeam;
  late List<Player> _bowlingTeam;
  late List<int> _battingOrder;
  late PitchType _pitchType;
  late Weather _weather;
  int? _target;
  late InningsState _state;
  bool _isFreeHit = false;
  int _overRunsTracker = 0;

  final CommentaryEngine _commentary = CommentaryEngine();

  InningsState simulateInnings({
    required List<Player> battingTeam,
    required List<int> battingOrder,
    required List<Player> bowlingTeam,
    required PitchType pitchType,
    required Weather weather,
    required bool isHomeTeam,
    int? target,
    int? seed,
  }) {
    _rng = Random(seed);
    _battingTeam = battingTeam;
    _bowlingTeam = bowlingTeam;
    _battingOrder = battingOrder;
    _pitchType = pitchType;
    _weather = weather;
    _target = target;
    _state = InningsState();
    _isFreeHit = false;

    // Init first two batters
    final b1 = _battingTeam[_battingOrder[0]];
    final b2 = _battingTeam[_battingOrder[1]];
    _state.batterStats[b1.id] = BatterInningsStats(playerId: b1.id);
    _state.batterStats[b2.id] = BatterInningsStats(playerId: b2.id);
    _state.currentBatterIndex = 0;
    _state.nonStrikerIndex = 1;
    _state.nextBatterIndex = 2;
    _state.partnerships.add(PartnershipEntry(
      batter1Id: b1.id, batter2Id: b2.id, wicket: 1,
    ));

    String? currentBowlerId;
    String? previousBowlerId;

    for (int over = 1; over <= 20; over++) {
      _state.currentOver = over;
      _state.ballInOver = 0;
      _overRunsTracker = 0;

      final bowler = _selectBowler(over, previousBowlerId);
      currentBowlerId = bowler.id;
      if (!_state.bowlerStats.containsKey(bowler.id)) {
        _state.bowlerStats[bowler.id] = BowlerInningsStats(playerId: bowler.id);
      }

      final overSummary = OverSummary(overNum: over, bowlerId: bowler.id);
      int ballsThisOver = 0;

      while (ballsThisOver < 6) {
        if (_state.isComplete) break;
        if (_target != null && _state.totalRuns >= _target!) break;

        final batter = _getCurrentBatter();
        final result = _simulateBall(batter, bowler, over);
        _state.balls.add(result);

        // Update stats
        _applyBallResult(result, batter, bowler, overSummary);

        if (result.extraType == ExtraType.wide || result.extraType == ExtraType.noball) {
          // Don't count as legal delivery
          overSummary.ballResults.add(result.extraType == ExtraType.wide ? 'Wd' : 'Nb');
          if (result.extraType == ExtraType.noball) {
            _isFreeHit = true;
          }
        } else {
          ballsThisOver++;
          _state.legalDeliveries++;
          _state.ballInOver = ballsThisOver;

          if (result.outcome == BallOutcome.wicket) {
            overSummary.ballResults.add('W');
            overSummary.wickets++;
          } else if (result.outcome == BallOutcome.four) {
            overSummary.ballResults.add('4');
          } else if (result.outcome == BallOutcome.six) {
            overSummary.ballResults.add('6');
          } else {
            overSummary.ballResults.add('${result.runs}');
          }
          // Clear free hit after a legal delivery
          if (_isFreeHit && result.outcome != BallOutcome.wicket) {
            _isFreeHit = false;
          }
        }

        _overRunsTracker += result.runs;
        if (_target != null && _state.totalRuns >= _target!) break;
      }

      overSummary.runs = _overRunsTracker;
      _state.bowlerStats[bowler.id]!.overRuns.add(_overRunsTracker);
      _state.overSummaries.add(overSummary);
      previousBowlerId = currentBowlerId;

      // Rotate strike at end of over
      _rotateStrike();

      if (_state.isComplete) break;
      if (_target != null && _state.totalRuns >= _target!) break;
    }

    return _state;
  }

  Player _getCurrentBatter() {
    return _battingTeam[_battingOrder[_state.currentBatterIndex]];
  }

  Player _getNonStriker() {
    return _battingTeam[_battingOrder[_state.nonStrikerIndex]];
  }

  Player _selectBowler(int over, String? previousBowlerId) {
    final phase = MatchPhaseExt.fromOver(over);
    List<Player> eligible = _bowlingTeam.where((p) {
      if (!p.canBowl) return false;
      final stats = _state.bowlerStats[p.id];
      if (stats != null && !stats.canBowlMore) return false;
      if (p.id == previousBowlerId) return false; // can't bowl consecutive overs
      return true;
    }).toList();

    if (eligible.isEmpty) {
      // Fallback: allow any bowler except consecutive
      eligible = _bowlingTeam.where((p) {
        final stats = _state.bowlerStats[p.id];
        if (stats != null && !stats.canBowlMore) return false;
        if (p.id == previousBowlerId) return false;
        return true;
      }).toList();
    }

    if (eligible.isEmpty) {
      // Last resort: anyone who hasn't bowled 4 overs
      eligible = _bowlingTeam.where((p) {
        final stats = _state.bowlerStats[p.id];
        return stats == null || stats.canBowlMore;
      }).toList();
    }

    // Sort by suitability for phase
    eligible.sort((a, b) {
      double scoreA = _bowlerPhaseScore(a, phase);
      double scoreB = _bowlerPhaseScore(b, phase);
      return scoreB.compareTo(scoreA);
    });

    // Add slight randomness — don't always pick the best
    if (eligible.length > 1 && _rng.nextDouble() < 0.25) {
      return eligible[_rng.nextInt(min(3, eligible.length))];
    }

    return eligible.first;
  }

  double _bowlerPhaseScore(Player p, MatchPhase phase) {
    if (p.bowlingStyle.isPace) {
      switch (phase) {
        case MatchPhase.powerplay:
          return (p.bowlNewBall + p.bowlPace + p.bowlSwing) / 3;
        case MatchPhase.middle:
          return (p.bowlAccuracy + p.bowlVariation) / 2;
        case MatchPhase.death:
          return (p.bowlDeath + p.bowlYorker + p.bowlSlowerBall) / 3;
      }
    } else {
      switch (phase) {
        case MatchPhase.powerplay:
          return p.bowlSpinAccuracy * 0.6;
        case MatchPhase.middle:
          return (p.bowlMiddleOvers + p.bowlSpinAccuracy + p.bowlFlight) / 3;
        case MatchPhase.death:
          return p.bowlSpinAccuracy * 0.5;
      }
    }
  }

  // ============================================================
  // CORE BALL SIMULATION — T20 REALISTIC PROBABILITIES
  // ============================================================
  // Real T20I/IPL stats (approx per ball):
  //   Dot: ~38%, Single: ~28%, Two: ~8%, Three: ~0.8%,
  //   Four: ~10-12%, Six: ~5-7%, Wicket: ~4-5%, Extras: ~3-4%
  // Total per innings: 140-180 runs, ~6-8 wickets typical
  // ============================================================

  BallResult _simulateBall(Player batter, Player bowler, int over) {
    final phase = MatchPhaseExt.fromOver(over);
    final batterStats = _state.batterStats[batter.id];
    final ballsFaced = batterStats?.ballsFaced ?? 0;

    // ==== WICKET PROBABILITY ====
    // Base: ~4.5% per ball in T20 (roughly 1 wicket per 22 balls)
    double wpBase = 0.045;

    // Free hit: cannot be out (bowled/lbw/caught) — only run out possible
    if (_isFreeHit) {
      wpBase = 0.003;
    }

    // Batter quality: elite batters get out less
    double batQuality = batter.battingCA / 65.0;
    wpBase /= pow(batQuality, 0.6);

    // Bowler quality
    double bowlQuality = bowler.bowlingCA / 60.0;
    wpBase *= pow(bowlQuality, 0.4);

    // Matchup factors
    if (bowler.bowlingStyle.isPace) {
      double vs = (_weather == Weather.overcast ? batter.batVsSwing : batter.batVsSeam) / 65.0;
      wpBase /= pow(vs, 0.3);
    } else {
      wpBase /= pow(batter.batVsSpin / 65.0, 0.3);
    }

    // Phase modifier
    switch (phase) {
      case MatchPhase.powerplay:
        wpBase *= 0.90 * (1 - (batter.batPowerplay - 50) / 300);
        break;
      case MatchPhase.middle:
        wpBase *= 0.95;
        break;
      case MatchPhase.death:
        wpBase *= 1.15 * (1 - (batter.batDeath - 50) / 300);
        break;
    }

    // New batter vulnerability
    if (ballsFaced <= 3) {
      wpBase *= 1.6;
    } else if (ballsFaced <= 8) {
      wpBase *= 1.25;
    } else if (ballsFaced >= 30) {
      wpBase *= 0.80;
    }

    // Concentration & experience
    wpBase *= (1.0 - (batter.batConcentration - 50) / 400);
    wpBase *= (1.0 - (batter.experience - 50) / 500);

    // Scoreboard pressure
    if (_state.wickets >= 7) {
      wpBase *= 1.35;
    } else if (_state.wickets >= 5) {
      wpBase *= 1.15;
    }

    // Chase pressure
    if (_target != null) {
      final rrr = _calcRequiredRR();
      if (rrr > 12 && (120 - _state.legalDeliveries) < 24) {
        wpBase *= 1.3 * (1 - batter.pressureHandling / 300);
      }
    }

    // Form & morale
    wpBase *= (1 + (50 - batter.form) / 250);
    wpBase *= (1 + (bowler.form - 50) / 250);

    // Pitch modifiers
    switch (_pitchType) {
      case PitchType.flat:
        wpBase *= 0.85;
        break;
      case PitchType.seam:
        wpBase *= bowler.bowlingStyle.isPace ? 1.20 : 0.90;
        break;
      case PitchType.spin:
        wpBase *= bowler.bowlingStyle.isSpin ? 1.20 : 0.90;
        break;
      case PitchType.paceFriendly:
        wpBase *= bowler.bowlingStyle.isPace ? 1.15 : 0.92;
        break;
    }

    wpBase = wpBase.clamp(0.015, 0.18);

    // ==== FOUR PROBABILITY (~11% base in T20) ====
    double p4 = 0.11;
    p4 *= pow(batter.batPower / 55, 0.5);
    p4 *= pow(batter.batAggression / 55, 0.3);
    p4 *= max(0.55, 1 - bowler.effectiveBowlAccuracy / 180);
    switch (phase) {
      case MatchPhase.powerplay: p4 *= 1.20; break;
      case MatchPhase.middle: p4 *= 0.90; break;
      case MatchPhase.death: p4 *= 1.15; break;
    }
    if (_pitchType == PitchType.flat) p4 *= 1.10;
    double teamFieldAvg = _bowlingTeam.map((p) => p.fieldCatching).reduce((a, b) => a + b) / _bowlingTeam.length;
    p4 *= (1.0 - (teamFieldAvg - 50) / 300);
    if (ballsFaced >= 15) p4 *= 1.15;
    if (ballsFaced <= 3) p4 *= 0.75;
    if (_isFreeHit) p4 *= 1.25;
    p4 = p4.clamp(0.04, 0.22);

    // ==== SIX PROBABILITY (~6% base in T20) ====
    double p6 = 0.06;
    p6 *= pow(batter.effectiveBatPower / 55, 0.8);
    p6 *= pow(batter.effectiveBatAggression / 55, 0.4);
    p6 *= max(0.50, 1 - bowler.effectiveBowlAccuracy / 200);
    switch (phase) {
      case MatchPhase.powerplay: p6 *= 0.85; break;
      case MatchPhase.middle: p6 *= 0.80; break;
      case MatchPhase.death: p6 *= 1.50; break;
    }
    if (_pitchType == PitchType.flat) p6 *= 1.08;
    if (ballsFaced >= 20) p6 *= 1.20;
    if (ballsFaced <= 3) p6 *= 0.60;
    if (_isFreeHit) p6 *= 1.40;
    if (_target != null) {
      final rrr = _calcRequiredRR();
      if (rrr > _state.currentRunRate + 3) {
        p6 *= 1.30;
        p4 *= 1.10;
      }
    }
    p6 = p6.clamp(0.02, 0.16);

    // ==== DOTS, SINGLES, TWOS, THREES ====
    double aggrFactor = (batter.batAggression - 50) / 200;

    double pDot = 0.37;
    pDot *= (1 - aggrFactor * 0.5);
    pDot *= (bowler.bowlAccuracy / 70);
    if (phase == MatchPhase.powerplay) pDot *= 0.90;
    if (phase == MatchPhase.death) pDot *= 0.85;
    if (_isFreeHit) pDot *= 0.60;
    pDot = pDot.clamp(0.20, 0.50);

    double pSingle = 0.27;
    pSingle *= (batter.batRunning / 60) * 0.5 + 0.5;
    pSingle *= (batter.batBaseSR / 120) * 0.3 + 0.7;
    pSingle = pSingle.clamp(0.16, 0.36);

    double pTwo = 0.08;
    pTwo *= (batter.batRunning / 60) * 0.5 + 0.5;
    pTwo = pTwo.clamp(0.04, 0.14);

    double pThree = 0.008;
    pThree *= (batter.batRunning / 60);
    pThree *= (1 - teamFieldAvg / 150);
    pThree = pThree.clamp(0.002, 0.02);

    double pExtra = 0.035;
    pExtra *= max(0.3, (1 - bowler.bowlAccuracy / 120));
    pExtra = pExtra.clamp(0.015, 0.06);

    // ==== NORMALIZE ====
    double total = wpBase + pDot + pSingle + pTwo + pThree + p4 + p6 + pExtra;
    wpBase /= total;
    pDot /= total;
    pSingle /= total;
    pTwo /= total;
    pThree /= total;
    p4 /= total;
    p6 /= total;
    pExtra /= total;

    // ==== ROLL ====
    double rand = _rng.nextDouble();
    double cumulative = 0;

    BallOutcome outcome;
    int runs;
    ExtraType extraType = ExtraType.none;
    WicketType? wicketType;
    String? fielderId;
    String? dismissedId;

    cumulative += wpBase;
    if (rand < cumulative) {
      outcome = BallOutcome.wicket;
      runs = 0;
      if (_isFreeHit) {
        wicketType = WicketType.runout;
      } else {
        wicketType = _resolveWicketType(bowler);
      }
      dismissedId = batter.id;
      if (wicketType == WicketType.caught || wicketType == WicketType.caughtBehind) {
        fielderId = _selectFielder();
      }
    } else {
      cumulative += pDot;
      if (rand < cumulative) {
        outcome = BallOutcome.dot;
        runs = 0;
      } else {
        cumulative += pSingle;
        if (rand < cumulative) {
          outcome = BallOutcome.single;
          runs = 1;
        } else {
          cumulative += pTwo;
          if (rand < cumulative) {
            outcome = BallOutcome.two;
            runs = 2;
          } else {
            cumulative += pThree;
            if (rand < cumulative) {
              outcome = BallOutcome.three;
              runs = 3;
            } else {
              cumulative += p4;
              if (rand < cumulative) {
                outcome = BallOutcome.four;
                runs = 4;
              } else {
                cumulative += p6;
                if (rand < cumulative) {
                  outcome = BallOutcome.six;
                  runs = 6;
                } else {
                  outcome = BallOutcome.extra;
                  runs = 1;
                  extraType = _rng.nextBool() ? ExtraType.wide : ExtraType.noball;
                }
              }
            }
          }
        }
      }
    }

    String commText = _commentary.generate(outcome, batter, bowler, _state, runs, wicketType,
        isFreeHit: _isFreeHit);

    return BallResult(
      outcome: outcome,
      runs: runs,
      wicketType: wicketType,
      fielderId: fielderId,
      dismissedPlayerId: dismissedId,
      extraType: extraType,
      commentary: commText,
      isFreeHit: _isFreeHit,
    );
  }

  double _calcRequiredRR() {
    if (_target == null) return 0;
    final runsNeeded = _target! - _state.totalRuns;
    final ballsRemaining = 120 - _state.legalDeliveries;
    if (ballsRemaining <= 0) return 999;
    return (runsNeeded / (ballsRemaining / 6));
  }

  WicketType _resolveWicketType(Player bowler) {
    double teamFieldAvg = _bowlingTeam.map((p) => p.fieldCatching).reduce((a, b) => a + b) / _bowlingTeam.length;

    // T20 dismissal distribution: caught ~55%, bowled ~18%, LBW ~10%, run out ~8%, stumped ~5%, c-behind ~4%
    double rawCaught = 55 + (teamFieldAvg - 50) * 0.3;
    double rawBowled = 18 + (bowler.bowlAccuracy - 50) * 0.1;
    double rawLBW = 10 + (bowler.bowlAccuracy - 50) * 0.08;
    double rawRunOut = 8;
    double rawStumped = 1;
    double rawCaughtBehind = 3;

    if (bowler.bowlingStyle.isSpin) {
      rawStumped = 6 + bowler.bowlFlight * 0.05;
      rawCaughtBehind = 1;
    } else {
      rawStumped = 1;
      rawCaughtBehind = 5 + bowler.bowlSwing * 0.04;
    }

    double total = rawCaught + rawBowled + rawLBW + rawRunOut + rawStumped + rawCaughtBehind;
    double rand = _rng.nextDouble() * total;

    double cum = rawCaught;
    if (rand < cum) return WicketType.caught;
    cum += rawBowled;
    if (rand < cum) return WicketType.bowled;
    cum += rawLBW;
    if (rand < cum) return WicketType.lbw;
    cum += rawRunOut;
    if (rand < cum) return WicketType.runout;
    cum += rawStumped;
    if (rand < cum) return WicketType.stumped;
    return WicketType.caughtBehind;
  }

  String _selectFielder() {
    double total = 0;
    for (final p in _bowlingTeam) {
      total += p.fieldCatching;
    }
    double rand = _rng.nextDouble() * total;
    double cum = 0;
    for (final p in _bowlingTeam) {
      cum += p.fieldCatching;
      if (rand < cum) return p.id;
    }
    return _bowlingTeam.first.id;
  }

  void _applyBallResult(BallResult result, Player batter, Player bowler, OverSummary overSummary) {
    final batterStat = _state.batterStats[batter.id]!;
    final bowlerStat = _state.bowlerStats[bowler.id]!;

    if (result.extraType == ExtraType.none) {
      batterStat.ballsFaced++;
    }

    int runsToAdd = result.runs;
    _state.totalRuns += runsToAdd;
    _state.partnershipRuns += runsToAdd;
    _state.partnershipBalls++;

    if (result.outcome == BallOutcome.extra) {
      _state.extras += result.runs;
      bowlerStat.runsConceded += result.runs;
      bowlerStat.extras++;
    } else {
      batterStat.runs += result.runs;
      bowlerStat.runsConceded += result.runs;

      if (result.extraType == ExtraType.none) {
        bowlerStat.ballsBowled++;
      }

      if (result.outcome == BallOutcome.dot) {
        bowlerStat.dots++;
      } else if (result.outcome == BallOutcome.four) {
        batterStat.fours++;
        bowlerStat.fours++;
      } else if (result.outcome == BallOutcome.six) {
        batterStat.sixes++;
        bowlerStat.sixes++;
      }
    }

    // Handle wicket
    if (result.outcome == BallOutcome.wicket) {
      batterStat.isOut = true;
      batterStat.dismissalType = result.wicketType;
      batterStat.bowlerOnDismissal = bowler.id;
      bowlerStat.wickets++;
      _state.wickets++;

      // Record partnership
      if (_state.partnerships.isNotEmpty) {
        _state.partnerships.last.runs = _state.partnershipRuns;
        _state.partnerships.last.balls = _state.partnershipBalls;
      }

      // Bring next batter
      if (_state.nextBatterIndex < _battingOrder.length && _state.wickets < 10) {
        final nextBatter = _battingTeam[_battingOrder[_state.nextBatterIndex]];
        _state.batterStats[nextBatter.id] = BatterInningsStats(playerId: nextBatter.id);
        _state.currentBatterIndex = _state.nextBatterIndex;
        _state.nextBatterIndex++;

        _state.partnershipRuns = 0;
        _state.partnershipBalls = 0;
        _state.partnerships.add(PartnershipEntry(
          batter1Id: _getNonStriker().id,
          batter2Id: nextBatter.id,
          wicket: _state.wickets + 1,
        ));
      }
    }

    // Rotate strike on odd runs
    if (result.runs % 2 == 1) {
      _rotateStrike();
    }
  }

  void _rotateStrike() {
    final temp = _state.currentBatterIndex;
    _state.currentBatterIndex = _state.nonStrikerIndex;
    _state.nonStrikerIndex = temp;
  }

  MatchResult simulateMatch({
    required List<Player> team1Players,
    required List<Player> team2Players,
    required List<int> team1BattingOrder,
    required List<int> team2BattingOrder,
    required String team1Id,
    required String team2Id,
    required String battingFirstId,
    required PitchType pitchType,
    required Weather weather,
    required bool isTeam1Home,
    int? seed,
  }) {
    final battingFirst = battingFirstId == team1Id;

    // First innings
    final innings1 = simulateInnings(
      battingTeam: battingFirst ? team1Players : team2Players,
      battingOrder: battingFirst ? team1BattingOrder : team2BattingOrder,
      bowlingTeam: battingFirst ? team2Players : team1Players,
      pitchType: pitchType,
      weather: weather,
      isHomeTeam: battingFirst ? isTeam1Home : !isTeam1Home,
      seed: seed,
    );

    // Second innings
    final innings2 = simulateInnings(
      battingTeam: battingFirst ? team2Players : team1Players,
      battingOrder: battingFirst ? team2BattingOrder : team1BattingOrder,
      bowlingTeam: battingFirst ? team1Players : team2Players,
      pitchType: pitchType,
      weather: weather,
      isHomeTeam: battingFirst ? !isTeam1Home : isTeam1Home,
      target: innings1.totalRuns + 1,
      seed: seed != null ? seed + 1 : null,
    );

    // Determine winner
    String winnerId;
    int margin;
    WinType winType;

    final firstTeamId = battingFirst ? team1Id : team2Id;
    final secondTeamId = battingFirst ? team2Id : team1Id;

    if (innings2.totalRuns > innings1.totalRuns) {
      winnerId = secondTeamId;
      margin = 10 - innings2.wickets;
      winType = WinType.wickets;
    } else if (innings1.totalRuns > innings2.totalRuns) {
      winnerId = firstTeamId;
      margin = innings1.totalRuns - innings2.totalRuns;
      winType = WinType.runs;
    } else {
      // Tie — in a full game would go to super over, simplified for now
      winnerId = _rng.nextBool() ? team1Id : team2Id;
      margin = 0;
      winType = WinType.superOver;
    }

    // Generate player stats
    final playerStats = <PlayerMatchStats>[];
    _generatePlayerStats(playerStats, innings1, innings2, battingFirst ? team1Id : team2Id);
    _generatePlayerStats(playerStats, innings2, innings1, battingFirst ? team2Id : team1Id);

    // Determine player of the match
    String potm = '';
    double bestRating = 0;
    for (final ps in playerStats) {
      if (ps.playerRating > bestRating) {
        bestRating = ps.playerRating;
        potm = ps.playerId;
      }
    }

    return MatchResult(
      innings1: innings1,
      innings2: innings2,
      winnerTeamId: winnerId,
      winMargin: margin,
      winType: winType,
      playerStats: playerStats,
      playerOfMatch: potm,
    );
  }

  void _generatePlayerStats(List<PlayerMatchStats> stats, InningsState batting, InningsState bowling, String teamId) {
    for (final entry in batting.batterStats.entries) {
      final bs = entry.value;
      final bw = bowling.bowlerStats[entry.key];
      stats.add(PlayerMatchStats(
        playerId: entry.key,
        matchId: '',
        runsScored: bs.runs,
        ballsFaced: bs.ballsFaced,
        foursHit: bs.fours,
        sixesHit: bs.sixes,
        howDismissed: bs.isOut
            ? DismissalType.values[bs.dismissalType?.index ?? 0]
            : DismissalType.notout,
        wicketsTaken: bw?.wickets ?? 0,
        runsConceded: bw?.runsConceded ?? 0,
        ballsBowled: bw?.ballsBowled ?? 0,
        playerRating: _calcRating(bs, bw),
      ));
    }
  }

  double _calcRating(BatterInningsStats bat, BowlerInningsStats? bowl) {
    double rating = 5.0;
    // Batting contribution
    if (bat.ballsFaced > 0) {
      rating += (bat.runs / 15).clamp(0, 3.0);
      if (bat.runs >= 50) rating += 1.0;
      if (bat.runs >= 75) rating += 0.5;
      if (bat.strikeRate > 150 && bat.ballsFaced > 10) rating += 0.5;
      if (bat.fours >= 4) rating += 0.3;
      if (bat.sixes >= 3) rating += 0.3;
    }
    // Bowling contribution
    if (bowl != null && bowl.ballsBowled > 0) {
      rating += (bowl.wickets * 0.9).clamp(0, 2.5);
      if (bowl.economy < 7 && bowl.ballsBowled >= 12) rating += 0.5;
      if (bowl.economy < 6 && bowl.ballsBowled >= 18) rating += 0.5;
      if (bowl.wickets >= 3) rating += 0.5;
    }
    return rating.clamp(1.0, 10.0);
  }
}

class CommentaryEngine {
  final Random _rng = Random();

  final _dotTemplates = [
    'Good length from {bowler}. {batter} defends solidly.',
    '{batter} beaten outside off stump. Dot ball.',
    'Tight line from {bowler}, pushed to mid-on. No run.',
    '{batter} plays and misses at a delivery from {bowler}.',
    'Well bowled by {bowler}. {batter} cramped for room.',
    '{bowler} fires in a yorker length. {batter} digs it out. No run.',
    'Back of a length, {batter} ducks under it. Dot ball.',
    'Pushed to cover, no single available. Good fielding.',
  ];

  final _singleTemplates = [
    '{batter} works it through mid-wicket. They cross for one.',
    'Driven to cover, sharp single taken.',
    'Flicked off the pads, one run.',
    '{batter} pushes into the gap, quick single.',
    'Dabbed to third man for a single.',
    'Guided to backward point. Easy single taken.',
    '{batter} nurdles it off the hip for one.',
  ];

  final _twoTemplates = [
    '{batter} drives through the gap. Quick running, two taken.',
    'Pulled to deep mid-wicket. They come back for two.',
    'Cut away square, excellent running. Two runs.',
    '{batter} clips it past the fielder. Good running for two.',
    'Flicked through mid-wicket, they scramble back for the second.',
  ];

  final _threeTemplates = [
    '{batter} finds the gap! Outstanding running, three taken!',
    'Misfield! They sneak in for three. Pressure on the fielding side.',
    'Driven hard past cover, the ball rolls to the boundary rope but is cut off. Three runs.',
  ];

  final _fourTemplates = [
    'FOUR! {batter} drives through the covers beautifully!',
    'FOUR! Pulled powerfully through mid-wicket!',
    'FOUR! Swept hard, beats the fielder!',
    'FOUR! Edged and it races to the third man boundary!',
    'FOUR! {batter} smashes {bowler} through extra cover!',
    'FOUR! Cut away with authority! That raced to the fence!',
    'FOUR! Magnificent straight drive from {batter}!',
    'FOUR! Flicked off the pads, bisects the fielders on the leg side!',
    'FOUR! Short ball and {batter} hooks it away! No stopping that!',
    'FOUR! {batter} leans into that drive. Textbook shot!',
  ];

  final _sixTemplates = [
    'SIX! {batter} launches {bowler} over long-on!',
    'SIX! Down the ground, enormous hit!',
    'SIX! {batter} goes over the top! Massive!',
    'SIX! Scooped over fine leg! Audacious from {batter}!',
    'SIX! {bowler} is deposited into the stands!',
    'SIX! Steps out and smashes it downtown! What a hit!',
    'SIX! Maximum! {batter} picks up the length early and dispatches it!',
    'SIX! Reverse-swept for a maximum! Unbelievable from {batter}!',
    'SIX! Towering hit from {batter}! That has gone way into the crowd!',
  ];

  final _wicketTemplates = {
    WicketType.bowled: [
      'BOWLED! {bowler} cleans up {batter}! The stumps are shattered!',
      'BOWLED HIM! {batter} misses completely, the bails fly off!',
      'What a delivery from {bowler}! {batter} is bowled through the gate!',
      'TIMBER! {bowler} knocks over the off stump! {batter} is gone!',
    ],
    WicketType.caught: [
      'CAUGHT! {batter} finds the fielder! {bowler} strikes!',
      'OUT! {batter} holes out! A mistimed shot and it\'s a simple catch!',
      'TAKEN! Superb catch! {batter} has to walk back!',
      'CAUGHT! In the deep! {batter} tried to go big but didn\'t get enough on it!',
      'OUT! What a catch! Diving catch in the outfield! {batter} is stunned!',
    ],
    WicketType.lbw: [
      'LBW! Trapped by {bowler}! {batter} is pinned on the crease!',
      'OUT! Plumb in front! {bowler} gets {batter} leg before!',
      'LBW! Dead in front! No need for a review there!',
    ],
    WicketType.runout: [
      'RUN OUT! Direct hit! {batter} was short of the crease!',
      'RUN OUT! Brilliant fielding! {batter} is caught short!',
      'RUN OUT! Terrible mix-up between the batters! {batter} has to go!',
    ],
    WicketType.stumped: [
      'STUMPED! Lightning quick behind the stumps! {batter} was dancing down!',
      'STUMPED! {batter} came too far forward and the keeper whips off the bails!',
    ],
    WicketType.caughtBehind: [
      'CAUGHT BEHIND! Thin edge from {batter}! {bowler} gets the breakthrough!',
      'OUT! Feathered to the keeper! {batter} has to go!',
      'CAUGHT BEHIND! Superb bowling from {bowler}, just nicked it!',
    ],
  };

  final _extraTemplates = [
    'Wide! Drifting down leg side. An extra run.',
    'No ball! {bowler} overstepped. Free hit coming up!',
    'Wide! Too much width from {bowler}. Extra run.',
    'No ball! {bowler} overstepped the crease. Free hit next ball!',
  ];

  String generate(BallOutcome outcome, Player batter, Player bowler, InningsState state, int runs, WicketType? wType,
      {bool isFreeHit = false}) {
    String template;
    String prefix = isFreeHit && outcome != BallOutcome.wicket ? 'FREE HIT! ' : '';

    switch (outcome) {
      case BallOutcome.dot:
        template = _dotTemplates[_rng.nextInt(_dotTemplates.length)];
        break;
      case BallOutcome.single:
        template = _singleTemplates[_rng.nextInt(_singleTemplates.length)];
        break;
      case BallOutcome.two:
        template = _twoTemplates[_rng.nextInt(_twoTemplates.length)];
        break;
      case BallOutcome.three:
        template = _threeTemplates[_rng.nextInt(_threeTemplates.length)];
        break;
      case BallOutcome.four:
        template = _fourTemplates[_rng.nextInt(_fourTemplates.length)];
        break;
      case BallOutcome.six:
        template = _sixTemplates[_rng.nextInt(_sixTemplates.length)];
        break;
      case BallOutcome.wicket:
        final templates = _wicketTemplates[wType] ?? _wicketTemplates[WicketType.caught]!;
        template = templates[_rng.nextInt(templates.length)];
        break;
      case BallOutcome.extra:
        template = _extraTemplates[_rng.nextInt(_extraTemplates.length)];
        break;
    }

    return prefix + template
        .replaceAll('{batter}', batter.shortName)
        .replaceAll('{bowler}', bowler.shortName)
        .replaceAll('{team_total}', '${state.totalRuns}');
  }
}
