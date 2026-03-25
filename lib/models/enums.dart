// All game enums

enum PlayerRole { batsman, bowler, allrounder, keeper }

enum BattingStyle { right, left }

enum BowlingStyle { fast, medium, offSpin, legSpin, slowLeft, none }

enum BatPositionPref { opener, top, middle, lower, tail }

enum PitchType { flat, seam, spin, paceFriendly }

enum Weather { clear, overcast, humid, hot, rain }

enum MatchStatus { scheduled, live, completed, abandoned }

enum MatchPhase { powerplay, middle, death }

enum TossDecision { bat, bowl }

enum WinType { runs, wickets, dls, superOver, noResult }

enum WicketType { bowled, caught, lbw, runout, stumped, caughtBehind }

enum BallOutcome { dot, single, two, three, four, six, wicket, extra }

enum ExtraType { wide, noball, bye, legbye, none }

enum DismissalType { bowled, caught, lbw, runout, stumped, caughtBehind, notout, retiredHurt, dnb }

enum ContractStatus { active, expired, terminated }

enum TransferType { buy, sell, loan, free }

enum AIStyle { aggressive, balanced, conservative }

enum Difficulty { easy, medium, hard, legend }

enum FieldingPreset { attacking, standard, defensive }

enum TeamTactics { aggressive, balanced, defensive }

enum TrainingType { individualFocus, teamTraining, rest, matchPreparation }

enum NotificationType { matchResult, injury, transfer, auction, scout, board, youthIntake, pressConference, sponsorship, contractExpiry }

enum NotificationPriority { urgent, normal, info }

enum InjuryType { hamstring, quad, calf, ankle, knee, back, shoulder, sideStrain, finger, wrist, concussion, fatigue }

enum StaffRole { headCoach, battingCoach, bowlingCoach, fieldingCoach, physio, analyst, scout }

enum SponsorType { kitSponsor, groundSponsor, broadcastSponsor }

enum AwardType { orangeCap, purpleCap, playerOfSeason, playerOfMatch }

enum SimulationMode { fullCommentary, overSummary, instantResult }

enum SeasonPhase { preSeason, auction, league, playoffs, postSeason }

enum PlayerTier { average, good, veryGood, elite }

extension PlayerRoleExt on PlayerRole {
  String get displayName {
    switch (this) {
      case PlayerRole.batsman: return 'Batsman';
      case PlayerRole.bowler: return 'Bowler';
      case PlayerRole.allrounder: return 'All-Rounder';
      case PlayerRole.keeper: return 'Wicket Keeper';
    }
  }

  String get shortName {
    switch (this) {
      case PlayerRole.batsman: return 'BAT';
      case PlayerRole.bowler: return 'BOWL';
      case PlayerRole.allrounder: return 'AR';
      case PlayerRole.keeper: return 'WK';
    }
  }
}

extension BowlingStyleExt on BowlingStyle {
  String get displayName {
    switch (this) {
      case BowlingStyle.fast: return 'Fast';
      case BowlingStyle.medium: return 'Medium';
      case BowlingStyle.offSpin: return 'Off Spin';
      case BowlingStyle.legSpin: return 'Leg Spin';
      case BowlingStyle.slowLeft: return 'Slow Left';
      case BowlingStyle.none: return 'None';
    }
  }

  bool get isSpin => this == BowlingStyle.offSpin || this == BowlingStyle.legSpin || this == BowlingStyle.slowLeft;
  bool get isPace => this == BowlingStyle.fast || this == BowlingStyle.medium;
}

extension DifficultyExt on Difficulty {
  String get displayName {
    switch (this) {
      case Difficulty.easy: return 'Easy';
      case Difficulty.medium: return 'Medium';
      case Difficulty.hard: return 'Hard';
      case Difficulty.legend: return 'Legend';
    }
  }

  double get optimalDecisionRate {
    switch (this) {
      case Difficulty.easy: return 0.70;
      case Difficulty.medium: return 0.85;
      case Difficulty.hard: return 0.98;
      case Difficulty.legend: return 1.0;
    }
  }
}

extension MatchPhaseExt on MatchPhase {
  static MatchPhase fromOver(int over) {
    if (over <= 6) return MatchPhase.powerplay;
    if (over <= 15) return MatchPhase.middle;
    return MatchPhase.death;
  }
}

extension InjuryTypeExt on InjuryType {
  String get displayName {
    switch (this) {
      case InjuryType.hamstring: return 'Hamstring';
      case InjuryType.quad: return 'Quadriceps';
      case InjuryType.calf: return 'Calf';
      case InjuryType.ankle: return 'Ankle';
      case InjuryType.knee: return 'Knee';
      case InjuryType.back: return 'Back';
      case InjuryType.shoulder: return 'Shoulder';
      case InjuryType.sideStrain: return 'Side Strain';
      case InjuryType.finger: return 'Finger';
      case InjuryType.wrist: return 'Wrist';
      case InjuryType.concussion: return 'Concussion';
      case InjuryType.fatigue: return 'Fatigue';
    }
  }

  List<int> get recoveryWeeksRange {
    switch (this) {
      case InjuryType.hamstring: return [4, 8];
      case InjuryType.quad: return [3, 6];
      case InjuryType.calf: return [2, 4];
      case InjuryType.ankle: return [2, 6];
      case InjuryType.knee: return [6, 12];
      case InjuryType.back: return [3, 8];
      case InjuryType.shoulder: return [4, 10];
      case InjuryType.sideStrain: return [2, 4];
      case InjuryType.finger: return [1, 3];
      case InjuryType.wrist: return [2, 6];
      case InjuryType.concussion: return [1, 2];
      case InjuryType.fatigue: return [1, 2];
    }
  }
}
