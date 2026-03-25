import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/enums.dart';
import '../models/player.dart';
import '../models/game_models.dart';
import '../data/data_generator.dart';
import '../engine/match_engine.dart';

class GameState extends ChangeNotifier {
  // Public refresh for UI-triggered state changes
  void refresh() => notifyListeners();

  // Core data
  List<Team> teams = [];
  List<Player> players = [];
  List<Stadium> stadiums = [];
  List<Contract> contracts = [];
  List<Staff> staff = [];
  List<MatchFixture> schedule = [];
  List<StandingsEntry> standings = [];
  List<GameNotification> notifications = [];
  List<Injury> injuries = [];
  Map<String, PlayerSeasonStats> seasonStats = {};

  // Game state
  String? userTeamId;
  String managerName = '';
  Difficulty difficulty = Difficulty.medium;
  int currentSeason = 1;
  int currentMatchDay = 1;
  SeasonPhase seasonPhase = SeasonPhase.preSeason;
  int boardConfidence = 60;
  SimulationMode simMode = SimulationMode.fullCommentary;
  String seasonId = '';

  // Auction state
  int auctionCurrentPlayerIndex = 0;
  Map<String, int> auctionBudgets = {};

  // Computed
  Team? get userTeam => teams.firstWhereOrNull((t) => t.id == userTeamId);
  List<Player> get userSquad => players.where((p) => p.teamId == userTeamId).toList();
  List<Player> get freeAgents => players.where((p) => p.teamId == null && !p.retired).toList();
  int get unreadNotifications => notifications.where((n) => !n.isRead && n.teamId == userTeamId).length;

  MatchFixture? get nextMatch {
    return schedule.where((m) =>
        m.status == MatchStatus.scheduled &&
        (m.homeTeamId == userTeamId || m.awayTeamId == userTeamId)
    ).fold<MatchFixture?>(null, (prev, m) => prev == null || m.matchDay < prev.matchDay ? m : prev);
  }

  List<MatchFixture> get completedMatches =>
      schedule.where((m) => m.isCompleted).toList()..sort((a, b) => b.matchNumber.compareTo(a.matchNumber));

  List<Player> getSquad(String teamId) => players.where((p) => p.teamId == teamId).toList();

  Team? getTeam(String id) => teams.firstWhereOrNull((t) => t.id == id);
  Player? getPlayer(String id) => players.firstWhereOrNull((p) => p.id == id);
  Stadium? getStadium(String id) => stadiums.firstWhereOrNull((s) => s.id == id);

  String getTeamName(String? id) => teams.firstWhereOrNull((t) => t.id == id)?.teamName ?? 'Unknown';
  String getTeamShort(String? id) => teams.firstWhereOrNull((t) => t.id == id)?.shortName ?? '???';

  PlayerSeasonStats getSeasonStats(String playerId) {
    return seasonStats.putIfAbsent(playerId, () => PlayerSeasonStats(playerId: playerId, season: currentSeason));
  }

  // ========================
  // INITIALIZATION
  // ========================

  void startNewGame({required String name, required String teamId, required Difficulty diff}) {
    managerName = name;
    difficulty = diff;
    currentSeason = 1;
    currentMatchDay = 1;
    seasonPhase = SeasonPhase.auction;
    boardConfidence = 60;
    seasonId = 'season_1';

    // Set user team
    for (final t in teams) {
      t.isUserTeam = t.id == teamId;
    }
    userTeamId = teamId;

    // Generate schedule
    final gen = DataGenerator();
    schedule = gen.generateSchedule(teams, seasonId);

    // Init standings
    standings = teams.map((t) => StandingsEntry(teamId: t.id)).toList();

    // Init season stats
    seasonStats.clear();
    for (final p in players) {
      seasonStats[p.id] = PlayerSeasonStats(playerId: p.id, season: currentSeason);
    }

    // Welcome notification
    notifications.add(GameNotification(
      teamId: userTeamId!,
      type: NotificationType.board,
      priority: NotificationPriority.normal,
      title: 'Welcome, Manager!',
      message: 'Welcome to ${userTeam?.teamName}! The board expects great things this season. Check your squad and prepare for the auction.',
    ));

    notifyListeners();
  }

