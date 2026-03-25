import 'dart:math';
import '../models/enums.dart';
import '../models/player.dart';
import '../models/game_models.dart';

class TeamData {
  final String name;
  final String shortName;
  final String city;
  final String stadiumName;
  final int capacity;
  final int avgTicket;
  final PitchType pitchType;
  final String primaryColor;
  final String secondaryColor;
  final AIStyle aiStyle;
  final String logoEmoji;
  final int reputation;

  const TeamData({
    required this.name, required this.shortName, required this.city,
    required this.stadiumName, required this.capacity, required this.avgTicket,
    required this.pitchType, required this.primaryColor, required this.secondaryColor,
    required this.aiStyle, required this.logoEmoji, required this.reputation,
  });
}

const List<TeamData> initialTeams = [
  TeamData(name: 'Mumbai Blue Chargers', shortName: 'MBC', city: 'Mumbai', stadiumName: 'Wankhede Arena', capacity: 33000, avgTicket: 1200, pitchType: PitchType.flat, primaryColor: '#004BA0', secondaryColor: '#FFD54F', aiStyle: AIStyle.aggressive, logoEmoji: '⚡', reputation: 85),
  TeamData(name: 'Chennai Kings', shortName: 'CKS', city: 'Chennai', stadiumName: 'Chepauk Stadium', capacity: 38000, avgTicket: 900, pitchType: PitchType.spin, primaryColor: '#FFD600', secondaryColor: '#1B5E20', aiStyle: AIStyle.conservative, logoEmoji: '👑', reputation: 82),
  TeamData(name: 'Bangalore Royal Blasters', shortName: 'BRB', city: 'Bangalore', stadiumName: 'Chinnaswamy Ground', capacity: 40000, avgTicket: 1200, pitchType: PitchType.flat, primaryColor: '#B71C1C', secondaryColor: '#FFD700', aiStyle: AIStyle.aggressive, logoEmoji: '🔥', reputation: 78),
  TeamData(name: 'Kolkata Night Riders', shortName: 'KKR', city: 'Kolkata', stadiumName: 'Eden Gardens', capacity: 66000, avgTicket: 900, pitchType: PitchType.flat, primaryColor: '#4A148C', secondaryColor: '#FFD600', aiStyle: AIStyle.balanced, logoEmoji: '🌙', reputation: 75),
  TeamData(name: 'Delhi Daring Hawks', shortName: 'DHD', city: 'Delhi', stadiumName: 'Arun Jaitley Stadium', capacity: 41000, avgTicket: 1200, pitchType: PitchType.seam, primaryColor: '#FF6D00', secondaryColor: '#000000', aiStyle: AIStyle.balanced, logoEmoji: '🦅', reputation: 72),
  TeamData(name: 'Hyderabad Power Warriors', shortName: 'HPW', city: 'Hyderabad', stadiumName: 'Rajiv Gandhi Arena', capacity: 39000, avgTicket: 900, pitchType: PitchType.flat, primaryColor: '#FF6F00', secondaryColor: '#000000', aiStyle: AIStyle.aggressive, logoEmoji: '⚔️', reputation: 70),
  TeamData(name: 'Rajasthan Royal Jaguars', shortName: 'RRJ', city: 'Jaipur', stadiumName: 'Sawai Mansingh Ground', capacity: 30000, avgTicket: 650, pitchType: PitchType.spin, primaryColor: '#E91E63', secondaryColor: '#1565C0', aiStyle: AIStyle.balanced, logoEmoji: '🐆', reputation: 73),
  TeamData(name: 'Punjab City Titans', shortName: 'PCT', city: 'Mohali', stadiumName: 'PCA Stadium', capacity: 27000, avgTicket: 650, pitchType: PitchType.seam, primaryColor: '#D32F2F', secondaryColor: '#FFFFFF', aiStyle: AIStyle.aggressive, logoEmoji: '💪', reputation: 65),
  TeamData(name: 'Lucknow Lightning Strikers', shortName: 'LLS', city: 'Lucknow', stadiumName: 'BRSABV Ground', capacity: 50000, avgTicket: 650, pitchType: PitchType.flat, primaryColor: '#00BCD4', secondaryColor: '#1A237E', aiStyle: AIStyle.conservative, logoEmoji: '⚡', reputation: 68),
  TeamData(name: 'Gujarat Gladiator Kings', shortName: 'GGK', city: 'Ahmedabad', stadiumName: 'Narendra Modi Arena', capacity: 132000, avgTicket: 650, pitchType: PitchType.flat, primaryColor: '#2E7D32', secondaryColor: '#E65100', aiStyle: AIStyle.conservative, logoEmoji: '🗡️', reputation: 71),
];

