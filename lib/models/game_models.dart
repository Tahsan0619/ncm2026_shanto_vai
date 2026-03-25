import 'package:uuid/uuid.dart';
import 'enums.dart';

const _uuid = Uuid();

class Team {
  final String id;
  String teamName;
  String shortName;
  String homeCity;
  String stadiumId;
  int budget; // in lakhs
  int reputation; // 0-100
  String primaryColor;
  String secondaryColor;
  AIStyle aiStyle;
  bool isUserTeam;
  String logoEmoji; // Cricket-themed emoji icon

  Team({
    String? id,
    required this.teamName,
    required this.shortName,
    required this.homeCity,
    required this.stadiumId,
    this.budget = 12000, // 120 crore = 12000 lakh
    this.reputation = 50,
    this.primaryColor = '#1565C0',
    this.secondaryColor = '#FFFFFF',
    this.aiStyle = AIStyle.balanced,
    this.isUserTeam = false,
    this.logoEmoji = '🏏',
  }) : id = id ?? _uuid.v4();

  int get budgetInCrore => budget ~/ 100;

  Map<String, dynamic> toJson() => {
    'id': id, 'teamName': teamName, 'shortName': shortName,
    'homeCity': homeCity, 'stadiumId': stadiumId, 'budget': budget,
    'reputation': reputation, 'primaryColor': primaryColor,
    'secondaryColor': secondaryColor, 'aiStyle': aiStyle.index,
    'isUserTeam': isUserTeam, 'logoEmoji': logoEmoji,
  };

  factory Team.fromJson(Map<String, dynamic> json) => Team(
    id: json['id'], teamName: json['teamName'], shortName: json['shortName'],
    homeCity: json['homeCity'], stadiumId: json['stadiumId'], budget: json['budget'],
    reputation: json['reputation'], primaryColor: json['primaryColor'],
    secondaryColor: json['secondaryColor'],
    aiStyle: AIStyle.values[json['aiStyle']], isUserTeam: json['isUserTeam'],
    logoEmoji: json['logoEmoji'] ?? '🏏',
  );
}

class Stadium {
  final String id;
  String name;
  String city;
  int capacity;
  int avgTicketPrice;
  PitchType pitchType;
  int upgradeLevel;

  Stadium({
    String? id,
    required this.name,
    required this.city,
    this.capacity = 40000,
    this.avgTicketPrice = 900,
    this.pitchType = PitchType.flat,
    this.upgradeLevel = 0,
  }) : id = id ?? _uuid.v4();

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'city': city, 'capacity': capacity,
    'avgTicketPrice': avgTicketPrice, 'pitchType': pitchType.index,
    'upgradeLevel': upgradeLevel,
  };

  factory Stadium.fromJson(Map<String, dynamic> json) => Stadium(
    id: json['id'], name: json['name'], city: json['city'],
    capacity: json['capacity'], avgTicketPrice: json['avgTicketPrice'],
    pitchType: PitchType.values[json['pitchType']], upgradeLevel: json['upgradeLevel'],
  );
}

class Contract {
  final String id;
  String playerId;
  String teamId;
  int startSeason;
  int endSeason;
  int baseSalary; // in lakhs
  ContractStatus status;

  Contract({
    String? id,
    required this.playerId,
    required this.teamId,
    required this.startSeason,
    required this.endSeason,
    required this.baseSalary,
    this.status = ContractStatus.active,
  }) : id = id ?? _uuid.v4();

  Map<String, dynamic> toJson() => {
    'id': id, 'playerId': playerId, 'teamId': teamId,
    'startSeason': startSeason, 'endSeason': endSeason,
    'baseSalary': baseSalary, 'status': status.index,
  };

  factory Contract.fromJson(Map<String, dynamic> json) => Contract(
    id: json['id'], playerId: json['playerId'], teamId: json['teamId'],
    startSeason: json['startSeason'], endSeason: json['endSeason'],
    baseSalary: json['baseSalary'], status: ContractStatus.values[json['status']],
  );
}

class StandingsEntry {
  String teamId;
  int played;
  int won;
  int lost;
  int tied;
  int noResult;
  int points;
  double nrr;
  double totalRunsScored;
  double totalOversFaced;
  double totalRunsConceded;
  double totalOversBowled;

  StandingsEntry({
    required this.teamId,
    this.played = 0,
    this.won = 0,
    this.lost = 0,
    this.tied = 0,
    this.noResult = 0,
    this.points = 0,
    this.nrr = 0.0,
    this.totalRunsScored = 0,
    this.totalOversFaced = 0,
    this.totalRunsConceded = 0,
    this.totalOversBowled = 0,
  });