  void generateWorld() {
    final gen = DataGenerator(42); // Fixed seed for consistency
    teams = gen.generateTeams();
    stadiums = gen.generateStadiums(teams);
    players = gen.generateAllPlayers(teams);
    contracts = gen.generateContracts(players, 1);
    staff = gen.generateStaff(teams);
    notifyListeners();
  }

  // ========================
  // MATCH SIMULATION
  // ========================

  MatchResult simulateMatch(MatchFixture fixture, {List<int>? userBattingOrder}) {
    final homeTeam = getTeam(fixture.homeTeamId)!;
    final awayTeam = getTeam(fixture.awayTeamId)!;

    var homePlayers = getSquad(homeTeam.id);
    var awayPlayers = getSquad(awayTeam.id);

    // Pick best XI for AI teams
    final homeXI = _selectXI(homePlayers, fixture.homeTeamId == userTeamId ? userBattingOrder : null);
    final awayXI = _selectXI(awayPlayers, fixture.awayTeamId == userTeamId ? userBattingOrder : null);

    // Toss
    final rng = Random();
    final tossWinner = rng.nextBool() ? fixture.homeTeamId : fixture.awayTeamId;
    final tossDecision = rng.nextBool() ? TossDecision.bat : TossDecision.bowl;
    final battingFirstId = (tossDecision == TossDecision.bat) ? tossWinner :
        (tossWinner == fixture.homeTeamId ? fixture.awayTeamId : fixture.homeTeamId);

    fixture.tossWinnerId = tossWinner;
    fixture.tossDecision = tossDecision;
    fixture.battingFirstTeamId = battingFirstId;

    // Default batting order (0-10)
    final defaultOrder = List.generate(11, (i) => i);

    final engine = MatchEngine();
    final result = engine.simulateMatch(
      team1Players: homeXI,
      team2Players: awayXI,
      team1BattingOrder: (fixture.homeTeamId == userTeamId && userBattingOrder != null) ? userBattingOrder : defaultOrder,
      team2BattingOrder: (fixture.awayTeamId == userTeamId && userBattingOrder != null) ? userBattingOrder : defaultOrder,
      team1Id: fixture.homeTeamId,
      team2Id: fixture.awayTeamId,
      battingFirstId: battingFirstId,
      pitchType: fixture.pitchType,
      weather: fixture.weather,
      isTeam1Home: true,
    );

    // Update fixture
    fixture.innings1Score = result.innings1.totalRuns;
    fixture.innings1Wickets = result.innings1.wickets;
    fixture.innings1Overs = result.innings1.oversCompleted;
    fixture.innings2Score = result.innings2.totalRuns;
    fixture.innings2Wickets = result.innings2.wickets;
    fixture.innings2Overs = result.innings2.oversCompleted;
    fixture.winnerId = result.winnerTeamId;
    fixture.winMargin = result.winMargin;
    fixture.winType = result.winType;
    fixture.status = MatchStatus.completed;

    // Update standings
    _updateStandings(fixture, result);

    // Update player stats
    _updatePlayerStats(result);

    // Update form and morale
    _updatePostMatchAttributes(fixture, result);

    // Check injuries
    _checkInjuries(homeXI + awayXI);

    // Advance match day
    _advanceMatchDay();

    notifyListeners();
    return result;
  }