// Fictional player names by nationality
const _indianFirstNames = ['Arjun', 'Vikram', 'Rohit', 'Karan', 'Aditya', 'Ravi', 'Suresh', 'Ankit', 'Deepak', 'Manish', 'Pradeep', 'Rahul', 'Sanjay', 'Amit', 'Vikas', 'Nitin', 'Gaurav', 'Mohit', 'Sachin', 'Naveen', 'Ashwin', 'Hardik', 'Shreyas', 'Ishan', 'Shubhman', 'Yashasvi', 'Devdutt', 'Rinku', 'Tilak', 'Sanju', 'Rajat', 'Ruturaj', 'Abhishek', 'Nitish', 'Dhruv', 'Prithvi', 'Sarfaraz', 'Jitesh', 'Rasikh', 'Mukesh'];
const _indianLastNames = ['Sharma', 'Singh', 'Kumar', 'Patel', 'Yadav', 'Chauhan', 'Verma', 'Nair', 'Reddy', 'Iyer', 'Mishra', 'Pandey', 'Thakur', 'Joshi', 'Pillai', 'Menon', 'Desai', 'Shah', 'Mehta', 'Rathore', 'Gill', 'Brar', 'Dhawan', 'Parag', 'Samson', 'Patidar', 'Gaikwad', 'Kishan', 'Varma', 'Khan'];
const _overseasFirstNames = ['Cameron', 'Mitchell', 'David', 'Pat', 'Josh', 'Travis', 'Marcus', 'Glenn', 'Ben', 'Liam', 'Quinton', 'Kagiso', 'Rashid', 'Trent', 'Kane', 'Devon', 'Shimron', 'Andre', 'Nicholas', 'Phil', 'Tim', 'Sam', 'Jason', 'Wanindu', 'Maheesh', 'Dasun', 'Angelo', 'Mustafizur', 'Lockie', 'Heinrich'];
const _overseasLastNames = ['Green', 'Starc', 'Warner', 'Cummins', 'Hazlewood', 'Head', 'Stoinis', 'Maxwell', 'Stokes', 'Livingstone', 'de Kock', 'Rabada', 'Khan', 'Boult', 'Williamson', 'Conway', 'Hetmyer', 'Russell', 'Pooran', 'Salt', 'Southee', 'Curran', 'Holder', 'Hasaranga', 'Theekshana', 'Shanaka', 'Mathews', 'Rahman', 'Ferguson', 'Klaasen'];

class DataGenerator {
  final Random _rng;

  DataGenerator([int? seed]) : _rng = Random(seed);

  List<Team> generateTeams() {
    return initialTeams.map((td) {
      return Team(
        teamName: td.name,
        shortName: td.shortName,
        homeCity: td.city,
        stadiumId: '',
        budget: 12000,
        reputation: td.reputation,
        primaryColor: td.primaryColor,
        secondaryColor: td.secondaryColor,
        aiStyle: td.aiStyle,
        logoEmoji: td.logoEmoji,
      );
    }).toList();
  }

  List<Stadium> generateStadiums(List<Team> teams) {
    final stadiums = <Stadium>[];
    for (int i = 0; i < teams.length; i++) {
      final td = initialTeams[i];
      final stadium = Stadium(
        name: td.stadiumName,
        city: td.city,
        capacity: td.capacity,
        avgTicketPrice: td.avgTicket,
        pitchType: td.pitchType,
      );
      teams[i].stadiumId = stadium.id;
      stadiums.add(stadium);
    }
    return stadiums;
  }

  /// Generate 15-18 players per team (150-180 total)
  List<Player> generateAllPlayers(List<Team> teams) {
    final allPlayers = <Player>[];

    for (final team in teams) {
      final players = _generateSquad(team);
      allPlayers.addAll(players);
    }

    // Add free agents
    for (int i = 0; i < 30; i++) {
      allPlayers.add(_generatePlayer(null, isOverseas: _rng.nextDouble() < 0.3));
    }

    return allPlayers;
  }