  void updateNRR() {
    if (totalOversFaced > 0 && totalOversBowled > 0) {
      nrr = (totalRunsScored / totalOversFaced) - (totalRunsConceded / totalOversBowled);
    }
  }

  List<String> recentForm = []; // W, L, T, NR — last 5

  Map<String, dynamic> toJson() => {
    'teamId': teamId, 'played': played, 'won': won, 'lost': lost,
    'tied': tied, 'noResult': noResult, 'points': points, 'nrr': nrr,
    'totalRunsScored': totalRunsScored, 'totalOversFaced': totalOversFaced,
    'totalRunsConceded': totalRunsConceded, 'totalOversBowled': totalOversBowled,
    'recentForm': recentForm,
  };

  factory StandingsEntry.fromJson(Map<String, dynamic> json) {
    final e = StandingsEntry(
      teamId: json['teamId'], played: json['played'], won: json['won'],
      lost: json['lost'], tied: json['tied'] ?? 0, noResult: json['noResult'] ?? 0,
      points: json['points'], nrr: (json['nrr'] as num).toDouble(),
      totalRunsScored: (json['totalRunsScored'] as num).toDouble(),
      totalOversFaced: (json['totalOversFaced'] as num).toDouble(),
      totalRunsConceded: (json['totalRunsConceded'] as num).toDouble(),
      totalOversBowled: (json['totalOversBowled'] as num).toDouble(),
    );
    e.recentForm = List<String>.from(json['recentForm'] ?? []);
    return e;
  }
}

class MatchFixture {
  final String id;
  String seasonId;
  String homeTeamId;
  String awayTeamId;
  int matchDay;
  int matchNumber;
  String stadiumId;
  MatchStatus status;
  String? matchType; // 'league', 'qualifier1', 'eliminator', 'qualifier2', 'final'

  // Result data
  String? tossWinnerId;
  TossDecision? tossDecision;
  String? battingFirstTeamId;
  int? innings1Score;
  int? innings1Wickets;
  double? innings1Overs;
  int? innings2Score;
  int? innings2Wickets;
  double? innings2Overs;
  String? winnerId;
  int? winMargin;
  WinType? winType;
  PitchType pitchType;
  Weather weather;

  MatchFixture({
    String? id,
    required this.seasonId,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.matchDay,
    required this.matchNumber,
    required this.stadiumId,
    this.status = MatchStatus.scheduled,
    this.matchType = 'league',
    this.tossWinnerId,
    this.tossDecision,
    this.battingFirstTeamId,
    this.innings1Score,
    this.innings1Wickets,
    this.innings1Overs,
    this.innings2Score,
    this.innings2Wickets,
    this.innings2Overs,
    this.winnerId,
    this.winMargin,
    this.winType,
    this.pitchType = PitchType.flat,
    this.weather = Weather.clear,
  }) : id = id ?? _uuid.v4();

  bool get isCompleted => status == MatchStatus.completed;
  bool get involvesTeam => true; // helper — check against specific team

  Map<String, dynamic> toJson() => {
    'id': id, 'seasonId': seasonId, 'homeTeamId': homeTeamId,
    'awayTeamId': awayTeamId, 'matchDay': matchDay, 'matchNumber': matchNumber,
    'stadiumId': stadiumId, 'status': status.index, 'matchType': matchType,
    'tossWinnerId': tossWinnerId, 'tossDecision': tossDecision?.index,
    'battingFirstTeamId': battingFirstTeamId,
    'innings1Score': innings1Score, 'innings1Wickets': innings1Wickets,
    'innings1Overs': innings1Overs,
    'innings2Score': innings2Score, 'innings2Wickets': innings2Wickets,
    'innings2Overs': innings2Overs,
    'winnerId': winnerId, 'winMargin': winMargin, 'winType': winType?.index,
    'pitchType': pitchType.index, 'weather': weather.index,
  };