  List<Player> _selectXI(List<Player> squad, List<int>? userOrder) {
    if (userOrder != null) {
      // User has set their own order — take first 11
      return squad.take(11).toList();
    }

    // AI XI selection
    final eligible = squad.where((p) => p.fitness > 60 && p.form > 40 && !_isInjured(p.id)).toList();
    if (eligible.length < 11) {
      final fallback = squad.where((p) => p.fitness > 20 && !_isInjured(p.id)).toList();
      return fallback.take(min(11, fallback.length)).toList();
    }

    final xi = <Player>[];

    // 1 keeper
    final keepers = eligible.where((p) => p.role == PlayerRole.keeper).toList()
      ..sort((a, b) => b.keepStumping.compareTo(a.keepStumping));
    if (keepers.isNotEmpty) {
      xi.add(keepers.first);
    }

    // 2 openers
    final openers = eligible.where((p) => !xi.contains(p) && p.role == PlayerRole.batsman &&
        (p.batPositionPref == BatPositionPref.opener || p.batPositionPref == BatPositionPref.top))
        .toList()
      ..sort((a, b) => ((b.batFrontFoot + b.batBackFoot + b.batPowerplay) / 3)
          .compareTo((a.batFrontFoot + a.batBackFoot + a.batPowerplay) / 3));
    xi.addAll(openers.take(2));

    // 3 middle order
    final middle = eligible.where((p) => !xi.contains(p) && (p.role == PlayerRole.batsman))
        .toList()
      ..sort((a, b) => ((b.batAggression + b.batDeath + b.batPower) / 3)
          .compareTo((a.batAggression + a.batDeath + a.batPower) / 3));
    xi.addAll(middle.take(3));

    // 1 all-rounder
    final allrounders = eligible.where((p) => !xi.contains(p) && p.role == PlayerRole.allrounder)
        .toList()
      ..sort((a, b) => b.combinedCA.compareTo(a.combinedCA));
    if (allrounders.isNotEmpty) xi.add(allrounders.first);

    // Fill remaining with bowlers
    final bowlers = eligible.where((p) => !xi.contains(p) && p.canBowl)
        .toList()
      ..sort((a, b) => b.bowlingCA.compareTo(a.bowlingCA));
    while (xi.length < 11 && bowlers.isNotEmpty) {
      xi.add(bowlers.removeAt(0));
    }

    // Fallback: fill from remaining eligible
    final remaining = eligible.where((p) => !xi.contains(p)).toList();
    while (xi.length < 11 && remaining.isNotEmpty) {
      xi.add(remaining.removeAt(0));
    }

    // Check max 4 overseas
    int overseas = xi.where((p) => p.isOverseas).length;
    while (overseas > 4) {
      final worstOverseas = xi.where((p) => p.isOverseas).toList()
        ..sort((a, b) => a.overallCA.compareTo(b.overallCA));
      xi.remove(worstOverseas.first);
      overseas--;
      if (remaining.isNotEmpty) {
        final replacement = remaining.where((p) => !p.isOverseas).toList();
        if (replacement.isNotEmpty) xi.add(replacement.first);
      }
    }

    return xi.take(11).toList();
  }

  bool _isInjured(String playerId) => injuries.any((i) => i.playerId == playerId && i.gamesRemaining > 0);

  void _updateStandings(MatchFixture fixture, MatchResult result) {
    final homeStanding = standings.firstWhere((s) => s.teamId == fixture.homeTeamId);
    final awayStanding = standings.firstWhere((s) => s.teamId == fixture.awayTeamId);

    homeStanding.played++;
    awayStanding.played++;

    final battingFirst = fixture.battingFirstTeamId == fixture.homeTeamId;

    if (fixture.winnerId == fixture.homeTeamId) {
      homeStanding.won++;
      homeStanding.points += 2;
      awayStanding.lost++;
      homeStanding.recentForm.add('W');
      awayStanding.recentForm.add('L');
    } else if (fixture.winnerId == fixture.awayTeamId) {
      awayStanding.won++;
      awayStanding.points += 2;
      homeStanding.lost++;
      homeStanding.recentForm.add('L');
      awayStanding.recentForm.add('W');
    } else {
      homeStanding.tied++;
      awayStanding.tied++;
      homeStanding.points += 1;
      awayStanding.points += 1;
      homeStanding.recentForm.add('T');
      awayStanding.recentForm.add('T');
    }

    // Trim form to last 5
    if (homeStanding.recentForm.length > 5) homeStanding.recentForm.removeAt(0);
    if (awayStanding.recentForm.length > 5) awayStanding.recentForm.removeAt(0);

    // NRR
    if (battingFirst) {
      homeStanding.totalRunsScored += result.innings1.totalRuns;
      homeStanding.totalOversFaced += result.innings1.legalDeliveries / 6;
      homeStanding.totalRunsConceded += result.innings2.totalRuns;
      homeStanding.totalOversBowled += result.innings2.legalDeliveries / 6;

      awayStanding.totalRunsScored += result.innings2.totalRuns;
      awayStanding.totalOversFaced += result.innings2.legalDeliveries / 6;
      awayStanding.totalRunsConceded += result.innings1.totalRuns;
      awayStanding.totalOversBowled += result.innings1.legalDeliveries / 6;
    } else {
      awayStanding.totalRunsScored += result.innings1.totalRuns;
      awayStanding.totalOversFaced += result.innings1.legalDeliveries / 6;
      awayStanding.totalRunsConceded += result.innings2.totalRuns;
      awayStanding.totalOversBowled += result.innings2.legalDeliveries / 6;

      homeStanding.totalRunsScored += result.innings2.totalRuns;
      homeStanding.totalOversFaced += result.innings2.legalDeliveries / 6;
      homeStanding.totalRunsConceded += result.innings1.totalRuns;
      homeStanding.totalOversBowled += result.innings1.legalDeliveries / 6;
    }

    homeStanding.updateNRR();
    awayStanding.updateNRR();

    // Sort standings
    standings.sort((a, b) {
      if (a.points != b.points) return b.points.compareTo(a.points);
      return b.nrr.compareTo(a.nrr);
    });
  }