  List<Player> _generateSquad(Team team) {
    final players = <Player>[];

    // 2 openers (batsmen)
    for (int i = 0; i < 2; i++) {
      players.add(_generatePlayer(team.id, forcedRole: PlayerRole.batsman, forcedPos: BatPositionPref.opener,
          isOverseas: i == 0 && _rng.nextDouble() < 0.3));
    }

    // 3 middle order batsmen
    for (int i = 0; i < 3; i++) {
      players.add(_generatePlayer(team.id, forcedRole: PlayerRole.batsman, forcedPos: BatPositionPref.middle,
          isOverseas: i == 0 && _rng.nextDouble() < 0.3));
    }

    // 1 keeper
    players.add(_generatePlayer(team.id, forcedRole: PlayerRole.keeper, forcedPos: BatPositionPref.middle));

    // 2 all-rounders
    for (int i = 0; i < 2; i++) {
      players.add(_generatePlayer(team.id, forcedRole: PlayerRole.allrounder, forcedPos: BatPositionPref.lower,
          isOverseas: i == 0 && _rng.nextDouble() < 0.4));
    }

    // 3 pace bowlers
    for (int i = 0; i < 3; i++) {
      players.add(_generatePlayer(team.id, forcedRole: PlayerRole.bowler,
          forcedBowling: _rng.nextBool() ? BowlingStyle.fast : BowlingStyle.medium,
          isOverseas: i == 0 && _rng.nextDouble() < 0.3));
    }

    // 2 spinners
    for (int i = 0; i < 2; i++) {
      players.add(_generatePlayer(team.id, forcedRole: PlayerRole.bowler,
          forcedBowling: [BowlingStyle.offSpin, BowlingStyle.legSpin, BowlingStyle.slowLeft][_rng.nextInt(3)]));
    }

    // 2-3 bench players
    final benchCount = 2 + _rng.nextInt(2);
    for (int i = 0; i < benchCount; i++) {
      final role = [PlayerRole.batsman, PlayerRole.bowler, PlayerRole.allrounder][_rng.nextInt(3)];
      players.add(_generatePlayer(team.id, forcedRole: role, isOverseas: _rng.nextDouble() < 0.15));
    }

    return players;
  }