  factory MatchFixture.fromJson(Map<String, dynamic> json) => MatchFixture(
    id: json['id'], seasonId: json['seasonId'], homeTeamId: json['homeTeamId'],
    awayTeamId: json['awayTeamId'], matchDay: json['matchDay'],
    matchNumber: json['matchNumber'], stadiumId: json['stadiumId'],
    status: MatchStatus.values[json['status']], matchType: json['matchType'],
    tossWinnerId: json['tossWinnerId'],
    tossDecision: json['tossDecision'] != null ? TossDecision.values[json['tossDecision']] : null,
    battingFirstTeamId: json['battingFirstTeamId'],
    innings1Score: json['innings1Score'], innings1Wickets: json['innings1Wickets'],
    innings1Overs: json['innings1Overs'] != null ? (json['innings1Overs'] as num).toDouble() : null,
    innings2Score: json['innings2Score'], innings2Wickets: json['innings2Wickets'],
    innings2Overs: json['innings2Overs'] != null ? (json['innings2Overs'] as num).toDouble() : null,
    winnerId: json['winnerId'], winMargin: json['winMargin'],
    winType: json['winType'] != null ? WinType.values[json['winType']] : null,
    pitchType: PitchType.values[json['pitchType'] ?? 0],
    weather: Weather.values[json['weather'] ?? 0],
  );
}

class PlayerMatchStats {
  String playerId;
  String matchId;
  int runsScored;
  int ballsFaced;
  int foursHit;
  int sixesHit;
  DismissalType howDismissed;
  int wicketsTaken;
  int runsConceded;
  int ballsBowled;
  int catchesTaken;
  int runOuts;
  double playerRating;

  PlayerMatchStats({
    required this.playerId,
    required this.matchId,
    this.runsScored = 0,
    this.ballsFaced = 0,
    this.foursHit = 0,
    this.sixesHit = 0,
    this.howDismissed = DismissalType.dnb,
    this.wicketsTaken = 0,
    this.runsConceded = 0,
    this.ballsBowled = 0,
    this.catchesTaken = 0,
    this.runOuts = 0,
    this.playerRating = 5.0,
  });

  double get strikeRate => ballsFaced > 0 ? (runsScored / ballsFaced) * 100 : 0;
  double get economy => ballsBowled > 0 ? (runsConceded / (ballsBowled / 6)) : 0;
  String get oversBowled {
    final full = ballsBowled ~/ 6;
    final rem = ballsBowled % 6;
    return '$full.$rem';
  }

  Map<String, dynamic> toJson() => {
    'playerId': playerId, 'matchId': matchId, 'runsScored': runsScored,
    'ballsFaced': ballsFaced, 'foursHit': foursHit, 'sixesHit': sixesHit,
    'howDismissed': howDismissed.index, 'wicketsTaken': wicketsTaken,
    'runsConceded': runsConceded, 'ballsBowled': ballsBowled,
    'catchesTaken': catchesTaken, 'runOuts': runOuts, 'playerRating': playerRating,
  };

  factory PlayerMatchStats.fromJson(Map<String, dynamic> json) => PlayerMatchStats(
    playerId: json['playerId'], matchId: json['matchId'],
    runsScored: json['runsScored'], ballsFaced: json['ballsFaced'],
    foursHit: json['foursHit'], sixesHit: json['sixesHit'],
    howDismissed: DismissalType.values[json['howDismissed']],
    wicketsTaken: json['wicketsTaken'], runsConceded: json['runsConceded'],
    ballsBowled: json['ballsBowled'], catchesTaken: json['catchesTaken'] ?? 0,
    runOuts: json['runOuts'] ?? 0,
    playerRating: (json['playerRating'] as num).toDouble(),
  );
}

class PlayerSeasonStats {
  String playerId;
  int season;
  int matches;
  int inningsBatted;
  int runs;
  int timesOut;
  int ballsFaced;
  int highest;
  int fifties;
  int hundreds;
  int inningsBowled;
  int wickets;
  int runsConceded;
  int ballsBowled;
  int catches;
  int foursHit;
  int sixesHit;

  PlayerSeasonStats({
    required this.playerId,
    required this.season,
    this.matches = 0,
    this.inningsBatted = 0,
    this.runs = 0,
    this.timesOut = 0,
    this.ballsFaced = 0,
    this.highest = 0,
    this.fifties = 0,
    this.hundreds = 0,
    this.inningsBowled = 0,
    this.wickets = 0,
    this.runsConceded = 0,
    this.ballsBowled = 0,
    this.catches = 0,
    this.foursHit = 0,
    this.sixesHit = 0,
  });

  double get battingAvg => timesOut > 0 ? runs / timesOut : runs.toDouble();
  double get battingSR => ballsFaced > 0 ? (runs / ballsFaced) * 100 : 0;
  double get bowlingAvg => wickets > 0 ? runsConceded / wickets : 0;
  double get economy => ballsBowled > 0 ? (runsConceded / (ballsBowled / 6)) : 0;