  void _updatePlayerStats(MatchResult result) {
    for (final stat in result.playerStats) {
      final ps = getSeasonStats(stat.playerId);
      ps.matches++;
      if (stat.ballsFaced > 0 || stat.howDismissed != DismissalType.dnb) {
        ps.inningsBatted++;
        ps.runs += stat.runsScored;
        ps.ballsFaced += stat.ballsFaced;
        ps.foursHit += stat.foursHit;
        ps.sixesHit += stat.sixesHit;
        if (stat.runsScored > ps.highest) ps.highest = stat.runsScored;
        if (stat.runsScored >= 50 && stat.runsScored < 100) ps.fifties++;
        if (stat.runsScored >= 100) ps.hundreds++;
        if (stat.howDismissed != DismissalType.notout && stat.howDismissed != DismissalType.dnb) {
          ps.timesOut++;
        }
      }
      if (stat.ballsBowled > 0) {
        ps.inningsBowled++;
        ps.wickets += stat.wicketsTaken;
        ps.runsConceded += stat.runsConceded;
        ps.ballsBowled += stat.ballsBowled;
      }
      ps.catches += stat.catchesTaken;
    }
  }

  void _updatePostMatchAttributes(MatchFixture fixture, MatchResult result) {
    final rng = Random();
    for (final stat in result.playerStats) {
      final player = getPlayer(stat.playerId);
      if (player == null) continue;

      // Form update
      double formChange = 0;
      if (stat.runsScored >= 50) formChange += 8;
      else if (stat.runsScored >= 30) formChange += 3;
      else if (stat.ballsFaced > 10 && stat.runsScored < 10) formChange -= 5;

      if (stat.wicketsTaken >= 3) formChange += 8;
      else if (stat.wicketsTaken >= 2) formChange += 3;

      player.form = (player.form + formChange).round().clamp(20, 95);

      // Fitness
      player.fitness = (player.fitness - rng.nextInt(3) - 1).clamp(30, 100);

      // Morale
      if (fixture.winnerId != null) {
        if (player.teamId == fixture.winnerId) {
          player.morale = (player.morale + 3).clamp(0, 100);
        } else {
          player.morale = (player.morale - 1).clamp(0, 100);
        }
      }

      if (stat.runsScored >= 50) player.morale = (player.morale + 5).clamp(0, 100);
      if (stat.wicketsTaken >= 3) player.morale = (player.morale + 5).clamp(0, 100);
    }
  }

  void _checkInjuries(List<Player> matchPlayers) {
    final rng = Random();
    for (final p in matchPlayers) {
      double baseRisk = 0.03;
      double fitnessMod = 1 - (p.fitness / 100);
      double prob = baseRisk * fitnessMod;
      if (p.canBowl) prob *= 1.3;

      if (rng.nextDouble() < prob) {
        final injTypes = InjuryType.values;
        final type = injTypes[rng.nextInt(injTypes.length)];
        final range = type.recoveryWeeksRange;
        final weeks = range[0] + rng.nextInt(range[1] - range[0] + 1);

        injuries.add(Injury(
          playerId: p.id,
          injuryType: type,
          gamesOut: weeks,
        ));

        p.fitness = 50 + rng.nextInt(20);

        notifications.add(GameNotification(
          teamId: p.teamId ?? userTeamId ?? '',
          type: NotificationType.injury,
          priority: NotificationPriority.urgent,
          title: 'Injury: ${p.shortName}',
          message: '${p.fullName} has suffered a ${type.displayName} injury and will miss $weeks matches.',
        ));
      }
    }
  }