  Player _generatePlayer(String? teamId, {
    PlayerRole? forcedRole,
    BatPositionPref? forcedPos,
    BowlingStyle? forcedBowling,
    bool isOverseas = false,
  }) {
    final role = forcedRole ?? PlayerRole.values[_rng.nextInt(4)];
    final tier = _randomTier();
    final age = 18 + _rng.nextInt(20); // 18-37

    final firstName = isOverseas
        ? _overseasFirstNames[_rng.nextInt(_overseasFirstNames.length)]
        : _indianFirstNames[_rng.nextInt(_indianFirstNames.length)];
    final lastName = isOverseas
        ? _overseasLastNames[_rng.nextInt(_overseasLastNames.length)]
        : _indianLastNames[_rng.nextInt(_indianLastNames.length)];

    final player = Player(
      fullName: '$firstName $lastName',
      age: age,
      nationality: isOverseas ? _overseasNationality() : 'India',
      role: role,
      battingStyle: _rng.nextDouble() < 0.7 ? BattingStyle.right : BattingStyle.left,
      teamId: teamId,
      isOverseas: isOverseas,
    );

    // Generate attributes based on tier
    final mean = tier.mean;
    final std = tier.std;

    // Set primary attributes based on role
    switch (role) {
      case PlayerRole.batsman:
        player.batFrontFoot = _genAttr(mean, std);
        player.batBackFoot = _genAttr(mean, std);
        player.batAggression = _genAttr(mean, std);
        player.batPower = _genAttr(mean, std);
        player.batConcentration = _genAttr(mean, std);
        player.batVsSwing = _genSecondary(mean);
        player.batVsSeam = _genSecondary(mean);
        player.batVsSpin = _genSecondary(mean);
        player.batDeath = _genSecondary(mean);
        player.batPowerplay = _genSecondary(mean);
        player.batRunning = _genSecondary(mean);
        // Weak bowling
        player.bowlAccuracy = _genOpposing(10, 35);
        player.bowlPace = _genOpposing(10, 35);
        player.bowlingStyle = BowlingStyle.none;
        break;

      case PlayerRole.bowler:
        final bowling = forcedBowling ?? ((_rng.nextDouble() < 0.6)
            ? (_rng.nextBool() ? BowlingStyle.fast : BowlingStyle.medium)
            : [BowlingStyle.offSpin, BowlingStyle.legSpin][_rng.nextInt(2)]);
        player.bowlingStyle = bowling;

        if (bowling.isPace) {
          player.bowlPace = _genAttr(mean, std);
          player.bowlAccuracy = _genAttr(mean, std);
          player.bowlSwing = _genSecondary(mean);
          player.bowlSeam = _genSecondary(mean);
          player.bowlSlowerBall = _genSecondary(mean);
          player.bowlBouncer = _genSecondary(mean);
          player.bowlYorker = _genSecondary(mean);
          player.bowlDeath = _genSecondary(mean);
          player.bowlNewBall = _genSecondary(mean);
          player.bowlVariation = _genSecondary(mean);
        } else {
          player.bowlOffSpin = bowling == BowlingStyle.offSpin ? _genAttr(mean, std) : _rng.nextInt(30) + 10;
          player.bowlLegSpin = bowling == BowlingStyle.legSpin ? _genAttr(mean, std) : _rng.nextInt(30) + 10;
          player.bowlGoogly = _genSecondary(mean);
          player.bowlDoosra = _genSecondary(mean);
          player.bowlArmBall = _genSecondary(mean);
          player.bowlFlight = _genSecondary(mean);
          player.bowlSpinAccuracy = _genAttr(mean, std);
          player.bowlMiddleOvers = _genAttr(mean, std);
        }
        // Weak batting
        player.batFrontFoot = _genOpposing(15, 45);
        player.batBackFoot = _genOpposing(15, 45);
        player.batAggression = _genOpposing(20, 50);
        player.batPower = _genOpposing(15, 40);
        break;

      case PlayerRole.allrounder:
        final bowling = forcedBowling ?? ((_rng.nextDouble() < 0.6)
            ? BowlingStyle.medium : BowlingStyle.offSpin);
        player.bowlingStyle = bowling;

        // Decent batting
        player.batFrontFoot = _genAttr(mean - 5, std);
        player.batBackFoot = _genAttr(mean - 5, std);
        player.batAggression = _genAttr(mean, std);
        player.batPower = _genAttr(mean - 5, std);
        player.batConcentration = _genSecondary(mean);

        // Decent bowling
        player.bowlAccuracy = _genAttr(mean - 5, std);
        if (bowling.isPace) {
          player.bowlPace = _genAttr(mean - 5, std);
          player.bowlDeath = _genSecondary(mean);
        } else {
          player.bowlSpinAccuracy = _genAttr(mean - 5, std);
          player.bowlMiddleOvers = _genAttr(mean - 5, std);
          if (bowling == BowlingStyle.offSpin) player.bowlOffSpin = _genAttr(mean - 5, std);
          if (bowling == BowlingStyle.legSpin) player.bowlLegSpin = _genAttr(mean - 5, std);
        }
        break;

      case PlayerRole.keeper:
        player.keepStumping = _genAttr(mean, std);
        player.fieldCatching = _genAttr(mean, std);
        player.batFrontFoot = _genAttr(mean - 5, std);
        player.batBackFoot = _genAttr(mean - 5, std);
        player.batAggression = _genSecondary(mean);
        player.batPower = _genSecondary(mean);
        player.bowlingStyle = BowlingStyle.none;
        player.bowlAccuracy = _genOpposing(10, 25);
        break;
    }

    // Position pref
    player.batPositionPref = forcedPos ?? _defaultPosition(role);

    // Fielding
    player.fieldCatching = max(player.fieldCatching, _genSecondary(mean));
    player.fieldSlipCatching = _genSecondary(mean - 10);
    player.fieldGround = _genSecondary(mean);
    player.fieldThrowing = _genSecondary(mean);
    player.fieldAgility = _genSecondary(mean);

    // Mental
    player.experience = (age - 18) * 4 + _rng.nextInt(10);
    player.experience = player.experience.clamp(5, 95);
    player.form = 55 + _rng.nextInt(20);
    player.fitness = 80 + _rng.nextInt(15);
    player.pressureHandling = 35 + _rng.nextInt(30);
    player.personality = 30 + _rng.nextInt(50);
    player.determination = 30 + _rng.nextInt(50);
    player.morale = 60 + _rng.nextInt(10);

    // PA
    if (age < 21) {
      player.potentialAbility = (player.overallCA + 20 + _rng.nextInt(25)).round().clamp(40, 99);
    } else if (age <= 25) {
      player.potentialAbility = (player.overallCA + 5 + _rng.nextInt(15)).round().clamp(40, 99);
    } else {
      player.potentialAbility = (player.overallCA + _rng.nextInt(8)).round().clamp(40, 99);
    }
    player.peakCa = player.overallCA.round();

    // Market value
    player.marketValue = (_calcMarketValue(player) * 100000).round();

    return player;
  }

