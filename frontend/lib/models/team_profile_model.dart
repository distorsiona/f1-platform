class TeamProfileModel {
  final TeamProfileConstructorModel constructor;
  final TeamProfileSeasonModel season;
  final TeamStandingModel standing;
  final List<TeamDriverModel> drivers;
  final TeamLegacyModel legacy;
  final TeamTechnicalModel technical;

  const TeamProfileModel({
    required this.constructor,
    required this.season,
    required this.standing,
    required this.drivers,
    required this.legacy,
    required this.technical,
  });

  factory TeamProfileModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return TeamProfileModel(
      constructor:
          TeamProfileConstructorModel.fromJson(
        json['constructor'] as Map<String, dynamic>,
      ),
      season:
          TeamProfileSeasonModel.fromJson(
        json['season'] as Map<String, dynamic>,
      ),
      standing:
          TeamStandingModel.fromJson(
        json['standing'] as Map<String, dynamic>,
      ),
      drivers: (json['drivers'] as List<dynamic>? ?? [])
          .map(
            (item) => TeamDriverModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
      legacy:
          TeamLegacyModel.fromJson(
        json['legacy'] as Map<String, dynamic>,
      ),
      technical:
          TeamTechnicalModel.fromJson(
        json['technical'] as Map<String, dynamic>,
      ),
    );
  }
}

// ============================================================
// CONSTRUCTOR
// ============================================================

class TeamProfileConstructorModel {
  final String id;
  final String? jolpicaId;
  final String name;
  final String? shortName;
  final String? nationality;
  final String? countryCode;
  final String? url;
  final bool? isActive;

  const TeamProfileConstructorModel({
    required this.id,
    required this.name,
    this.jolpicaId,
    this.shortName,
    this.nationality,
    this.countryCode,
    this.url,
    this.isActive,
  });

  factory TeamProfileConstructorModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return TeamProfileConstructorModel(
      id: json['id']?.toString() ?? '',
      jolpicaId: json['jolpica_id']?.toString(),
      name: json['name']?.toString() ?? '',
      shortName: json['short_name']?.toString(),
      nationality: json['nationality']?.toString(),
      countryCode: json['country_code']?.toString(),
      url: json['url']?.toString(),
      isActive: json['is_active'] as bool?,
    );
  }
}

// ============================================================
// SEASON
// ============================================================

class TeamProfileSeasonModel {
  final String id;
  final int year;
  final bool isCurrent;
  final bool isCompleted;

  const TeamProfileSeasonModel({
    required this.id,
    required this.year,
    required this.isCurrent,
    required this.isCompleted,
  });

  factory TeamProfileSeasonModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return TeamProfileSeasonModel(
      id: json['id']?.toString() ?? '',
      year: _toInt(json['year']),
      isCurrent: json['is_current'] == true,
      isCompleted: json['is_completed'] == true,
    );
  }
}

// ============================================================
// STANDING DEL CONSTRUCTOR
// ============================================================

class TeamStandingModel {
  final int? position;
  final double points;
  final int starts;
  final int wins;
  final int podiums;
  final int fastestLaps;
  final int dnfs;

  const TeamStandingModel({
    required this.position,
    required this.points,
    required this.starts,
    required this.wins,
    required this.podiums,
    required this.fastestLaps,
    required this.dnfs,
  });

  factory TeamStandingModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return TeamStandingModel(
      position: _toNullableInt(
        json['position'],
      ),
      points: _toDouble(
        json['points'],
      ),
      starts: _toInt(
        json['starts'],
      ),
      wins: _toInt(
        json['wins'],
      ),
      podiums: _toInt(
        json['podiums'],
      ),
      fastestLaps: _toInt(
        json['fastest_laps'],
      ),
      dnfs: _toInt(
        json['dnfs'],
      ),
    );
  }
}

// ============================================================
// DRIVER
// ============================================================

class TeamDriverModel {
  final String id;
  final String fullName;
  final String? code;
  final int? permanentNumber;
  final String? nationality;
  final int? position;
  final double points;

  const TeamDriverModel({
    required this.id,
    required this.fullName,
    required this.points,
    this.code,
    this.permanentNumber,
    this.nationality,
    this.position,
  });

  factory TeamDriverModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return TeamDriverModel(
      id: json['id']?.toString() ?? '',
      fullName:
          json['full_name']?.toString() ?? '',
      code: json['code']?.toString(),
      permanentNumber: _toNullableInt(
        json['permanent_number'],
      ),
      nationality:
          json['nationality']?.toString(),
      position: _toNullableInt(
        json['position'],
      ),
      points: _toDouble(
        json['points'],
      ),
    );
  }
}

// ============================================================
// LEGACY
// ============================================================

class TeamLegacyModel {
  final int constructorTitles;
  final int driverTitles;
  final int grandPrixWins;
  final int podiums;

  const TeamLegacyModel({
    required this.constructorTitles,
    required this.driverTitles,
    required this.grandPrixWins,
    required this.podiums,
  });

  factory TeamLegacyModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return TeamLegacyModel(
      constructorTitles: _toInt(
        json['constructor_titles'],
      ),
      driverTitles: _toInt(
        json['driver_titles'],
      ),
      grandPrixWins: _toInt(
        json['grand_prix_wins'],
      ),
      podiums: _toInt(
        json['podiums'],
      ),
    );
  }
}

// ============================================================
// TECHNICAL
// ============================================================

class TeamTechnicalModel {
  final String? powerUnit;
  final String? chassis;
  final String? weight;
  final String? tyres;
  final String? topSpeed;

  const TeamTechnicalModel({
    this.powerUnit,
    this.chassis,
    this.weight,
    this.tyres,
    this.topSpeed,
  });

  factory TeamTechnicalModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return TeamTechnicalModel(
      powerUnit:
          _nullableString(json['power_unit']),
      chassis:
          _nullableString(json['chassis']),
      weight:
          _nullableString(json['weight']),
      tyres:
          _nullableString(json['tyres']),
      topSpeed:
          _nullableString(json['top_speed']),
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

String? _nullableString(dynamic value) {
  if (value == null) {
    return null;
  }

  final text = value.toString().trim();

  if (text.isEmpty) {
    return null;
  }

  return text;
}