  Map<String, dynamic> toJson() => {
    'playerId': playerId, 'season': season, 'matches': matches,
    'inningsBatted': inningsBatted, 'runs': runs, 'timesOut': timesOut,
    'ballsFaced': ballsFaced, 'highest': highest, 'fifties': fifties,
    'hundreds': hundreds, 'inningsBowled': inningsBowled, 'wickets': wickets,
    'runsConceded': runsConceded, 'ballsBowled': ballsBowled,
    'catches': catches, 'foursHit': foursHit, 'sixesHit': sixesHit,
  };

  factory PlayerSeasonStats.fromJson(Map<String, dynamic> json) => PlayerSeasonStats(
    playerId: json['playerId'], season: json['season'], matches: json['matches'],
    inningsBatted: json['inningsBatted'], runs: json['runs'],
    timesOut: json['timesOut'], ballsFaced: json['ballsFaced'],
    highest: json['highest'], fifties: json['fifties'], hundreds: json['hundreds'],
    inningsBowled: json['inningsBowled'], wickets: json['wickets'],
    runsConceded: json['runsConceded'], ballsBowled: json['ballsBowled'],
    catches: json['catches'] ?? 0, foursHit: json['foursHit'] ?? 0,
    sixesHit: json['sixesHit'] ?? 0,
  );
}

class Staff {
  final String id;
  String name;
  String teamId;
  StaffRole role;
  int technicalCoaching;
  int manManagement;
  int tacticalKnowledge;
  int motivation;
  int wage; // in lakhs

  Staff({
    String? id,
    required this.name,
    required this.teamId,
    required this.role,
    this.technicalCoaching = 50,
    this.manManagement = 50,
    this.tacticalKnowledge = 50,
    this.motivation = 50,
    this.wage = 10,
  }) : id = id ?? _uuid.v4();

  double get overallRating => (technicalCoaching + manManagement + tacticalKnowledge + motivation) / 4;

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'teamId': teamId, 'role': role.index,
    'technicalCoaching': technicalCoaching, 'manManagement': manManagement,
    'tacticalKnowledge': tacticalKnowledge, 'motivation': motivation, 'wage': wage,
  };

  factory Staff.fromJson(Map<String, dynamic> json) => Staff(
    id: json['id'], name: json['name'], teamId: json['teamId'],
    role: StaffRole.values[json['role']], technicalCoaching: json['technicalCoaching'],
    manManagement: json['manManagement'], tacticalKnowledge: json['tacticalKnowledge'],
    motivation: json['motivation'], wage: json['wage'],
  );
}

class GameNotification {
  final String id;
  String teamId;
  NotificationType type;
  NotificationPriority priority;
  String title;
  String message;
  bool isRead;
  bool actionRequired;
  DateTime createdAt;

  GameNotification({
    String? id,
    required this.teamId,
    required this.type,
    this.priority = NotificationPriority.normal,
    required this.title,
    required this.message,
    this.isRead = false,
    this.actionRequired = false,
    DateTime? createdAt,
  }) : id = id ?? _uuid.v4(),
       createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id, 'teamId': teamId, 'type': type.index, 'priority': priority.index,
    'title': title, 'message': message, 'isRead': isRead,
    'actionRequired': actionRequired, 'createdAt': createdAt.toIso8601String(),
  };

  factory GameNotification.fromJson(Map<String, dynamic> json) => GameNotification(
    id: json['id'], teamId: json['teamId'],
    type: NotificationType.values[json['type']],
    priority: NotificationPriority.values[json['priority']],
    title: json['title'], message: json['message'],
    isRead: json['isRead'], actionRequired: json['actionRequired'],
    createdAt: DateTime.parse(json['createdAt']),
  );
}

class Injury {
  final String id;
  String playerId;
  InjuryType injuryType;
  int gamesOut;
  int gamesRemaining;

  Injury({
    String? id,
    required this.playerId,
    required this.injuryType,
    required this.gamesOut,
    int? gamesRemaining,
  }) : id = id ?? _uuid.v4(),
       gamesRemaining = gamesRemaining ?? gamesOut;

  Map<String, dynamic> toJson() => {
    'id': id, 'playerId': playerId, 'injuryType': injuryType.index,
    'gamesOut': gamesOut, 'gamesRemaining': gamesRemaining,
  };

  factory Injury.fromJson(Map<String, dynamic> json) => Injury(
    id: json['id'], playerId: json['playerId'],
    injuryType: InjuryType.values[json['injuryType']],
    gamesOut: json['gamesOut'], gamesRemaining: json['gamesRemaining'],
  );
}