  PlayerTier _randomTier() {
    final r = _rng.nextDouble();
    if (r < 0.50) return PlayerTier.average;
    if (r < 0.80) return PlayerTier.good;
    if (r < 0.95) return PlayerTier.veryGood;
    return PlayerTier.elite;
  }

  int _genAttr(int mean, int std) {
    final val = mean + (_rng.nextGaussian() * std).round();
    return val.clamp(20, 99);
  }

  int _genSecondary(int primaryMean) {
    final val = (primaryMean * (0.65 + _rng.nextDouble() * 0.30)).round();
    return val.clamp(15, 95);
  }

  int _genOpposing(int lo, int hi) {
    return lo + _rng.nextInt(hi - lo + 1);
  }

  BatPositionPref _defaultPosition(PlayerRole role) {
    switch (role) {
      case PlayerRole.batsman: return [BatPositionPref.opener, BatPositionPref.top, BatPositionPref.middle][_rng.nextInt(3)];
      case PlayerRole.keeper: return BatPositionPref.middle;
      case PlayerRole.allrounder: return BatPositionPref.lower;
      case PlayerRole.bowler: return BatPositionPref.tail;
    }
  }

  String _overseasNationality() {
    const nations = ['Australia', 'England', 'South Africa', 'New Zealand', 'West Indies', 'Sri Lanka', 'Afghanistan', 'Bangladesh'];
    return nations[_rng.nextInt(nations.length)];
  }

  double _calcMarketValue(Player player) {
    double base = player.overallCA * 2;
    if (player.age < 25) base *= 1.3;
    if (player.age > 33) base *= 0.6;
    return base;
  }

  List<Staff> generateStaff(List<Team> teams) {
    final staff = <Staff>[];
    for (final team in teams) {
      staff.add(_genStaff(team.id, StaffRole.headCoach, 'Head Coach'));
      staff.add(_genStaff(team.id, StaffRole.battingCoach, 'Batting Coach'));
      staff.add(_genStaff(team.id, StaffRole.bowlingCoach, 'Bowling Coach'));
      staff.add(_genStaff(team.id, StaffRole.fieldingCoach, 'Fielding Coach'));
      staff.add(_genStaff(team.id, StaffRole.physio, 'Physio'));
      staff.add(_genStaff(team.id, StaffRole.analyst, 'Analyst'));
    }
    return staff;
  }

  Staff _genStaff(String teamId, StaffRole role, String suffix) {
    const fNames = ['Anil', 'Venkatesh', 'Rajesh', 'Mike', 'Stephen', 'David', 'James', 'Tom', 'Andrew', 'Gary'];
    const lNames = ['Kumble', 'Prasad', 'Srinath', 'Hussey', 'Fleming', 'Houghton', 'Kirsten', 'Moody', 'McDonald', 'Richards'];
    return Staff(
      name: '${fNames[_rng.nextInt(fNames.length)]} ${lNames[_rng.nextInt(lNames.length)]}',
      teamId: teamId,
      role: role,
      technicalCoaching: 40 + _rng.nextInt(40),
      manManagement: 40 + _rng.nextInt(40),
      tacticalKnowledge: 40 + _rng.nextInt(40),
      motivation: 40 + _rng.nextInt(40),
      wage: 5 + _rng.nextInt(15),
    );
  }

  List<Contract> generateContracts(List<Player> players, int season) {
    return players.where((p) => p.teamId != null).map((p) => Contract(
      playerId: p.id,
      teamId: p.teamId!,
      startSeason: season,
      endSeason: season + 1 + _rng.nextInt(2),
      baseSalary: (p.marketValue / 100000 * 0.15).round().clamp(5, 500),
    )).toList();
  }

