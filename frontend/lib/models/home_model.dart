class HomeModel {
  final SeasonModel season;
  final RaceModel? nextRace;
  final RaceModel? lastRace;
  final DriverLeaderModel? driverLeader;
  final ConstructorLeaderModel? constructorLeader;
  final List<DriverStandingModel> driverStandings;
  final List<ConstructorStandingModel> constructorStandings;

  const HomeModel({
    required this.season,
    this.nextRace,
    this.lastRace,
    this.driverLeader,
    this.constructorLeader,
    required this.driverStandings,
    required this.constructorStandings,
  });

  factory HomeModel.fromJson(Map<String, dynamic> json) {
    return HomeModel(
      season: SeasonModel.fromJson(
        json['season'] as Map<String, dynamic>,
      ),
      nextRace: json['next_race'] != null
          ? RaceModel.fromJson(
              json['next_race'] as Map<String, dynamic>,
            )
          : null,
      lastRace: json['last_race'] != null
          ? RaceModel.fromJson(
              json['last_race'] as Map<String, dynamic>,
            )
          : null,
      driverLeader: json['driver_leader'] != null
          ? DriverLeaderModel.fromJson(
              json['driver_leader'] as Map<String, dynamic>,
            )
          : null,
      constructorLeader: json['constructor_leader'] != null
          ? ConstructorLeaderModel.fromJson(
              json['constructor_leader'] as Map<String, dynamic>,
            )
          : null,

      driverStandings:
          (json['driver_standings'] as List<dynamic>? ?? [])
              .map(
                (item) => DriverStandingModel.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList(),

      constructorStandings:
          (json['constructor_standings'] as List<dynamic>? ?? [])
              .map(
                (item) => ConstructorStandingModel.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList(),
    );
  }
}


// =========================================================
// SEASON
// =========================================================

class SeasonModel {
  final String id;
  final int year;
  final bool isCurrent;
  final bool isCompleted;

  const SeasonModel({
    required this.id,
    required this.year,
    required this.isCurrent,
    required this.isCompleted,
  });

  factory SeasonModel.fromJson(Map<String, dynamic> json) {
    return SeasonModel(
      id: json['id'] as String,
      year: (json['year'] as num).toInt(),
      isCurrent: json['is_current'] as bool? ?? false,
      isCompleted: json['is_completed'] as bool? ?? false,
    );
  }
}


// =========================================================
// RACE
// =========================================================

class RaceModel {
  final String id;
  final int round;
  final String name;
  final String raceDate;
  final String? raceTime;
  final String status;
  final String circuitId;
  final CircuitModel? circuit;
  final RaceWinnerModel? winner;

  const RaceModel({
    required this.id,
    required this.round,
    required this.name,
    required this.raceDate,
    this.raceTime,
    required this.status,
    required this.circuitId,
    this.circuit,
    this.winner,
  });

  factory RaceModel.fromJson(Map<String, dynamic> json) {
    return RaceModel(
      id: json['id'] as String,
      round: (json['round'] as num).toInt(),
      name: json['name'] as String,
      raceDate: json['race_date'] as String,
      raceTime: json['race_time'] as String?,
      status: json['status'] as String,
      circuitId: json['circuit_id'] as String,
      circuit: json['circuit'] != null
          ? CircuitModel.fromJson(
              json['circuit'] as Map<String, dynamic>,
            )
          : null,
      winner: json['winner'] != null
          ? RaceWinnerModel.fromJson(
              json['winner'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}


// =========================================================
// CIRCUIT
// =========================================================

class CircuitModel {
  final String id;
  final String name;
  final String? locality;
  final String? country;

  const CircuitModel({
    required this.id,
    required this.name,
    this.locality,
    this.country,
  });

  factory CircuitModel.fromJson(Map<String, dynamic> json) {
    return CircuitModel(
      id: json['id'] as String,
      name: json['name'] as String,
      locality: json['locality'] as String?,
      country: json['country'] as String?,
    );
  }
}


// =========================================================
// DRIVER
// =========================================================

class DriverSummaryModel {
  final String id;
  final String fullName;
  final String? code;
  final int? permanentNumber;
  final String? nationality;

  const DriverSummaryModel({
    required this.id,
    required this.fullName,
    this.code,
    this.permanentNumber,
    this.nationality,
  });

  factory DriverSummaryModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return DriverSummaryModel(
      id: json['id'] as String,
      fullName: json['full_name'] as String,
      code: json['code'] as String?,
      permanentNumber:
          (json['permanent_number'] as num?)?.toInt(),
      nationality: json['nationality'] as String?,
    );
  }
}


// =========================================================
// CONSTRUCTOR
// =========================================================

class ConstructorSummaryModel {
  final String id;
  final String name;
  final String? nationality;

  const ConstructorSummaryModel({
    required this.id,
    required this.name,
    this.nationality,
  });

  factory ConstructorSummaryModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ConstructorSummaryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      nationality: json['nationality'] as String?,
    );
  }
}


// =========================================================
// RACE WINNER
// =========================================================

class RaceWinnerModel {
  final DriverSummaryModel? driver;
  final ConstructorSummaryModel? constructor;

  const RaceWinnerModel({
    this.driver,
    this.constructor,
  });

  factory RaceWinnerModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return RaceWinnerModel(
      driver: json['driver'] != null
          ? DriverSummaryModel.fromJson(
              json['driver'] as Map<String, dynamic>,
            )
          : null,
      constructor: json['constructor'] != null
          ? ConstructorSummaryModel.fromJson(
              json['constructor'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}


// =========================================================
// DRIVER LEADER
// =========================================================

class DriverLeaderModel {
  final int position;
  final double points;
  final DriverSummaryModel driver;
  final ConstructorSummaryModel? constructor;

  const DriverLeaderModel({
    required this.position,
    required this.points,
    required this.driver,
    this.constructor,
  });

  factory DriverLeaderModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return DriverLeaderModel(
      position: (json['position'] as num).toInt(),
      points: (json['points'] as num).toDouble(),
      driver: DriverSummaryModel.fromJson(
        json['driver'] as Map<String, dynamic>,
      ),
      constructor: json['constructor'] != null
          ? ConstructorSummaryModel.fromJson(
              json['constructor'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}


// =========================================================
// CONSTRUCTOR LEADER
// =========================================================

class ConstructorLeaderModel {
  final int position;
  final double points;
  final ConstructorSummaryModel constructor;

  const ConstructorLeaderModel({
    required this.position,
    required this.points,
    required this.constructor,
  });

  factory ConstructorLeaderModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ConstructorLeaderModel(
      position: (json['position'] as num).toInt(),
      points: (json['points'] as num).toDouble(),
      constructor: ConstructorSummaryModel.fromJson(
        json['constructor'] as Map<String, dynamic>,
      ),
    );
  }
}

class DriverStandingModel {
  final int position;
  final double points;
  final DriverSummaryModel driver;
  final ConstructorSummaryModel? constructor;

  const DriverStandingModel({
    required this.position,
    required this.points,
    required this.driver,
    this.constructor,
  });

  factory DriverStandingModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return DriverStandingModel(
      position: (json['position'] as num).toInt(),
      points: (json['points'] as num).toDouble(),
      driver: DriverSummaryModel.fromJson(
        json['driver'] as Map<String, dynamic>,
      ),
      constructor: json['constructor'] != null
          ? ConstructorSummaryModel.fromJson(
              json['constructor']
                  as Map<String, dynamic>,
            )
          : null,
    );
  }
}


class ConstructorStandingModel {
  final int position;
  final double points;
  final ConstructorSummaryModel constructor;

  const ConstructorStandingModel({
    required this.position,
    required this.points,
    required this.constructor,
  });

  factory ConstructorStandingModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ConstructorStandingModel(
      position: (json['position'] as num).toInt(),
      points: (json['points'] as num).toDouble(),
      constructor: ConstructorSummaryModel.fromJson(
        json['constructor'] as Map<String, dynamic>,
      ),
    );
  }
}