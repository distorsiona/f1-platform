import 'package:flutter/material.dart';

import '../models/home_model.dart';
import '../services/api_service.dart';
import '../widgets/app_layout.dart';
import '../widgets/app_sidebar.dart';

import './DriverProfileScreen.dart';
import './DriversScreen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ==========================================================================
  // COLORS
  // ==========================================================================

  static const Color background = Color(0xFFF3F3F3);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF1A1C1C);
  static const Color dark = Color(0xFF282A2B);
  static const Color grey = Color(0xFF646464);
  static const Color borderGrey = Color(0xFFDADADA);

  static const Color ferrariRed = Color(0xFFE10600);
  static const Color mercedes = Color(0xFF00A194);
  static const Color mclaren = Color(0xFFFF7A14);
  static const Color redBull = Color(0xFF2F64E9);

  // ==========================================================================
  // API STATE
  // ==========================================================================

  HomeModel? home;

  bool loading = true;
  bool showDrivers = true;

  String? error;

  // ==========================================================================
  // INIT
  // ==========================================================================

  @override
  void initState() {
    super.initState();
    _loadHome();
  }

  // ==========================================================================
  // LOAD API
  // ==========================================================================

  Future<void> _loadHome() async {
    if (mounted) {
      setState(() {
        loading = true;
        error = null;
      });
    }

    try {
      final result = await ApiService.getHome();

      if (!mounted) {
        return;
      }

      setState(() {
        home = result;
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
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      activeSection: AppSection.home,
      title: 'RACING ANALYTICS',
      child: ColoredBox(
        color: background,
        child: _buildState(),
      ),
    );
  }

  // ==========================================================================
  // STATE
  // ==========================================================================

  Widget _buildState() {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(
          color: ferrariRed,
        ),
      );
    }

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 44,
                color: ferrariRed,
              ),
              const SizedBox(height: 15),
              const Text(
                'No se pudo cargar Racing Analytics',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: black,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _loadHome,
                style: FilledButton.styleFrom(
                  backgroundColor: ferrariRed,
                  foregroundColor: white,
                ),
                child: const Text(
                  'REINTENTAR',
                ),
              ),
            ],
          ),
        ),
      );
    }

    final data = home;

    if (data == null) {
      return const Center(
        child: Text(
          'No hay información disponible.',
        ),
      );
    }

    return LayoutBuilder(
      builder: (
        context,
        constraints,
      ) {
        final double width = constraints.maxWidth;

        if (width >= 1100) {
          return _buildDesktop(
            data,
          );
        }

        if (width >= 700) {
          return _buildTablet(
            data,
          );
        }

        return _buildMobile(
          data,
        );
      },
    );
  }

  // ==========================================================================
  // DESKTOP
  // ==========================================================================

  Widget _buildDesktop(
    HomeModel data,
  ) {
    return RefreshIndicator(
      onRefresh: _loadHome,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          48,
          34,
          48,
          48,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1500,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _seasonHeader(
                    data,
                    titleSize: 42,
                  ),

                  const SizedBox(height: 40),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 350,
                        child: _buildRaceColumn(
                          data,
                        ),
                      ),

                      const SizedBox(width: 40),

                      Expanded(
                        child: _buildStandingsCard(
                          data,
                          mobile: false,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // TABLET
  // ==========================================================================

  Widget _buildTablet(
    HomeModel data,
  ) {
    return RefreshIndicator(
      onRefresh: _loadHome,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(
          28,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1050,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _seasonHeader(
                    data,
                    titleSize: 36,
                  ),

                  const SizedBox(height: 30),

                  _buildTabletRaces(
                    data,
                  ),

                  const SizedBox(height: 30),

                  _buildStandingsCard(
                    data,
                    mobile: false,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // MOBILE
  // ==========================================================================

  Widget _buildMobile(
    HomeModel data,
  ) {
    return RefreshIndicator(
      onRefresh: _loadHome,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          14,
          20,
          14,
          35,
        ),
        children: [
          _seasonHeader(
            data,
            titleSize: 29,
            mobile: true,
          ),

          const SizedBox(height: 24),

          _nextRaceCard(
            data.nextRace,
          ),

          const SizedBox(height: 16),

          _lastRaceCard(
            data.lastRace,
          ),

          const SizedBox(height: 16),

          _trackCard(
            data.nextRace,
          ),

          const SizedBox(height: 26),

          _buildStandingsCard(
            data,
            mobile: true,
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // SEASON
  // ==========================================================================

  Widget _seasonHeader(
    HomeModel data, {
    required double titleSize,
    bool mobile = false,
  }) {
    final title = Text(
      'Temporada ${data.season.year}',
      style: TextStyle(
        color: black,
        fontSize: titleSize,
        height: 1,
        fontWeight: FontWeight.w900,
        fontStyle: FontStyle.italic,
        letterSpacing: -1.7,
      ),
    );

    if (mobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          const SizedBox(height: 10),
          _liveBadge(),
        ],
      );
    }

    return Wrap(
      spacing: 16,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        title,
        _liveBadge(),
      ],
    );
  }

  Widget _liveBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE7FAF7),
        border: Border.all(
          color: mercedes,
          width: 1,
        ),
      ),
      child: const Text(
        'LIVE DATA ACTIVE',
        style: TextStyle(
          color: mercedes,
          fontSize: 8,
          height: 1,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    );
  }

  // ==========================================================================
  // LEFT COLUMN
  // ==========================================================================

  Widget _buildRaceColumn(
    HomeModel data,
  ) {
    return Column(
      children: [
        _nextRaceCard(
          data.nextRace,
        ),

        const SizedBox(height: 30),

        _lastRaceCard(
          data.lastRace,
        ),

        const SizedBox(height: 30),

        _trackCard(
          data.nextRace,
        ),
      ],
    );
  }

  Widget _buildTabletRaces(
    HomeModel data,
  ) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _nextRaceCard(
                data.nextRace,
              ),
            ),

            const SizedBox(width: 22),

            Expanded(
              child: _lastRaceCard(
                data.lastRace,
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        _trackCard(
          data.nextRace,
        ),
      ],
    );
  }

  // ==========================================================================
  // NEXT RACE
  // ==========================================================================

  Widget _nextRaceCard(
    RaceModel? race,
  ) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        minHeight: 215,
      ),
      padding: const EdgeInsets.fromLTRB(
        22,
        20,
        22,
        20,
      ),
      decoration: BoxDecoration(
        color: white,
        border: Border.all(
          color: black,
          width: 1,
        ),
      ),
      child: race == null
          ? const Center(
              child: Text(
                'Próxima carrera no disponible',
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _dataLabel(
                  'PRÓXIMA CARRERA',
                ),

                const SizedBox(height: 19),

                Text(
                  '[${_raceCountry(race)} GP]',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: black,
                    fontSize: 22,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  race.circuit?.name ??
                      race.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: black,
                    fontSize: 14,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 30),

                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE2E2E2),
                ),

                const SizedBox(height: 13),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _formatDate(
                          race.raceDate,
                        ),
                        style: const TextStyle(
                          color: grey,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),

                    InkWell(
                      onTap: () {
                        // Aquí conectamos RaceDetailScreen
                        // cuando definamos sus parámetros.
                      },
                      child: Container(
                        width: 38,
                        height: 38,
                        color: black,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  // ==========================================================================
  // LAST RACE
  // ==========================================================================

  Widget _lastRaceCard(
    RaceModel? race,
  ) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        minHeight: 215,
      ),
      padding: const EdgeInsets.fromLTRB(
        22,
        20,
        22,
        20,
      ),
      decoration: BoxDecoration(
        color: white,
        border: Border.all(
          color: borderGrey,
          width: 1,
        ),
      ),
      child: race == null
          ? const Center(
              child: Text(
                'Última carrera no disponible',
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _dataLabel(
                  'ÚLTIMA CARRERA',
                ),

                const SizedBox(height: 19),

                Text(
                  '[${_raceCountry(race)} GP]',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: black,
                    fontSize: 22,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 17),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(
                    14,
                    13,
                    14,
                    12,
                  ),
                  decoration: const BoxDecoration(
                    color: background,
                    border: Border(
                      left: BorderSide(
                        color: mclaren,
                        width: 4,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        race.winner?.driver?.fullName ??
                            'Sin ganador',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: black,
                          fontSize: 15,
                          height: 1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        race.winner
                                ?.constructor
                                ?.name ??
                            '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: grey,
                          fontSize: 10,
                          height: 1,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 13),

                      const Divider(
                        height: 1,
                        color: borderGrey,
                      ),

                      const SizedBox(height: 9),

                      Text(
                        _formatDate(
                          race.raceDate,
                        ),
                        style: const TextStyle(
                          color: grey,
                          fontSize: 9,
                          height: 1,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  // ==========================================================================
  // TRACK
  // ==========================================================================

  Widget _trackCard(
    RaceModel? race,
  ) {
    return Container(
      width: double.infinity,
      height: 190,
      decoration: BoxDecoration(
        color: white,
        border: Border.all(
          color: borderGrey,
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                25,
                18,
                15,
              ),
              child: CustomPaint(
                painter: _TrackPainter(),
              ),
            ),
          ),

          Positioned(
            top: 10,
            left: 12,
            child: Text(
              race?.circuit?.name ??
                  'CIRCUIT',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: grey,
                fontSize: 7,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // STANDINGS
  // ==========================================================================

  Widget _buildStandingsCard(
    HomeModel data, {
    required bool mobile,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        mobile ? 15 : 24,
        mobile ? 17 : 22,
        mobile ? 15 : 24,
        mobile ? 18 : 22,
      ),
      decoration: BoxDecoration(
        color: white,
        border: Border.all(
          color: black,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // ==================================================================
          // HEADER
          // ==================================================================

          if (mobile) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: _standingsTitle(),
            ),

            const SizedBox(height: 14),

            Align(
              alignment: Alignment.centerRight,
              child: _standingsTabs(),
            ),
          ] else
            Row(
              children: [
                _standingsTitle(),

                const Spacer(),

                _standingsTabs(),
              ],
            ),

          const SizedBox(height: 22),

          // ==================================================================
          // DATA
          // ==================================================================

          AnimatedSwitcher(
            duration: const Duration(
              milliseconds: 180,
            ),
            child: showDrivers
                ? _driverStandings(
                    data,
                    mobile: mobile,
                  )
                : _constructorStandings(
                    data,
                    mobile: mobile,
                  ),
          ),

          const SizedBox(height: 20),

          // ==================================================================
          // FULL STANDINGS
          // ==================================================================

          InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      const DriversScreen(),
                ),
              );
            },
            child: const Padding(
              padding: EdgeInsets.only(
                bottom: 3,
              ),
              child: Text(
                'VIEW FULL STANDINGS',
                style: TextStyle(
                  color: black,
                  fontSize: 8,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  decoration: TextDecoration.underline,
                  decorationThickness: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _standingsTitle() {
    return const Text(
      'Standings',
      style: TextStyle(
        color: black,
        fontSize: 28,
        height: 1,
        fontWeight: FontWeight.w900,
        fontStyle: FontStyle.italic,
        letterSpacing: -1,
      ),
    );
  }

  // ==========================================================================
  // TABS
  // ==========================================================================

  Widget _standingsTabs() {
    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: white,
        border: Border.all(
          color: black,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _tabButton(
            title: 'Drivers',
            active: showDrivers,
            onTap: () {
              setState(() {
                showDrivers = true;
              });
            },
          ),

          _tabButton(
            title: 'Teams',
            active: !showDrivers,
            onTap: () {
              setState(() {
                showDrivers = false;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _tabButton({
    required String title,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(
          milliseconds: 150,
        ),
        height: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
        ),
        alignment: Alignment.center,
        color: active
            ? black
            : white,
        child: Text(
          title,
          style: TextStyle(
            color: active
                ? white
                : black,
            fontSize: 8,
            height: 1,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // DRIVER STANDINGS
  // ==========================================================================

  Widget _driverStandings(
    HomeModel data, {
    required bool mobile,
  }) {
    if (data.driverStandings.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(
          30,
        ),
        child: Text(
          'Standings de pilotos no disponibles',
        ),
      );
    }

    final standings =
        data.driverStandings.take(6).toList();

    return Column(
      key: const ValueKey(
        'driver-standings',
      ),
      children: [
        ...standings.asMap().entries.map(
          (entry) {
            final index = entry.key;
            final standing = entry.value;

            return Padding(
              padding: EdgeInsets.only(
                bottom:
                    index == standings.length - 1
                        ? 0
                        : 8,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) {
                          return DriverProfileScreen(
                            driver:
                                standing.driver,
                            constructor:
                                standing.constructor,
                            position:
                                standing.position,
                            points:
                                standing.points,
                            seasonYear:
                                data.season.year,
                          );
                        },
                      ),
                    );
                  },
                  child: _standingRow(
                    position:
                        standing.position,
                    number: standing
                                .driver
                                .permanentNumber !=
                            null
                        ? '${standing.driver.permanentNumber}'
                        : '-',
                    name:
                        standing.driver.fullName,
                    secondary:
                        standing.constructor?.name ??
                            '',
                    points:
                        standing.points,
                    team:
                        standing.constructor?.name,
                    mobile:
                        mobile,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ==========================================================================
  // TEAM STANDINGS
  // ==========================================================================

  Widget _constructorStandings(
    HomeModel data, {
    required bool mobile,
  }) {
    if (data.constructorStandings.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(
          30,
        ),
        child: Text(
          'Standings de equipos no disponibles',
        ),
      );
    }

    final standings =
        data.constructorStandings.take(6).toList();

    return Column(
      key: const ValueKey(
        'team-standings',
      ),
      children: [
        ...standings.asMap().entries.map(
          (entry) {
            final index = entry.key;
            final standing = entry.value;

            return Padding(
              padding: EdgeInsets.only(
                bottom:
                    index == standings.length - 1
                        ? 0
                        : 8,
              ),
              child: _standingRow(
                position:
                    standing.position,
                number:
                    '${standing.position}',
                name:
                    standing.constructor.name,
                secondary:
                    'Constructor',
                points:
                    standing.points,
                team:
                    standing.constructor.name,
                mobile:
                    mobile,
              ),
            );
          },
        ),
      ],
    );
  }

  // ==========================================================================
  // STANDING ROW
  //
  // EXACTAMENTE SEPARADO:
  //
  // [ POSICIÓN ]  [ CARD ]
  // ==========================================================================

  Widget _standingRow({
    required int position,
    required String number,
    required String name,
    required String secondary,
    required num points,
    required String? team,
    required bool mobile,
  }) {
    final Color teamColor =
        _teamColor(
      team,
    );

    final bool darkBackground =
        _isDarkTeam(
      team,
    );

    final Color textColor =
        darkBackground
            ? white
            : white;

    final double rowHeight =
        mobile ? 59 : 65;

    final double positionWidth =
        mobile ? 42 : 53;

    return SizedBox(
      height: rowHeight,
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.stretch,
        children: [
          // ==================================================================
          // POSITION
          // ==================================================================

          Container(
            width: positionWidth,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: dark,
              borderRadius: BorderRadius.all(
                Radius.circular(
                  1.5,
                ),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$position',
                style: TextStyle(
                  color: white,
                  fontSize:
                      mobile ? 23 : 28,
                  height: 1,
                  fontWeight:
                      FontWeight.w900,
                ),
              ),
            ),
          ),

          SizedBox(
            width: mobile ? 7 : 11,
          ),

          // ==================================================================
          // DRIVER CARD
          // ==================================================================

          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal:
                    mobile ? 10 : 13,
              ),
              decoration: BoxDecoration(
                color: teamColor,
                borderRadius:
                    BorderRadius.circular(
                  1.5,
                ),
              ),
              child: Row(
                children: [
                  // ==========================================================
                  // NUMBER
                  // ==========================================================

                  SizedBox(
                    width:
                        mobile ? 43 : 61,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment:
                          Alignment.centerLeft,
                      child: Text(
                        number,
                        style: TextStyle(
                          color: textColor.withValues(
                            alpha: 0.88,
                          ),
                          fontSize:
                              mobile ? 25 : 31,
                          height: 1,
                          fontWeight:
                              FontWeight.w900,
                          fontStyle:
                              FontStyle.italic,
                          letterSpacing:
                              -1.5,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(
                    width: mobile ? 6 : 8,
                  ),

                  // ==========================================================
                  // NAME / TEAM
                  // ==========================================================

                  Expanded(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow:
                              TextOverflow.ellipsis,
                          style: TextStyle(
                            color:
                                textColor,
                            fontSize:
                                mobile
                                    ? 10
                                    : 13,
                            height: 1,
                            fontWeight:
                                FontWeight.w800,
                          ),
                        ),

                        const SizedBox(
                          height: 4,
                        ),

                        Text(
                          secondary,
                          maxLines: 1,
                          overflow:
                              TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor.withValues(
                              alpha: 0.82,
                            ),
                            fontSize:
                                mobile ? 7 : 9,
                            height: 1,
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // ==========================================================
                  // POINTS
                  // ==========================================================

                  Container(
                    padding:
                        EdgeInsets.symmetric(
                      horizontal:
                          mobile ? 6 : 8,
                      vertical:
                          mobile ? 4 : 5,
                    ),
                    decoration: BoxDecoration(
                      color: black.withValues(
                        alpha: 0.20,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        1,
                      ),
                    ),
                    child: Text(
                      '${_formatPoints(points)} PTS',
                      style: TextStyle(
                        color: white,
                        fontSize:
                            mobile ? 7 : 8,
                        height: 1,
                        fontWeight:
                            FontWeight.w800,
                        letterSpacing:
                            0.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // SMALL UI
  // ==========================================================================

  Widget _dataLabel(
    String text,
  ) {
    return Text(
      text,
      style: const TextStyle(
        color: grey,
        fontSize: 9,
        height: 1,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
    );
  }

  // ==========================================================================
  // TEAM COLORS
  // ==========================================================================

  Color _teamColor(
    String? team,
  ) {
    final value =
        team?.trim().toLowerCase() ??
            '';

    if (value.contains(
      'mercedes',
    )) {
      return mercedes;
    }

    if (value.contains(
      'ferrari',
    )) {
      return ferrariRed;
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
      return const Color(
        0xFF006F62,
      );
    }

    if (value.contains(
      'williams',
    )) {
      return const Color(
        0xFF005AFF,
      );
    }

    if (value.contains(
      'alpine',
    )) {
      return const Color(
        0xFFFF87BC,
      );
    }

    if (value.contains(
      'haas',
    )) {
      return const Color(
        0xFFB6BABD,
      );
    }

    if (value.contains(
      'racing bulls',
    )) {
      return const Color(
        0xFF1634CB,
      );
    }

    if (value.contains(
          'audi',
        ) ||
        value.contains(
          'sauber',
        )) {
      return const Color(
        0xFF8B1D27,
      );
    }

    if (value.contains(
      'cadillac',
    )) {
      return const Color(
        0xFF8E8F91,
      );
    }

    return const Color(
      0xFF6A6A6A,
    );
  }

  bool _isDarkTeam(
    String? team,
  ) {
    final value =
        team?.toLowerCase() ??
            '';

    return value.contains(
          'red bull',
        ) ||
        value.contains(
          'racing bulls',
        ) ||
        value.contains(
          'audi',
        ) ||
        value.contains(
          'sauber',
        );
  }

  // ==========================================================================
  // RACE COUNTRY
  // ==========================================================================

  String _raceCountry(
    RaceModel race,
  ) {
    final country =
        race.circuit!.country!.trim();

    if (country.isNotEmpty) {
      return country;
    }

    return race.name
        .replaceAll(
          'Grand Prix',
          '',
        )
        .trim();
  }
}

// ============================================================================
// TRACK PAINTER
//
// Esto sigue siendo visual porque el endpoint Home que ya estás usando
// entrega la información de la carrera/circuito, pero no una geometría SVG
// del trazado.
// ============================================================================

class _TrackPainter extends CustomPainter {
  const _TrackPainter();

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final Paint outerPaint =
        Paint()
          ..color = const Color(
            0xFFD5D5D5,
          )
          ..strokeWidth = 8
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

    final Paint trackPaint =
        Paint()
          ..color = const Color(
            0xFF1A1C1C,
          )
          ..strokeWidth = 2.2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

    final Paint sectorPaint =
        Paint()
          ..color = const Color(
            0xFF00A194,
          )
          ..strokeWidth = 2.6
          ..style = PaintingStyle.stroke;

    final Path path = Path();

    path.moveTo(
      size.width * 0.08,
      size.height * 0.39,
    );

    path.cubicTo(
      size.width * 0.13,
      size.height * 0.15,
      size.width * 0.31,
      size.height * 0.20,
      size.width * 0.37,
      size.height * 0.31,
    );

    path.cubicTo(
      size.width * 0.43,
      size.height * 0.42,
      size.width * 0.50,
      size.height * 0.25,
      size.width * 0.59,
      size.height * 0.28,
    );

    path.cubicTo(
      size.width * 0.70,
      size.height * 0.32,
      size.width * 0.75,
      size.height * 0.48,
      size.width * 0.87,
      size.height * 0.45,
    );

    path.cubicTo(
      size.width * 0.99,
      size.height * 0.41,
      size.width * 0.96,
      size.height * 0.67,
      size.width * 0.82,
      size.height * 0.70,
    );

    path.cubicTo(
      size.width * 0.70,
      size.height * 0.73,
      size.width * 0.64,
      size.height * 0.61,
      size.width * 0.53,
      size.height * 0.70,
    );

    path.cubicTo(
      size.width * 0.44,
      size.height * 0.78,
      size.width * 0.34,
      size.height * 0.69,
      size.width * 0.25,
      size.height * 0.61,
    );

    path.cubicTo(
      size.width * 0.15,
      size.height * 0.52,
      size.width * 0.05,
      size.height * 0.55,
      size.width * 0.08,
      size.height * 0.39,
    );

    canvas.drawPath(
      path,
      outerPaint,
    );

    canvas.drawPath(
      path,
      trackPaint,
    );

    canvas.drawLine(
      Offset(
        size.width * 0.55,
        size.height * 0.68,
      ),
      Offset(
        size.width * 0.59,
        size.height * 0.63,
      ),
      sectorPaint,
    );
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter oldDelegate,
  ) {
    return false;
  }
}

// ============================================================================
// FORMATTERS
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

String _formatDate(
  String value,
) {
  final DateTime? date =
      DateTime.tryParse(
    value,
  );

  if (date == null) {
    return value;
  }

  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';
}