  /// Generate 70-match league schedule
  List<MatchFixture> generateSchedule(List<Team> teams, String seasonId) {
    final fixtures = <MatchFixture>[];
    final n = teams.length; // 10
    final teamIds = teams.map((t) => t.id).toList();

    // Round-robin: 9 rounds, 5 matches each = 45 fixtures
    // Then reverse home/away for 45 more = 90
    // Remove 20 to get 70
    final allFixtures = <List<String>>[];

    // Generate round-robin
    final rotatingTeams = List<String>.from(teamIds.sublist(1));
    for (int round = 0; round < n - 1; round++) {
      final roundFixtures = <List<String>>[];
      roundFixtures.add([teamIds[0], rotatingTeams[0]]);
      for (int i = 1; i < n ~/ 2; i++) {
        roundFixtures.add([rotatingTeams[i], rotatingTeams[n - 2 - i]]);
      }
      allFixtures.addAll(roundFixtures);
      // Rotate
      rotatingTeams.insert(0, rotatingTeams.removeLast());
    }

    // Add reverse fixtures
    final reverseFixtures = allFixtures.map((f) => [f[1], f[0]]).toList();
    final allGames = [...allFixtures, ...reverseFixtures]; // 90

    // Shuffle and take 70
    allGames.shuffle(_rng);

    // Ensure each team plays exactly 14 matches (7 home, 7 away)
    final teamHomeCounts = <String, int>{};
    final teamAwayCounts = <String, int>{};
    for (final id in teamIds) {
      teamHomeCounts[id] = 0;
      teamAwayCounts[id] = 0;
    }

    final selected = <List<String>>[];
    for (final game in allGames) {
      if (selected.length >= 70) break;
      final home = game[0];
      final away = game[1];
      if ((teamHomeCounts[home] ?? 0) < 7 && (teamAwayCounts[away] ?? 0) < 7) {
        final totalHome = (teamHomeCounts[home] ?? 0) + (teamAwayCounts[home] ?? 0);
        final totalAway = (teamHomeCounts[away] ?? 0) + (teamAwayCounts[away] ?? 0);
        if (totalHome < 14 && totalAway < 14) {
          selected.add(game);
          teamHomeCounts[home] = (teamHomeCounts[home] ?? 0) + 1;
          teamAwayCounts[away] = (teamAwayCounts[away] ?? 0) + 1;
        }
      }
    }

    // If we didn't get exactly 70, fill remaining
    while (selected.length < 70) {
      final game = allGames[_rng.nextInt(allGames.length)];
      final home = game[0];
      final away = game[1];
      final totalHome = (teamHomeCounts[home] ?? 0) + (teamAwayCounts[home] ?? 0);
      final totalAway = (teamHomeCounts[away] ?? 0) + (teamAwayCounts[away] ?? 0);
      if (totalHome < 14 && totalAway < 14) {
        selected.add(game);
        teamHomeCounts[home] = (teamHomeCounts[home] ?? 0) + 1;
        teamAwayCounts[away] = (teamAwayCounts[away] ?? 0) + 1;
      }
    }

    // Create fixtures with match days
    for (int i = 0; i < selected.length; i++) {
      final game = selected[i];
      final homeTeam = teams.firstWhere((t) => t.id == game[0]);

      fixtures.add(MatchFixture(
        seasonId: seasonId,
        homeTeamId: game[0],
        awayTeamId: game[1],
        matchDay: (i ~/ 3) + 1, // ~3 matches per day
        matchNumber: i + 1,
        stadiumId: homeTeam.stadiumId,
        pitchType: _randomPitch(),
        weather: _randomWeather(),
      ));
    }

    return fixtures;
  }

  PitchType _randomPitch() {
    final r = _rng.nextDouble();
    if (r < 0.45) return PitchType.flat;
    if (r < 0.70) return PitchType.seam;
    if (r < 0.90) return PitchType.spin;
    return PitchType.paceFriendly;
  }

  Weather _randomWeather() {
    final r = _rng.nextDouble();
    if (r < 0.55) return Weather.clear;
    if (r < 0.75) return Weather.hot;
    if (r < 0.85) return Weather.humid;
    if (r < 0.95) return Weather.overcast;
    return Weather.rain;
  }
}

extension PlayerTierExt on PlayerTier {
  int get mean {
    switch (this) {
      case PlayerTier.average: return 58;
      case PlayerTier.good: return 72;
      case PlayerTier.veryGood: return 82;
      case PlayerTier.elite: return 91;
    }
  }
  int get std {
    switch (this) {
      case PlayerTier.average: return 8;
      case PlayerTier.good: return 6;
      case PlayerTier.veryGood: return 5;
      case PlayerTier.elite: return 4;
    }
  }
}

extension on Random {
  double nextGaussian() {
    // Box-Muller transform
    double u1 = nextDouble();
    double u2 = nextDouble();
    while (u1 == 0) u1 = nextDouble();
    return sqrt(-2 * log(u1)) * cos(2 * pi * u2);
  }
}
