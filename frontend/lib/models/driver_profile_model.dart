// ============================================================
// DRIVER PROFILE
//
// GET:
// /api/drivers/{driver_id}
// ============================================================

class DriverProfileModel {
  final DriverCareerStatsModel career;
  final List<DriverSeasonStatModel> seasons;

  const DriverProfileModel({
    required this.career,
    required this.seasons,
  });

  factory DriverProfileModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return DriverProfileModel(
      career: DriverCareerStatsModel.fromJson(
        json['career'] as Map<String, dynamic>? ?? const {},
      ),
      seasons: (json['seasons'] as List<dynamic>? ?? [])
          .map(
            (item) => DriverSeasonStatModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }

  int get totalSeasons => seasons.length;

  int get totalPoles => seasons.fold(
        0,
        (sum, season) => sum + season.poles,
      );
}

// ============================================================
// CAREER
// ============================================================

class DriverCareerStatsModel {
  final int starts;
  final int wins;
  final int podiums;
  final int fastestLaps;
  final int dnfs;
  final double racePointsRecorded;
  final int? bestChampionshipPosition;

  const DriverCareerStatsModel({
    required this.starts,
    required this.wins,
    required this.podiums,
    required this.fastestLaps,
    required this.dnfs,
    required this.racePointsRecorded,
    this.bestChampionshipPosition,
  });

  factory DriverCareerStatsModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return DriverCareerStatsModel(
      starts: _toInt(json['starts']),
      wins: _toInt(json['wins']),
      podiums: _toInt(json['podiums']),
      fastestLaps: _toInt(json['fastest_laps']),
      dnfs: _toInt(json['dnfs']),
      racePointsRecorded: _toDouble(
        json['race_points_recorded'],
      ),
      bestChampionshipPosition: _toNullableInt(
        json['best_championship_position'],
      ),
    );
  }
}

// ============================================================
// SEASON
// ============================================================

class DriverSeasonStatModel {
  final int? year;
  final String? constructorName;
  final int starts;
  final int wins;
  final int podiums;
  final int poles;
  final int fastestLaps;
  final int dnfs;
  final double points;
  final int? championshipPosition;

  const DriverSeasonStatModel({
    this.year,
    this.constructorName,
    required this.starts,
    required this.wins,
    required this.podiums,
    required this.poles,
    required this.fastestLaps,
    required this.dnfs,
    required this.points,
    this.championshipPosition,
  });

  factory DriverSeasonStatModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final season = json['season'] as Map<String, dynamic>?;
    final constructor = json['constructor'] as Map<String, dynamic>?;
    final stats = json['stats'] as Map<String, dynamic>? ?? const {};

    return DriverSeasonStatModel(
      year: _toNullableInt(season?['year']),
      constructorName: constructor?['name']?.toString(),
      starts: _toInt(stats['starts']),
      wins: _toInt(stats['wins']),
      podiums: _toInt(stats['podiums']),
      poles: _toInt(stats['poles']),
      fastestLaps: _toInt(stats['fastest_laps']),
      dnfs: _toInt(stats['dnfs']),
      points: _toDouble(stats['points']),
      championshipPosition: _toNullableInt(
        stats['championship_position'],
      ),
    );
  }
}

// ============================================================
// HELPERS
// ============================================================

int _toInt(dynamic value) {
  if (value == null) {
    return 0;
  }

  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(
        value.toString(),
      ) ??
      0;
}

int? _toNullableInt(dynamic value) {
  if (value == null) {
    return null;
  }

  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(
    value.toString(),
  );
}

double _toDouble(dynamic value) {
  if (value == null) {
    return 0;
  }

  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(
        value.toString(),
      ) ??
      0;
}
