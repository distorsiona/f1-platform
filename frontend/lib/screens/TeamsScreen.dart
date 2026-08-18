import 'package:flutter/material.dart';

import '../models/home_model.dart';
import '../services/api_service.dart';
import '../widgets/app_layout.dart';
import '../widgets/app_sidebar.dart';

import './TeamProfileScreen.dart';

class TeamsScreen extends StatefulWidget {
  const TeamsScreen({
    super.key,
  });

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  // ==========================================================================
  // COLORS
  // ==========================================================================

  static const Color background = Color(0xFFF3F3F3);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF1A1C1C);
  static const Color grey = Color(0xFF646464);
  static const Color lightBorder = Color(0xFFE2E2E2);

  static const Color mercedes = Color(0xFF00A194);
  static const Color ferrari = Color(0xFFE10600);
  static const Color mclaren = Color(0xFFFF7A14);
  static const Color redBull = Color(0xFF3671C6);
  static const Color astonMartin = Color(0xFF006F62);
  static const Color williams = Color(0xFF005AFF);
  static const Color alpine = Color(0xFFFF87BC);
  static const Color haas = Color(0xFFB6BABD);
  static const Color racingBulls = Color(0xFF1634CB);
  static const Color audi = Color(0xFF8B1D27);
  static const Color cadillac = Color(0xFF777777);

  // ==========================================================================
  // STATE
  // ==========================================================================

  HomeModel? home;

  bool loading = true;

  String? error;

  // Stats extraídas del profile de cada constructor.
  //
  // KEY = constructor.id
  final Map<String, _TeamExtraStats> _extraStats = {};

  // ==========================================================================
  // INIT
  // ==========================================================================

  @override
  void initState() {
    super.initState();

    _load();
  }

  // ==========================================================================
  // API
  // ==========================================================================

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
      _extraStats.clear();
    });

    try {
      // ----------------------------------------------------------------------
      // 1. HOME
      //
      // Nos entrega:
      // - temporada
      // - constructor standings
      // - driver standings
      // ----------------------------------------------------------------------

      final result = await ApiService.getHome();

      if (!mounted) {
        return;
      }

      setState(() {
        home = result;
      });

      // ----------------------------------------------------------------------
      // 2. PROFILE POR CONSTRUCTOR
      //
      // El endpoint profile entrega wins y podiums de la temporada.
      //
      // Si algún profile falla, NO dejamos caer toda la pantalla.
      // Esa tarjeta simplemente mostrará 0.
      // ----------------------------------------------------------------------

      await Future.wait(
        result.constructorStandings.map(
          (standing) async {
            try {
              final dynamic profile =
                  await ApiService.getTeamProfile(
                constructorId:
                    standing.constructor.id,
                year:
                    result.season.year,
              );

              final stats =
                  _statsFromProfile(
                profile,
              );

              _extraStats[
                  standing.constructor.id] =
                  stats;
            } catch (e) {
              debugPrint(
                'No se pudieron cargar stats de '
                '${standing.constructor.name}: $e',
              );

              _extraStats[
                      standing.constructor.id] =
                  const _TeamExtraStats(
                podiums: 0,
                wins: 0,
              );
            }
          },
        ),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        loading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  // ==========================================================================
  // EXTRAER WINS / PODIUMS
  //
  // Se usa dynamic deliberadamente para no romper TeamsScreen si tu
  // TeamProfileModel todavía está cambiando.
  //
  // Tu backend devuelve:
  //
  // standing:
  // {
  //   wins,
  //   podiums,
  //   points,
  //   championship_position,
  //   ...
  // }
  // ==========================================================================

  _TeamExtraStats _statsFromProfile(
    dynamic profile,
  ) {
    try {
      final dynamic standing =
          profile.standing;

      final int wins =
          _dynamicToInt(
        standing.wins,
      );

      final int podiums =
          _dynamicToInt(
        standing.podiums,
      );

      return _TeamExtraStats(
        wins: wins,
        podiums: podiums,
      );
    } catch (_) {
      return const _TeamExtraStats(
        wins: 0,
        podiums: 0,
      );
    }
  }

  int _dynamicToInt(
    dynamic value,
  ) {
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

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      activeSection:
          AppSection.teams,
      title:
          'RACING ANALYTICS',
      child: ColoredBox(
        color:
            background,
        child:
            _buildBody(),
      ),
    );
  }

  // ==========================================================================
  // BODY
  // ==========================================================================

  Widget _buildBody() {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(
          color: ferrari,
        ),
      );
    }

    if (error != null) {
      return _buildError();
    }

    final data = home;

    if (data == null ||
        data.constructorStandings.isEmpty) {
      return const Center(
        child: Text(
          'Teams no disponibles.',
        ),
      );
    }

    return LayoutBuilder(
      builder: (
        context,
        constraints,
      ) {
        final double width =
            constraints.maxWidth;

        final bool mobile =
            width < 650;

        final bool tablet =
            width >= 650 &&
                width < 1100;

        return RefreshIndicator(
          onRefresh:
              _load,
          child: ListView(
            physics:
                const AlwaysScrollableScrollPhysics(),
            padding:
                EdgeInsets.fromLTRB(
              mobile
                  ? 16
                  : tablet
                      ? 28
                      : 48,
              mobile
                  ? 22
                  : 34,
              mobile
                  ? 16
                  : tablet
                      ? 28
                      : 48,
              50,
            ),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(
                    maxWidth: 1500,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      _header(
                        data,
                        mobile:
                            mobile,
                      ),

                      SizedBox(
                        height:
                            mobile
                                ? 28
                                : 42,
                      ),

                      _teamsGrid(
                        data,
                        mobile:
                            mobile,
                        tablet:
                            tablet,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================================================
  // ERROR
  // ==========================================================================

  Widget _buildError() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(
          30,
        ),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            const Icon(
              Icons
                  .error_outline_rounded,
              color:
                  ferrari,
              size:
                  46,
            ),

            const SizedBox(
              height: 15,
            ),

            const Text(
              'No se pudieron cargar los equipos.',
              textAlign:
                  TextAlign.center,
              style:
                  TextStyle(
                color:
                    black,
                fontSize:
                    18,
                fontWeight:
                    FontWeight.w800,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              error ?? '',
              textAlign:
                  TextAlign.center,
              style:
                  const TextStyle(
                color:
                    grey,
                fontSize:
                    11,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            FilledButton(
              onPressed:
                  _load,
              style:
                  FilledButton.styleFrom(
                backgroundColor:
                    ferrari,
                foregroundColor:
                    white,
              ),
              child:
                  const Text(
                'REINTENTAR',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // HEADER
  // ==========================================================================

  Widget _header(
    HomeModel data, {
    required bool mobile,
  }) {
    final title = Text(
      'Teams ${data.season.year}',
      style: TextStyle(
        color:
            black,
        fontSize:
            mobile ? 31 : 43,
        height:
            1,
        fontWeight:
            FontWeight.w900,
        fontStyle:
            FontStyle.italic,
        letterSpacing:
            mobile ? -1.2 : -2,
      ),
    );

    final badge =
        Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal:
            8,
        vertical:
            5,
      ),
      decoration:
          BoxDecoration(
        color:
            const Color(
          0xFFE5FAF7,
        ),
        border:
            Border.all(
          color:
              mercedes,
          width:
              1,
        ),
      ),
      child:
          const Text(
        'CONSTRUCTOR STANDINGS',
        style:
            TextStyle(
          color:
              mercedes,
          fontSize:
              8,
          height:
              1,
          fontWeight:
              FontWeight.w700,
          letterSpacing:
              1,
        ),
      ),
    );

    if (mobile) {
      return Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          title,
          const SizedBox(
            height: 10,
          ),
          badge,
        ],
      );
    }

    return Wrap(
      spacing:
          15,
      runSpacing:
          10,
      crossAxisAlignment:
          WrapCrossAlignment.center,
      children: [
        title,
        badge,
      ],
    );
  }

  // ==========================================================================
  // GRID
  // ==========================================================================

  Widget _teamsGrid(
    HomeModel data, {
    required bool mobile,
    required bool tablet,
  }) {
    final standings = [
      ...data.constructorStandings,
    ];

    standings.sort(
      (
        a,
        b,
      ) =>
          a.position.compareTo(
        b.position,
      ),
    );

    return LayoutBuilder(
      builder: (
        context,
        constraints,
      ) {
        final double width =
            constraints.maxWidth;

        int columns;

        if (mobile) {
          columns = 1;
        } else if (tablet) {
          columns = 2;
        } else if (width >= 1250) {
          columns = 3;
        } else {
          columns = 2;
        }

        final double gap =
            mobile ? 16 : 28;

        final double cardWidth =
            (width -
                    (gap *
                        (columns - 1))) /
                columns;

        return Wrap(
          spacing:
              gap,
          runSpacing:
              gap,
          children:
              standings.map(
            (
              standing,
            ) {
              return SizedBox(
                width:
                    cardWidth,
                child:
                    _teamCard(
                  data:
                      data,
                  standing:
                      standing,
                  mobile:
                      mobile,
                ),
              );
            },
          ).toList(),
        );
      },
    );
  }

  // ==========================================================================
  // TEAM CARD
  // ==========================================================================

  Widget _teamCard({
    required HomeModel data,
    required ConstructorStandingModel
        standing,
    required bool mobile,
  }) {
    final constructor =
        standing.constructor;

    final String teamName =
        constructor.name;

    final Color accent =
        _teamColor(
      teamName,
    );

    final _TeamExtraStats stats =
        _extraStats[
                constructor.id] ??
            const _TeamExtraStats(
              podiums: 0,
              wins: 0,
            );

    final drivers =
        _driversForTeam(
      data,
      constructor.id,
      teamName,
    );

    return Material(
      color:
          white,
      child:
          InkWell(
        onTap:
            () {
          Navigator.of(
            context,
          ).push(
            MaterialPageRoute(
              builder:
                  (_) =>
                      TeamProfileScreen(
                constructorId:
                    constructor.id,
                year:
                    data.season.year,
              ),
            ),
          );
        },
        child:
            Container(
          width:
              double.infinity,
          constraints:
              BoxConstraints(
            minHeight:
                mobile ? 235 : 250,
          ),
          padding:
              EdgeInsets.fromLTRB(
            mobile ? 17 : 22,
            mobile ? 17 : 21,
            mobile ? 17 : 22,
            mobile ? 17 : 21,
          ),
          decoration:
              BoxDecoration(
            color:
                white,
            border:
                Border.all(
              color:
                  black,
              width:
                  1,
            ),
          ),
          child:
              Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              // ==============================================================
              // HEADER TEAM
              // ==============================================================

              Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child:
                        Container(
                      padding:
                          const EdgeInsets.only(
                        left:
                            13,
                      ),
                      decoration:
                          BoxDecoration(
                        border:
                            Border(
                          left:
                              BorderSide(
                            color:
                                accent,
                            width:
                                4,
                          ),
                        ),
                      ),
                      child:
                          Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            _displayTeamName(
                              teamName,
                            ).toUpperCase(),
                            maxLines:
                                2,
                            overflow:
                                TextOverflow.ellipsis,
                            style:
                                TextStyle(
                              color:
                                  black,
                              fontSize:
                                  mobile
                                      ? 19
                                      : 22,
                              height:
                                  0.98,
                              fontWeight:
                                  FontWeight.w900,
                              fontStyle:
                                  FontStyle.italic,
                              letterSpacing:
                                  -0.8,
                            ),
                          ),
                          const SizedBox(
                            height:
                                6,
                          ),
                          Text(
                            _teamSubtitle(
                              teamName,
                            ),
                            maxLines:
                                1,
                            overflow:
                                TextOverflow.ellipsis,
                            style:
                                const TextStyle(
                              color:
                                  grey,
                              fontSize:
                                  8,
                              height:
                                  1,
                              fontWeight:
                                  FontWeight.w600,
                              letterSpacing:
                                  0.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 10,
                  ),

                  Text(
                    '${standing.position}',
                    style:
                        TextStyle(
                      color:
                          accent,
                      fontSize:
                          mobile
                              ? 26
                              : 31,
                      height:
                          1,
                      fontWeight:
                          FontWeight.w900,
                      fontStyle:
                          FontStyle.italic,
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 25,
              ),

              // ==============================================================
              // STATS
              // ==============================================================

              Container(
                padding:
                    const EdgeInsets.symmetric(
                  vertical:
                      14,
                ),
                decoration:
                    const BoxDecoration(
                  border:
                      Border.symmetric(
                    horizontal:
                        BorderSide(
                      color:
                          lightBorder,
                    ),
                  ),
                ),
                child:
                    Row(
                  children: [
                    Expanded(
                      child:
                          _stat(
                        'POINTS',
                        _formatPoints(
                          standing.points,
                        ),
                      ),
                    ),

                    Container(
                      width:
                          1,
                      height:
                          38,
                      color:
                          lightBorder,
                    ),

                    Expanded(
                      child:
                          _stat(
                        'PODIUMS',
                        '${stats.podiums}',
                      ),
                    ),

                    Container(
                      width:
                          1,
                      height:
                          38,
                      color:
                          lightBorder,
                    ),

                    Expanded(
                      child:
                          _stat(
                        'WINS',
                        '${stats.wins}',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 18,
              ),

              // ==============================================================
              // DRIVERS
              // ==============================================================

              Container(
                width:
                    double.infinity,
                padding:
                    const EdgeInsets.fromLTRB(
                  13,
                  12,
                  10,
                  12,
                ),
                color:
                    background,
                child:
                    drivers.isEmpty
                        ? const Text(
                            'No drivers',
                            style:
                                TextStyle(
                              color:
                                  grey,
                              fontSize:
                                  10,
                            ),
                          )
                        : Column(
                            children: [
                              for (
                                int index = 0;
                                index < drivers.length &&
                                    index < 2;
                                index++
                              )
                                Padding(
                                  padding:
                                      EdgeInsets.only(
                                    bottom:
                                        index == 0 &&
                                                drivers.length > 1
                                            ? 9
                                            : 0,
                                  ),
                                  child:
                                      _driverLine(
                                    drivers[index],
                                  ),
                                ),
                            ],
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // STAT
  // ==========================================================================

  Widget _stat(
    String title,
    String value,
  ) {
    return Column(
      children: [
        Text(
          title,
          textAlign:
              TextAlign.center,
          style:
              const TextStyle(
            color:
                grey,
            fontSize:
                7,
            height:
                1,
            fontWeight:
                FontWeight.w600,
            letterSpacing:
                1,
          ),
        ),

        const SizedBox(
          height: 7,
        ),

        FittedBox(
          fit:
              BoxFit.scaleDown,
          child:
              Text(
            value,
            style:
                const TextStyle(
              color:
                  black,
              fontSize:
                  18,
              height:
                  1,
              fontWeight:
                  FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // DRIVER LINE
  // ==========================================================================

  Widget _driverLine(
    DriverStandingModel standing,
  ) {
    return Row(
      children: [
        Expanded(
          child:
              Text(
            _shortDriverName(
              standing.driver.fullName,
            ),
            maxLines:
                1,
            overflow:
                TextOverflow.ellipsis,
            style:
                const TextStyle(
              color:
                  black,
              fontSize:
                  10,
              height:
                  1,
              fontWeight:
                  FontWeight.w700,
            ),
          ),
        ),

        Container(
          padding:
              const EdgeInsets.symmetric(
            horizontal:
                6,
            vertical:
                3,
          ),
          color:
              black,
          child:
              Text(
            'P${standing.position}',
            style:
                const TextStyle(
              color:
                  white,
              fontSize:
                  7,
              height:
                  1,
              fontWeight:
                  FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // DRIVERS DEL EQUIPO
  // ==========================================================================

  List<DriverStandingModel>
      _driversForTeam(
    HomeModel data,
    String constructorId,
    String constructorName,
  ) {
    final result =
        data.driverStandings.where(
      (
        standing,
      ) {
        final constructor =
            standing.constructor;

        if (constructor == null) {
          return false;
        }

        if (constructor.id ==
            constructorId) {
          return true;
        }

        return constructor.name
                .trim()
                .toLowerCase() ==
            constructorName
                .trim()
                .toLowerCase();
      },
    ).toList();

    result.sort(
      (
        a,
        b,
      ) =>
          a.position.compareTo(
        b.position,
      ),
    );

    return result;
  }

  // ==========================================================================
  // DISPLAY TEAM NAME
  // ==========================================================================

  String _displayTeamName(
    String name,
  ) {
    final value =
        name.toLowerCase();

    if (value.contains(
      'mercedes',
    )) {
      return 'Mercedes-AMG';
    }

    if (value.contains(
      'ferrari',
    )) {
      return 'Ferrari';
    }

    if (value.contains(
      'mclaren',
    )) {
      return 'McLaren';
    }

    if (value.contains(
      'red bull',
    )) {
      return 'Red Bull Racing';
    }

    if (value.contains(
      'aston',
    )) {
      return 'Aston Martin';
    }

    if (value.contains(
      'williams',
    )) {
      return 'Williams';
    }

    if (value.contains(
      'alpine',
    )) {
      return 'Alpine';
    }

    if (value.contains(
      'haas',
    )) {
      return 'Haas';
    }

    if (value.contains(
          'racing bulls',
        ) ||
        value.contains(
          'visa cash app',
        )) {
      return 'Racing Bulls';
    }

    if (value.contains(
          'audi',
        ) ||
        value.contains(
          'sauber',
        )) {
      return 'Audi';
    }

    if (value.contains(
      'cadillac',
    )) {
      return 'Cadillac';
    }

    return name;
  }

  // ==========================================================================
  // SUBTITLE
  // ==========================================================================

  String _teamSubtitle(
    String name,
  ) {
    final value =
        name.toLowerCase();

    if (value.contains(
      'mercedes',
    )) {
      return 'PETRONAS F1 TEAM';
    }

    if (value.contains(
      'ferrari',
    )) {
      return 'SCUDERIA FERRARI HP';
    }

    if (value.contains(
      'mclaren',
    )) {
      return 'MCLAREN FORMULA 1 TEAM';
    }

    if (value.contains(
      'red bull',
    )) {
      return 'ORACLE RED BULL RACING';
    }

    if (value.contains(
      'aston',
    )) {
      return 'ASTON MARTIN ARAMCO';
    }

    if (value.contains(
      'williams',
    )) {
      return 'WILLIAMS RACING';
    }

    if (value.contains(
      'alpine',
    )) {
      return 'BWT ALPINE F1 TEAM';
    }

    if (value.contains(
      'haas',
    )) {
      return 'TGR HAAS F1 TEAM';
    }

    if (value.contains(
          'racing bulls',
        ) ||
        value.contains(
          'visa cash app',
        )) {
      return 'RACING BULLS';
    }

    if (value.contains(
          'audi',
        ) ||
        value.contains(
          'sauber',
        )) {
      return 'AUDI F1 TEAM';
    }

    if (value.contains(
      'cadillac',
    )) {
      return 'CADILLAC FORMULA 1 TEAM';
    }

    return 'FORMULA 1 TEAM';
  }

  // ==========================================================================
  // SHORT DRIVER NAME
  //
  // Andrea Kimi Antonelli -> A. Antonelli
  // George Russell        -> G. Russell
  // Lewis Hamilton        -> L. Hamilton
  // ==========================================================================

  String _shortDriverName(
    String fullName,
  ) {
    final parts =
        fullName
            .trim()
            .split(
              RegExp(
                r'\s+',
              ),
            )
            .where(
              (
                item,
              ) =>
                  item.isNotEmpty,
            )
            .toList();

    if (parts.isEmpty) {
      return fullName;
    }

    if (parts.length == 1) {
      return parts.first;
    }

    final first =
        parts.first;

    final last =
        parts.last;

    return '${first.substring(0, 1).toUpperCase()}. $last';
  }

  // ==========================================================================
  // TEAM COLOR
  // ==========================================================================

  Color _teamColor(
    String? team,
  ) {
    final value =
        team?.toLowerCase() ??
            '';

    if (value.contains(
      'mercedes',
    )) {
      return mercedes;
    }

    if (value.contains(
      'ferrari',
    )) {
      return ferrari;
    }

    if (value.contains(
      'mclaren',
    )) {
      return mclaren;
    }

    if (value.contains(
      'red bull',
    )) {
      return redBull;
    }

    if (value.contains(
      'aston',
    )) {
      return astonMartin;
    }

    if (value.contains(
      'williams',
    )) {
      return williams;
    }

    if (value.contains(
      'alpine',
    )) {
      return alpine;
    }

    if (value.contains(
      'haas',
    )) {
      return haas;
    }

    if (value.contains(
      'racing bulls',
    )) {
      return racingBulls;
    }

    if (value.contains(
          'audi',
        ) ||
        value.contains(
          'sauber',
        )) {
      return audi;
    }

    if (value.contains(
      'cadillac',
    )) {
      return cadillac;
    }

    return grey;
  }
}

// ============================================================================
// EXTRA STATS
// ============================================================================

class _TeamExtraStats {
  final int podiums;
  final int wins;

  const _TeamExtraStats({
    required this.podiums,
    required this.wins,
  });
}

// ============================================================================
// FORMAT POINTS
// ============================================================================

String _formatPoints(
  num points,
) {
  if (points % 1 == 0) {
    return points
        .toInt()
        .toString();
  }

  return points.toString();
}