import 'dart:math';
import 'package:uuid/uuid.dart';
import 'enums.dart';

const _uuid = Uuid();

class Player {
  final String id;
  String fullName;
  int age;
  String nationality;
  PlayerRole role;
  BattingStyle battingStyle;
  BowlingStyle bowlingStyle;
  BatPositionPref batPositionPref;
  bool retired;
  String? mentorId;
  String? teamId;

  // Batting (11)
  int batFrontFoot;
  int batBackFoot;
  int batAggression;
  int batVsSwing;
  int batVsSeam;
  int batVsSpin;
  int batPower;
  int batConcentration;
  int batDeath;
  int batPowerplay;
  int batRunning;

  // Fast Bowling (10)
  int bowlPace;
  int bowlAccuracy;
  int bowlSwing;
  int bowlSeam;
  int bowlSlowerBall;
  int bowlBouncer;
  int bowlYorker;
  int bowlDeath;
  int bowlNewBall;
  int bowlVariation;

  // Spin Bowling (8)
  int bowlOffSpin;
  int bowlLegSpin;
  int bowlGoogly;
  int bowlDoosra;
  int bowlArmBall;
  int bowlFlight;
  int bowlSpinAccuracy;
  int bowlMiddleOvers;

  // Fielding (6)
  int fieldCatching;
  int fieldSlipCatching;
  int fieldGround;
  int fieldThrowing;
  int keepStumping;
  int fieldAgility;

  // Mental (7)
  int experience;
  int form;
  int fitness;
  int pressureHandling;
  int morale;
  int personality;
  int determination;

  // Hidden
  int potentialAbility;
  int peakCa;

  int marketValue;
  bool isOverseas;

  Player({
    String? id,
    required this.fullName,
    required this.age,
    required this.nationality,
    required this.role,
    this.battingStyle = BattingStyle.right,
    this.bowlingStyle = BowlingStyle.none,
    this.batPositionPref = BatPositionPref.middle,
    this.retired = false,
    this.mentorId,
    this.teamId,
    this.batFrontFoot = 50,
    this.batBackFoot = 50,
    this.batAggression = 50,
    this.batVsSwing = 50,
    this.batVsSeam = 50,
    this.batVsSpin = 50,
    this.batPower = 50,
    this.batConcentration = 50,
    this.batDeath = 50,
    this.batPowerplay = 50,
    this.batRunning = 50,
    this.bowlPace = 40,
    this.bowlAccuracy = 50,
    this.bowlSwing = 30,
    this.bowlSeam = 30,
    this.bowlSlowerBall = 30,
    this.bowlBouncer = 30,
    this.bowlYorker = 30,
    this.bowlDeath = 40,
    this.bowlNewBall = 40,
    this.bowlVariation = 30,
    this.bowlOffSpin = 20,
    this.bowlLegSpin = 20,
    this.bowlGoogly = 15,
    this.bowlDoosra = 15,
    this.bowlArmBall = 15,
    this.bowlFlight = 20,
    this.bowlSpinAccuracy = 40,
    this.bowlMiddleOvers = 40,
    this.fieldCatching = 50,
    this.fieldSlipCatching = 40,
    this.fieldGround = 50,
    this.fieldThrowing = 50,
    this.keepStumping = 20,
    this.fieldAgility = 50,
    this.experience = 10,
    this.form = 65,
    this.fitness = 90,
    this.pressureHandling = 50,
    this.morale = 65,
    this.personality = 50,
    this.determination = 50,
    this.potentialAbility = 70,
    this.peakCa = 50,
    this.marketValue = 2000000,
    this.isOverseas = false,
  }) : id = id ?? _uuid.v4();

  double get overallCA {
    final allAttrs = [
      batFrontFoot, batBackFoot, batAggression, batVsSwing, batVsSeam, batVsSpin,
      batPower, batConcentration, batDeath, batPowerplay, batRunning,
      bowlPace, bowlAccuracy, bowlSwing, bowlSeam, bowlSlowerBall, bowlBouncer,
      bowlYorker, bowlDeath, bowlNewBall, bowlVariation,
      bowlOffSpin, bowlLegSpin, bowlGoogly, bowlDoosra, bowlArmBall,
      bowlFlight, bowlSpinAccuracy, bowlMiddleOvers,
      fieldCatching, fieldSlipCatching, fieldGround, fieldThrowing, keepStumping, fieldAgility,
      experience, form, fitness, pressureHandling, morale, personality, determination,
    ];
    return allAttrs.reduce((a, b) => a + b) / allAttrs.length;
  }

  double get battingCA {
    final attrs = [batFrontFoot, batBackFoot, batAggression, batVsSwing, batVsSeam,
      batVsSpin, batPower, batConcentration, batDeath, batPowerplay, batRunning];
    return attrs.reduce((a, b) => a + b) / attrs.length;
  }

  double get bowlingCA {
    final fast = [bowlPace, bowlAccuracy, bowlSwing, bowlSeam, bowlSlowerBall,
      bowlBouncer, bowlYorker, bowlDeath, bowlNewBall, bowlVariation];
    final spin = [bowlOffSpin, bowlLegSpin, bowlGoogly, bowlDoosra, bowlArmBall,
      bowlFlight, bowlSpinAccuracy, bowlMiddleOvers];
    final fastAvg = fast.reduce((a, b) => a + b) / fast.length;
    final spinAvg = spin.reduce((a, b) => a + b) / spin.length;
    return max(fastAvg, spinAvg);
  }

  double get combinedCA => (battingCA * 0.55) + (bowlingCA * 0.45);

  double get batBaseSR {
    double sr = 80 + (batAggression * 0.30) + (batFrontFoot * 0.10) + (batPower * 0.20);
    return sr.clamp(60, 195);
  }

