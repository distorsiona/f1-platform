import 'package:flutter/material.dart';

import '../models/home_model.dart';
import '../responsive/app_breakpoints.dart';
import '../services/api_service.dart';
import '../widgets/top_navigation_bar.dart';
import './DriverProfileScreen.dart';
import './DriversScreen.dart';
import './SeasonsScreen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeModel? home;

  bool loading = true;
  bool showDrivers = true;

  int standingsPage = 0;

  String? error;

  // =====================================================
  // COLORS
  // =====================================================

  static const colorGrisFondo = Color(0xFFEFEFEF);
  static const colorRojoFerrari = Color(0xFFFF0800);
  static const colorMercedes = Color(0xFF10BDB7);
  static const colorGrisTexto = Color(0xFF383838);
  static const colorGrisClaroSubtitulo = Color(0xFF777777);

  // =====================================================
  // INIT
  // =====================================================

  @override
  void initState() {
    super.initState();
    loadHome();
  }

  Future<void> loadHome() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await ApiService.getHome();

      if (!mounted) return;

      setState(() {
        home = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: colorGrisFondo,
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (error != null) {
      return Scaffold(
        backgroundColor: colorGrisFondo,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  error!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: loadHome,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (home == null) {
      return const Scaffold(
        backgroundColor: colorGrisFondo,
        body: Center(
          child: Text('No hay información disponible.'),
        ),
      );
    }

    final data = home!;

    return Scaffold(
      backgroundColor: colorGrisFondo,
      body: SafeArea(
        child: Column(
          children: [
            // =================================================
            // TOP NAVIGATION
            // =================================================

            TopNavigationBar(
              activeSection: AppSection.home,
              onHome: () {
                // Ya estamos en Home.
              },
              onDrivers: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const DriversScreen(),
                  ),
                );
              },
              onSeasons: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const SeasonsScreen(),
                  ),
                );
              },
              onHistory: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('History será el paso 7'),
                  ),
                );
              },
            ),

            // =================================================
            // HOME CONTENT RESPONSIVE
            // =================================================

            Expanded(
              child: RefreshIndicator(
                onRefresh: loadHome,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;

                    if (AppBreakpoints.isMobile(width)) {
                      return _buildMobileHome(data);
                    }

                    if (AppBreakpoints.isTablet(width)) {
                      return _buildTabletHome(data);
                    }

                    return _buildDesktopHome(data);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // RESPONSIVE LAYOUTS
  // =====================================================

  Widget _buildMobileHome(
    HomeModel data,
  ) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        10,
        14,
        10,
        24,
      ),
      children: [
        _buildLeftPanel(data),
        const SizedBox(height: 18),
        _buildStandings(data),
      ],
    );
  }

  Widget _buildTabletHome(
    HomeModel data,
  ) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        18,
        18,
        18,
        28,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 900,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildLeftPanel(data),
                const SizedBox(height: 22),
                _buildStandings(data),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopHome(
    HomeModel data,
  ) {
    return LayoutBuilder(
      builder: (
        context,
        constraints,
      ) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            18,
            18,
            22,
            28,
          ),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: constraints.maxWidth * 0.425,
                  child: _buildLeftPanel(data),
                ),
                const SizedBox(width: 22),
                Expanded(
                  child: _buildStandings(data),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  // =====================================================
  // LEFT PANEL
  // =====================================================

  Widget _buildLeftPanel(
    HomeModel data,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: 24,
            bottom: 13,
          ),
          child: Text(
            'Temporada ${data.season.year}',
            style: const TextStyle(
              color: colorGrisTexto,
              fontSize: 30,
              height: 1,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: -1,
            ),
          ),
        ),
        _raceCard(
          title: 'PRÓXIMA CARRERA',
          race: data.nextRace,
          showWinner: false,
        ),
        const SizedBox(height: 18),
        _raceCard(
          title: 'ÚLTIMA CARRERA',
          race: data.lastRace,
          showWinner: true,
        ),
      ],
    );
  }

  // =====================================================
  // RACE CARD
  // =====================================================

  Widget _raceCard({
    required String title,
    required RaceModel? race,
    required bool showWinner,
  }) {
    return Container(
      width: double.infinity,
      height: 160,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(
        20,
        12,
        20,
        12,
      ),
      child: race == null
          ? const Center(
              child: Text('Sin información'),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1,
                    color: Color(0xFF444444),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          '[${race.circuit?.country ?? 'País'} GP]',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: colorGrisTexto,
                            fontSize: 20,
                            height: 1,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (!showWinner)
                          Text(
                            race.circuit?.name ?? race.name,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: colorGrisTexto,
                              fontSize: 18,
                              height: 1,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        if (showWinner) ...[
                          Text(
                            race.winner?.driver?.fullName ?? 'Sin ganador',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: colorGrisTexto,
                              fontSize: 16,
                              height: 1,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            race.winner?.constructor?.name ?? '',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: colorGrisTexto,
                              fontSize: 15,
                              height: 1,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                        const Spacer(),
                        Text(
                          _formatDate(race.raceDate),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: colorGrisClaroSubtitulo,
                            fontSize: 14,
                            height: 1,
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

 // =====================================================
// STANDINGS
// =====================================================

Widget _buildStandings(HomeModel data) {
  return Container(
    width: double.infinity,

    // Ya no dejamos una altura pequeña fija.
    // El recuadro crecerá según las 10 tarjetas.
    constraints: const BoxConstraints(
      minHeight: 760,
    ),

    color: Colors.white,

    padding: const EdgeInsets.fromLTRB(
      22,
      16,
      25,
      18,
    ),

    child: Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        const Text(
          'Standings',
          style: TextStyle(
            color: colorGrisTexto,
            fontSize: 26,
            height: 1,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: -0.7,
          ),
        ),

        const SizedBox(height: 10),

        // =================================================
        // DRIVERS / TEAMS
        // =================================================

        Center(
          child: SizedBox(
            width: 230,
            height: 30,

            child: Row(
              children: [
                Expanded(
                  child: _standingsTab(
                    'Drivers',
                    showDrivers,
                  ),
                ),

                const SizedBox(width: 28),

                Expanded(
                  child: _standingsTab(
                    'Teams',
                    !showDrivers,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        // =================================================
        // CONTENIDO
        // =================================================

        AnimatedSwitcher(
          duration: const Duration(
            milliseconds: 200,
          ),

          child: showDrivers
              ? _driverStandings(data)
              : _constructorStandings(data),
        ),
      ],
    ),
  );
}
  // =====================================================
  // STANDINGS TAB
  // =====================================================

  Widget _standingsTab(
    String title,
    bool selected,
  ) {
    return InkWell(
      onTap: () {
        setState(() {
          showDrivers = title == 'Drivers';

          if (showDrivers) {
            standingsPage = 0;
          }
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? colorGrisTexto
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected
                ? Colors.white
                : const Color(0xFF222222),
            fontSize: 11,
            height: 1,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }


// =====================================================
  // DRIVER STANDINGS
  // 10 pilotos por página. Máximo 3 páginas.
  // Navegación: ←   ● ○ ○   →
  // =====================================================

  Widget _driverStandings(HomeModel data) {
    if (data.driverStandings.isEmpty) {
      return const Text('Standings no disponibles');
    }

    const int itemsPerPage = 10;
    const int maxPages = 3;

    final int rawPages =
        (data.driverStandings.length + itemsPerPage - 1) ~/ itemsPerPage;

    final int totalPages = rawPages > maxPages ? maxPages : rawPages;

    final int currentPage = standingsPage.clamp(0, totalPages - 1);
    final int start = currentPage * itemsPerPage;
    final int calculatedEnd = start + itemsPerPage;
    final int end = calculatedEnd > data.driverStandings.length
        ? data.driverStandings.length
        : calculatedEnd;

    final standings = data.driverStandings.sublist(start, end);

    return Column(
      key: const ValueKey('drivers'),
      children: [
        ...standings.map(
          (standing) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => DriverProfileScreen(
                          driver: standing.driver,
                          constructor: standing.constructor,
                          position: standing.position,
                          points: standing.points,
                          seasonYear: data.season.year,
                        ),
                      ),
                    );
                  },
                  child: _standingRow(
                    position: standing.position,
                    name: standing.driver.fullName,
                    secondary: standing.constructor?.name,
                    points: standing.points,
                    team: standing.constructor?.name,
                    driverNumber: standing.driver.permanentNumber,
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 8),

        if (totalPages > 1)
          SizedBox(
            height: 42,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Material(
                      color: const Color(0xFF64AD62),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          setState(() {
                            standingsPage = standingsPage > 0
                                ? standingsPage - 1
                                : totalPages - 1;
                          });
                        },
                        child: const SizedBox(
                          width: 36,
                          height: 36,
                          child: Icon(
                            Icons.chevron_left_rounded,
                            color: Color(0xFF1E1E1E),
                            size: 27,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    3,
                    (index) {
                      final bool selected = index == currentPage;
                      final bool enabled = index < totalPages;

                      return InkWell(
                        onTap: enabled
                            ? () {
                                setState(() {
                                  standingsPage = index;
                                });
                              }
                            : null,
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 13,
                            height: 13,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected
                                  ? const Color(0xFF979797)
                                  : const Color(0xFFE2E2E2),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Material(
                      color: const Color(0xFF64AD62),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          setState(() {
                            standingsPage = standingsPage < totalPages - 1
                                ? standingsPage + 1
                                : 0;
                          });
                        },
                        child: const SizedBox(
                          width: 36,
                          height: 36,
                          child: Icon(
                            Icons.chevron_right_rounded,
                            color: Color(0xFF1E1E1E),
                            size: 27,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 4),
      ],
    );
  }

  // =====================================================
  // CONSTRUCTOR STANDINGS
  // =====================================================

  Widget _constructorStandings(
    HomeModel data,
  ) {
    if (data.constructorStandings.isEmpty) {
      return const Text(
        'Standings no disponibles',
      );
    }

    return Column(
      key: const ValueKey('teams'),
      children:
          data.constructorStandings.map(
        (standing) {
          return Padding(
            padding: const EdgeInsets.only(
              bottom: 10,
            ),
            child: _standingRow(
              position: standing.position,
              name: standing.constructor.name,
              points: standing.points,
              team: standing.constructor.name,
            ),
          );
        },
      ).toList(),
    );
  }

  // =====================================================
// STANDING ROW
// =====================================================

// =====================================================
// STANDING ROW
//
// ESTRUCTURA:
//
// [ POSICIÓN ]   [ CARD PILOTO ]
//
//    NEGRO       COLOR EQUIPO
//      1              12
//
// La posición del campeonato está COMPLETAMENTE
// separada de la tarjeta del piloto.
// =====================================================

Widget _standingRow({
  required int position,
  required String name,
  required num points,
  String? secondary,
  String? team,
  int? driverNumber,
}) {
  final Color color = _teamColor(team);

  final String teamValue =
      team?.toLowerCase() ?? '';

  final bool darkRow =
      teamValue.contains('red bull');

  final Color textColor = darkRow
      ? Colors.white
      : const Color(0xFF222222);

  return LayoutBuilder(
    builder: (
      context,
      constraints,
    ) {
      final double width =
          constraints.maxWidth;

      final bool mobile =
          width < 520;

      // =================================================
      // RESPONSIVE SIZES
      // =================================================

      final double rowHeight =
          mobile ? 58 : 64;

      final double positionWidth =
          mobile ? 42 : 48;

      final double gap =
          mobile ? 7 : 10;

      final double driverNumberWidth =
          mobile ? 45 : 62;

      // =================================================
      // ROW COMPLETA
      // =================================================

      return SizedBox(
        width: double.infinity,
        height: rowHeight,

        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,

          children: [
            // =================================================
            // POSICIÓN DEL CAMPEONATO
            //
            // FUERA DE LA CARD
            // =================================================

            Container(
              width: positionWidth,
              height: rowHeight,

              alignment:
                  Alignment.center,

              decoration:
                  BoxDecoration(
                color:
                    const Color(
                  0xFF1D1D1D,
                ),

                borderRadius:
                    BorderRadius.circular(
                  10,
                ),
              ),

              child: FittedBox(
                fit:
                    BoxFit.scaleDown,

                child: Text(
                  '$position',

                  style:
                      TextStyle(
                    color:
                        Colors.white,

                    fontSize:
                        mobile
                            ? 24
                            : 29,

                    height: 1,

                    fontWeight:
                        FontWeight
                            .w900,

                    letterSpacing:
                        -1,
                  ),
                ),
              ),
            ),

            // =================================================
            // ESPACIO ENTRE POSICIÓN Y CARD
            // =================================================

            SizedBox(
              width: gap,
            ),

            // =================================================
            // CARD DEL PILOTO / EQUIPO
            // =================================================

            Expanded(
              child: Container(
                height:
                    rowHeight,

                padding:
                    EdgeInsets.symmetric(
                  horizontal:
                      mobile
                          ? 10
                          : 14,
                ),

                decoration:
                    BoxDecoration(
                  color: color,

                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),

                child: Row(
                  children: [
                    // =========================================
                    // NÚMERO DEL PILOTO
                    //
                    // Aquí SOLO aparece:
                    //
                    // 12
                    // 44
                    // 63
                    //
                    // NO aparece la posición.
                    // =========================================

                    SizedBox(
                      width:
                          driverNumberWidth,

                      child:
                          FittedBox(
                        fit: BoxFit
                            .scaleDown,

                        alignment:
                            Alignment
                                .centerLeft,

                        child: Text(
                          driverNumber !=
                                  null
                              ? '$driverNumber'
                              : '-',

                          maxLines: 1,

                          style:
                              TextStyle(
                            color:
                                textColor,

                            fontSize:
                                mobile
                                    ? 30
                                    : 38,

                            height:
                                1,

                            fontWeight:
                                FontWeight
                                    .w900,

                            letterSpacing:
                                -1.5,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(
                      width:
                          mobile
                              ? 6
                              : 8,
                    ),

                    // =========================================
                    // NOMBRE + EQUIPO
                    // =========================================

                    Expanded(
                      child:
                          Column(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .center,

                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [
                          Text(
                            name,

                            maxLines:
                                1,

                            overflow:
                                TextOverflow
                                    .ellipsis,

                            style:
                                TextStyle(
                              color:
                                  textColor,

                              fontSize:
                                  mobile
                                      ? 11
                                      : 13,

                              height:
                                  1,

                              fontWeight:
                                  FontWeight
                                      .w700,
                            ),
                          ),

                          if (secondary !=
                              null) ...[
                            SizedBox(
                              height:
                                  mobile
                                      ? 4
                                      : 5,
                            ),

                            Text(
                              secondary,

                              maxLines:
                                  1,

                              overflow:
                                  TextOverflow
                                      .ellipsis,

                              style:
                                  TextStyle(
                                color:
                                    textColor,

                                fontSize:
                                    mobile
                                        ? 9
                                        : 12,

                                height:
                                    1,

                                fontWeight:
                                    FontWeight
                                        .w400,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // =========================================
                    // PUNTOS
                    // =========================================

                    const SizedBox(
                      width: 8,
                    ),

                    Text(
                      '${_formatPoints(points)} pts',

                      style:
                          TextStyle(
                        color:
                            textColor,

                        fontSize:
                            mobile
                                ? 9
                                : 12,

                        height: 1,

                        fontWeight:
                            FontWeight
                                .w500,
                      ),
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
  // =====================================================
  // TEAM COLORS
  // =====================================================

  Color _teamColor(
    String? team,
  ) {
    final value =
        team?.toLowerCase() ?? '';

    if (value.contains('mercedes')) {
      return colorMercedes;
    }

    if (value.contains('ferrari')) {
      return colorRojoFerrari;
    }

    if (value.contains('mclaren')) {
      return const Color(0xFFFF8700);
    }

    if (value.contains('red bull')) {
      return const Color(0xFF3671C6);
    }

    if (value.contains('aston')) {
      return const Color(0xFF229971);
    }

    if (value.contains('williams')) {
      return const Color(0xFF64C4FF);
    }

    if (value.contains('alpine')) {
      return const Color(0xFFFF87BC);
    }

    if (value.contains('haas')) {
      return const Color(0xFFB6BABD);
    }

    return const Color(0xFFE1E1E1);
  }
}

// =======================================================
// FORMATTERS
// =======================================================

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
  final date = DateTime.tryParse(value);

  if (date == null) {
    return value;
  }

  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';
}