  void _advanceMatchDay() {
    // Find next unplayed match
    final nextUnplayed = schedule.where((m) => m.status == MatchStatus.scheduled).toList();
    if (nextUnplayed.isEmpty) {
      // All league matches done — check if playoffs needed
      if (seasonPhase == SeasonPhase.league) {
        seasonPhase = SeasonPhase.playoffs;
        _generatePlayoffs();
      } else if (seasonPhase == SeasonPhase.playoffs) {
        final playoffRemaining = schedule.where((m) =>
            m.status == MatchStatus.scheduled && m.matchType != 'league').toList();
        if (playoffRemaining.isEmpty) {
          seasonPhase = SeasonPhase.postSeason;
        }
      }
    } else {
      currentMatchDay = nextUnplayed.map((m) => m.matchDay).reduce(min);
    }

    // Reduce injury games remaining
    for (final inj in injuries) {
      if (inj.gamesRemaining > 0) inj.gamesRemaining--;
    }
    injuries.removeWhere((i) => i.gamesRemaining <= 0);

    notifyListeners();
  }

  void simulateOtherMatches() {
    // Simulate all matches on current match day that don't involve user
    final dayMatches = schedule.where((m) =>
        m.matchDay == currentMatchDay &&
        m.status == MatchStatus.scheduled &&
        m.homeTeamId != userTeamId &&
        m.awayTeamId != userTeamId
    ).toList();

    for (final fixture in dayMatches) {
      simulateMatch(fixture);
    }
  }

  void skipToNextUserMatch() {
    // Simulate all matches until the next user match
    while (true) {
      final dayMatches = schedule.where((m) =>
          m.matchDay == currentMatchDay && m.status == MatchStatus.scheduled).toList();

      if (dayMatches.isEmpty) break;

      final userMatch = dayMatches.where((m) =>
          m.homeTeamId == userTeamId || m.awayTeamId == userTeamId).toList();

      if (userMatch.isNotEmpty) break;

      // Simulate all non-user matches
      for (final m in dayMatches) {
        simulateMatch(m);
      }
    }
  }

  void _generatePlayoffs() {
    final top4 = standings.take(4).toList();

    // Qualifier 1: 1st vs 2nd
    schedule.add(MatchFixture(
      seasonId: seasonId,
      homeTeamId: top4[0].teamId,
      awayTeamId: top4[1].teamId,
      matchDay: 100,
      matchNumber: 71,
      stadiumId: getTeam(top4[0].teamId)!.stadiumId,
      matchType: 'qualifier1',
    ));

    // Eliminator: 3rd vs 4th
    schedule.add(MatchFixture(
      seasonId: seasonId,
      homeTeamId: top4[2].teamId,
      awayTeamId: top4[3].teamId,
      matchDay: 101,
      matchNumber: 72,
      stadiumId: getTeam(top4[2].teamId)!.stadiumId,
      matchType: 'eliminator',
    ));

    notifications.add(GameNotification(
      teamId: userTeamId!,
      type: NotificationType.board,
      title: 'Playoffs Begin!',
      message: 'The top 4 teams have been decided. The playoffs are about to begin!',
    ));
  }

  void startLeaguePhase() {
    seasonPhase = SeasonPhase.league;
    notifyListeners();
  }

  // ========================
  // BOARD & MORALE
  // ========================

  void updateBoardConfidence(int change) {
    boardConfidence = (boardConfidence + change).clamp(0, 100);
    if (boardConfidence < 20) {
      notifications.add(GameNotification(
        teamId: userTeamId!,
        type: NotificationType.board,
        priority: NotificationPriority.urgent,
        title: 'Board Warning!',
        message: 'The board is extremely unhappy with your performance. Your position is under serious threat.',
      ));
    }
    notifyListeners();
  }

  // ========================
  // TRAINING
  // ========================

  void trainPlayer(String playerId, String attribute) {
    final player = getPlayer(playerId);
    if (player == null) return;

    final coach = staff.firstWhereOrNull((s) => s.teamId == player.teamId && s.role == StaffRole.headCoach);
    final coachQuality = (coach?.technicalCoaching ?? 50) / 60;
    final personalityFactor = player.personality / 60;

    double ageFactor;
    if (player.age < 21) ageFactor = 1.5;
    else if (player.age <= 25) ageFactor = 1.2;
    else if (player.age <= 30) ageFactor = 0.9;
    else ageFactor = 0.5;

    double improvement = 0.15 * coachQuality * personalityFactor * ageFactor * 1.5;

    if (player.overallCA >= player.potentialAbility) return; // At ceiling

    _applyTraining(player, attribute, improvement);
    notifyListeners();
  }