  bool get canBowl => bowlAccuracy > 30;

  double get moraleModifier {
    if (morale >= 80) return 1.08;
    if (morale >= 60) return 1.0;
    if (morale >= 40) return 0.94;
    return 0.85;
  }

  int _applyMorale(int attr) => (attr * moraleModifier).round().clamp(1, 100);

  int get effectiveBatPower => _applyMorale(batPower);
  int get effectiveBatAggression => _applyMorale(batAggression);
  int get effectiveBowlAccuracy => _applyMorale(bowlAccuracy);
  int get effectiveBowlPace => _applyMorale(bowlPace);

  String get shortName {
    final parts = fullName.split(' ');
    if (parts.length == 1) return fullName;
    return '${parts.first[0]}. ${parts.last}';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'age': age,
    'nationality': nationality,
    'role': role.index,
    'battingStyle': battingStyle.index,
    'bowlingStyle': bowlingStyle.index,
    'batPositionPref': batPositionPref.index,
    'retired': retired,
    'mentorId': mentorId,
    'teamId': teamId,
    'batFrontFoot': batFrontFoot,
    'batBackFoot': batBackFoot,
    'batAggression': batAggression,
    'batVsSwing': batVsSwing,
    'batVsSeam': batVsSeam,
    'batVsSpin': batVsSpin,
    'batPower': batPower,
    'batConcentration': batConcentration,
    'batDeath': batDeath,
    'batPowerplay': batPowerplay,
    'batRunning': batRunning,
    'bowlPace': bowlPace,
    'bowlAccuracy': bowlAccuracy,
    'bowlSwing': bowlSwing,
    'bowlSeam': bowlSeam,
    'bowlSlowerBall': bowlSlowerBall,
    'bowlBouncer': bowlBouncer,
    'bowlYorker': bowlYorker,
    'bowlDeath': bowlDeath,
    'bowlNewBall': bowlNewBall,
    'bowlVariation': bowlVariation,
    'bowlOffSpin': bowlOffSpin,
    'bowlLegSpin': bowlLegSpin,
    'bowlGoogly': bowlGoogly,
    'bowlDoosra': bowlDoosra,
    'bowlArmBall': bowlArmBall,
    'bowlFlight': bowlFlight,
    'bowlSpinAccuracy': bowlSpinAccuracy,
    'bowlMiddleOvers': bowlMiddleOvers,
    'fieldCatching': fieldCatching,
    'fieldSlipCatching': fieldSlipCatching,
    'fieldGround': fieldGround,
    'fieldThrowing': fieldThrowing,
    'keepStumping': keepStumping,
    'fieldAgility': fieldAgility,
    'experience': experience,
    'form': form,
    'fitness': fitness,
    'pressureHandling': pressureHandling,
    'morale': morale,
    'personality': personality,
    'determination': determination,
    'potentialAbility': potentialAbility,
    'peakCa': peakCa,
    'marketValue': marketValue,
    'isOverseas': isOverseas,
  };

  factory Player.fromJson(Map<String, dynamic> json) => Player(
    id: json['id'],
    fullName: json['fullName'],
    age: json['age'],
    nationality: json['nationality'],
    role: PlayerRole.values[json['role']],
    battingStyle: BattingStyle.values[json['battingStyle']],
    bowlingStyle: BowlingStyle.values[json['bowlingStyle']],
    batPositionPref: BatPositionPref.values[json['batPositionPref']],
    retired: json['retired'] ?? false,
    mentorId: json['mentorId'],
    teamId: json['teamId'],
    batFrontFoot: json['batFrontFoot'],
    batBackFoot: json['batBackFoot'],
    batAggression: json['batAggression'],
    batVsSwing: json['batVsSwing'],
    batVsSeam: json['batVsSeam'],
    batVsSpin: json['batVsSpin'],
    batPower: json['batPower'],
    batConcentration: json['batConcentration'],
    batDeath: json['batDeath'],
    batPowerplay: json['batPowerplay'],
    batRunning: json['batRunning'],
    bowlPace: json['bowlPace'],
    bowlAccuracy: json['bowlAccuracy'],
    bowlSwing: json['bowlSwing'],
    bowlSeam: json['bowlSeam'],
    bowlSlowerBall: json['bowlSlowerBall'],
    bowlBouncer: json['bowlBouncer'],
    bowlYorker: json['bowlYorker'],
    bowlDeath: json['bowlDeath'],
    bowlNewBall: json['bowlNewBall'],
    bowlVariation: json['bowlVariation'],
    bowlOffSpin: json['bowlOffSpin'],
    bowlLegSpin: json['bowlLegSpin'],
    bowlGoogly: json['bowlGoogly'],
    bowlDoosra: json['bowlDoosra'],
    bowlArmBall: json['bowlArmBall'],
    bowlFlight: json['bowlFlight'],
    bowlSpinAccuracy: json['bowlSpinAccuracy'],
    bowlMiddleOvers: json['bowlMiddleOvers'],
    fieldCatching: json['fieldCatching'],
    fieldSlipCatching: json['fieldSlipCatching'],
    fieldGround: json['fieldGround'],
    fieldThrowing: json['fieldThrowing'],
    keepStumping: json['keepStumping'],
    fieldAgility: json['fieldAgility'],
    experience: json['experience'],
    form: json['form'],
    fitness: json['fitness'],
    pressureHandling: json['pressureHandling'],
    morale: json['morale'],
    personality: json['personality'],
    determination: json['determination'],
    potentialAbility: json['potentialAbility'],
    peakCa: json['peakCa'],
    marketValue: json['marketValue'],
    isOverseas: json['isOverseas'] ?? false,
  );
}