  void _applyTraining(Player player, String attr, double improvement) {
    switch (attr) {
      case 'bat_power': player.batPower = (player.batPower + improvement).round().clamp(1, 99); break;
      case 'bat_front_foot': player.batFrontFoot = (player.batFrontFoot + improvement).round().clamp(1, 99); break;
      case 'bat_aggression': player.batAggression = (player.batAggression + improvement).round().clamp(1, 99); break;
      case 'bowl_accuracy': player.bowlAccuracy = (player.bowlAccuracy + improvement).round().clamp(1, 99); break;
      case 'bowl_pace': player.bowlPace = (player.bowlPace + improvement).round().clamp(1, 99); break;
      case 'bowl_death': player.bowlDeath = (player.bowlDeath + improvement).round().clamp(1, 99); break;
      case 'field_catching': player.fieldCatching = (player.fieldCatching + improvement).round().clamp(1, 99); break;
      case 'fitness': player.fitness = (player.fitness + improvement).round().clamp(1, 100); break;
    }
    player.peakCa = max(player.peakCa, player.overallCA.round());
  }

  // ========================
  // SAVE / LOAD
  // ========================

  Future<void> saveGame(int slot) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/ncm26_save_$slot.json');
    final data = {
      'version': 1,
      'managerName': managerName,
      'difficulty': difficulty.index,
      'currentSeason': currentSeason,
      'currentMatchDay': currentMatchDay,
      'seasonPhase': seasonPhase.index,
      'boardConfidence': boardConfidence,
      'userTeamId': userTeamId,
      'seasonId': seasonId,
      'teams': teams.map((t) => t.toJson()).toList(),
      'players': players.map((p) => p.toJson()).toList(),
      'stadiums': stadiums.map((s) => s.toJson()).toList(),
      'contracts': contracts.map((c) => c.toJson()).toList(),
      'staff': staff.map((s) => s.toJson()).toList(),
      'schedule': schedule.map((m) => m.toJson()).toList(),
      'standings': standings.map((s) => s.toJson()).toList(),
      'notifications': notifications.take(50).map((n) => n.toJson()).toList(),
      'injuries': injuries.map((i) => i.toJson()).toList(),
      'seasonStats': seasonStats.map((k, v) => MapEntry(k, v.toJson())),
    };
    await file.writeAsString(jsonEncode(data));
  }

  Future<bool> loadGame(int slot) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/ncm26_save_$slot.json');
      if (!await file.exists()) return false;

      final data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;

      managerName = data['managerName'];
      difficulty = Difficulty.values[data['difficulty']];
      currentSeason = data['currentSeason'];
      currentMatchDay = data['currentMatchDay'];
      seasonPhase = SeasonPhase.values[data['seasonPhase']];
      boardConfidence = data['boardConfidence'];
      userTeamId = data['userTeamId'];
      seasonId = data['seasonId'];

      teams = (data['teams'] as List).map((e) => Team.fromJson(e)).toList();
      players = (data['players'] as List).map((e) => Player.fromJson(e)).toList();
      stadiums = (data['stadiums'] as List).map((e) => Stadium.fromJson(e)).toList();
      contracts = (data['contracts'] as List).map((e) => Contract.fromJson(e)).toList();
      staff = (data['staff'] as List).map((e) => Staff.fromJson(e)).toList();
      schedule = (data['schedule'] as List).map((e) => MatchFixture.fromJson(e)).toList();
      standings = (data['standings'] as List).map((e) => StandingsEntry.fromJson(e)).toList();
      notifications = (data['notifications'] as List).map((e) => GameNotification.fromJson(e)).toList();
      injuries = (data['injuries'] as List).map((e) => Injury.fromJson(e)).toList();
      seasonStats = (data['seasonStats'] as Map<String, dynamic>).map(
          (k, v) => MapEntry(k, PlayerSeasonStats.fromJson(v)));

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<int>> getAvailableSaves() async {
    final dir = await getApplicationDocumentsDirectory();
    final available = <int>[];
    for (int i = 1; i <= 3; i++) {
      if (await File('${dir.path}/ncm26_save_$i.json').exists()) {
        available.add(i);
      }
    }
    return available;
  }
}

extension _ListExt<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}
