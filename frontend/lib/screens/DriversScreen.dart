import 'package:flutter/material.dart';

import '../models/home_model.dart';
import '../services/api_service.dart';
import '../widgets/top_navigation_bar.dart';

import './DriverProfileScreen.dart';
import './HomeScreen.dart';
import './SeasonsScreen.dart';

class DriversScreen extends StatefulWidget {
  const DriversScreen({
    super.key,
  });

  @override
  State<DriversScreen> createState() => _DriversScreenState();
}

class _DriversScreenState extends State<DriversScreen> {
  // ==========================================================================
  // COLORS
  // ==========================================================================

  static const Color colorGrisFondo = Color(0xFFEFEFEF);
  static const Color colorGrisTexto = Color(0xFF383838);

  static const Color colorMercedes = Color(0xFF10BDB7);
  static const Color colorFerrari = Color(0xFFFF0800);
  static const Color colorMcLaren = Color(0xFFFF8700);
  static const Color colorRedBull = Color(0xFF1E3769);
  static const Color colorAstonMartin = Color(0xFF006F62);
  static const Color colorWilliams = Color(0xFF005AFF);
  static const Color colorAlpine = Color(0xFFFF87BC);
  static const Color colorHaas = Color(0xFFB6BABD);
  static const Color colorRacingBulls = Color(0xFF1634CB);
  static const Color colorAudi = Color(0xFF8B1D27);
  static const Color colorCadillac = Color(0xFFB9BABD);

  // ==========================================================================
  // BREAKPOINTS
  // ==========================================================================

  static const double mobileBreakpoint = 650;
  static const double tabletBreakpoint = 1000;

  // ==========================================================================
  // FOTOS DISPONIBLES
  //
  // Ruta:
  //
  // lib/assets/drivers/{apellido}.png
  //
  // Solo deja aquí pilotos cuya foto realmente exista.
  // Si no está aquí, Flutter NO intenta cargar el archivo.
  // ==========================================================================

  static const Set<String> _availableDriverPhotos = {
    // 'albon',
    // 'alonso',

    'antonelli',

    // 'bearman',
    // 'bortoleto',
    // 'bottas',
    // 'colapinto',
    // 'gasly',
    // 'hadjar',

    'hamilton',

    // 'hulkenberg',
    // 'lawson',

    'leclerc',

    // 'lindblad',

    'norris',

    // 'ocon',
    // 'perez',

    'piastri',
    'russell',

    // 'sainz',
    // 'stroll',
    // 'verstappen',
  };

  // ==========================================================================
  // LOGOS DISPONIBLES
  //
  // Ruta:
  //
  // lib/assets/logo/{equipo}.png
  //
  // Descomenta solamente cuando el archivo exista.
  // ==========================================================================

  static const Set<String> _availableTeamLogos = {
    // 'alpine',
    // 'astonmartin',
    // 'audi',
    // 'cadillac',
    // 'ferrari',
    // 'haas',
    // 'mclaren',
    // 'mercedes',
    // 'racingbulls',
    // 'redbull',
    // 'williams',
  };

  // ==========================================================================
  // STATE
  // ==========================================================================

  HomeModel? home;

  bool loading = true;

  String? error;

  // ==========================================================================
  // INIT
  // ==========================================================================

  @override
  void initState() {
    super.initState();

    _load();
  }

  // ==========================================================================
  // LOAD
  // ==========================================================================

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });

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
    return Scaffold(
      backgroundColor: colorGrisFondo,
      body: SafeArea(
        child: Column(
          children: [
            // =================================================================
            // TOP NAVIGATION
            // =================================================================

            TopNavigationBar(
              activeSection: AppSection.drivers,

              onHome: () {
                _replaceWith(
                  const HomeScreen(),
                );
              },

              onDrivers: () {
                // Ya estamos aquí.
              },

              onSeasons: () {
                _replaceWith(
                  const SeasonsScreen(),
                );
              },

              onHistory: _showHistoryPending,
            ),

            // =================================================================
            // BODY
            // =================================================================

            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // BODY
  // ==========================================================================

  Widget _buildBody() {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(
            30,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
              ),

              const SizedBox(
                height: 16,
              ),

              Text(
                error!,
                textAlign: TextAlign.center,
              ),

              const SizedBox(
                height: 20,
              ),

              FilledButton(
                onPressed: _load,
                child: const Text(
                  'Reintentar',
                ),
              ),
            ],
          ),
        ),
      );
    }

    final data = home;

    if (data == null ||
        data.driverStandings.isEmpty) {
      return const Center(
        child: Text(
          'Drivers no disponibles',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,

      child: LayoutBuilder(
        builder: (
          context,
          constraints,
        ) {
          final double screenWidth =
              constraints.maxWidth;

          final bool isMobile =
              screenWidth < mobileBreakpoint;

          final bool isTablet =
              screenWidth >= mobileBreakpoint &&
                  screenWidth < tabletBreakpoint;

          final double horizontalPadding;

          if (isMobile) {
            horizontalPadding = 10;
          } else if (isTablet) {
            horizontalPadding = 20;
          } else if (screenWidth >= 1400) {
            horizontalPadding = 60;
          } else {
            horizontalPadding = 32;
          }

          return ListView(
            physics:
                const AlwaysScrollableScrollPhysics(),

            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              isMobile ? 14 : 26,
              horizontalPadding,
              34,
            ),

            children: [
              Center(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(
                    maxWidth: 1180,
                  ),

                  child: _driversPanel(
                    data,
                    isMobile: isMobile,
                    isTablet: isTablet,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ==========================================================================
  // DRIVERS PANEL
  // ==========================================================================

  Widget _driversPanel(
    HomeModel data, {
    required bool isMobile,
    required bool isTablet,
  }) {
    final standings = [
      ...data.driverStandings,
    ];

    // =========================================================================
    // ORDEN
    //
    // 1. Equipo alfabético.
    // 2. Dentro del mismo equipo: posición en campeonato.
    // =========================================================================

    standings.sort(
      (
        a,
        b,
      ) {
        final String teamA =
            a.constructor?.name
                    .trim()
                    .toLowerCase() ??
                '';

        final String teamB =
            b.constructor?.name
                    .trim()
                    .toLowerCase() ??
                '';

        final int teamComparison =
            teamA.compareTo(
          teamB,
        );

        if (teamComparison != 0) {
          return teamComparison;
        }

        return a.position.compareTo(
          b.position,
        );
      },
    );

    return Container(
      width: double.infinity,

      padding: EdgeInsets.fromLTRB(
        isMobile ? 10 : 22,
        isMobile ? 16 : 22,
        isMobile ? 10 : 22,
        isMobile ? 18 : 24,
      ),

      color: Colors.white,

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          // =================================================================
          // TITLE
          // =================================================================

          Text(
            'Drivers ${data.season.year}',

            style: TextStyle(
              color: colorGrisTexto,

              fontSize:
                  isMobile ? 25 : 30,

              height: 1,

              fontWeight:
                  FontWeight.w900,

              fontStyle:
                  FontStyle.italic,

              letterSpacing:
                  isMobile ? -0.4 : -0.8,
            ),
          ),

          SizedBox(
            height:
                isMobile ? 18 : 24,
          ),

          // =================================================================
          // DRIVERS
          // =================================================================

          ...List.generate(
            standings.length,
            (
              index,
            ) {
              final standing =
                  standings[index];

              final String currentTeam =
                  standing
                          .constructor
                          ?.name ??
                      'Sin equipo';

              final String? previousTeam =
                  index > 0
                      ? standings[index - 1]
                          .constructor
                          ?.name
                      : null;

              final bool startsNewTeam =
                  index == 0 ||
                      previousTeam !=
                          currentTeam;

              return Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [
                  // =========================================================
                  // TEAM GAP
                  // =========================================================

                  if (startsNewTeam &&
                      index != 0)
                    SizedBox(
                      height:
                          isMobile
                              ? 12
                              : 18,
                    ),

                  // =========================================================
                  // TEAM NAME
                  // =========================================================

                  if (startsNewTeam)
                    Padding(
                      padding:
                          EdgeInsets.only(
                        left:
                            isMobile
                                ? 2
                                : 4,
                        bottom:
                            isMobile
                                ? 6
                                : 8,
                      ),

                      child: Text(
                        currentTeam,

                        style: TextStyle(
                          color:
                              colorGrisTexto,

                          fontSize:
                              isMobile
                                  ? 15
                                  : 17,

                          height: 1,

                          fontWeight:
                              FontWeight
                                  .w800,
                        ),
                      ),
                    ),

                  // =========================================================
                  // DRIVER
                  // =========================================================

                  Padding(
                    padding:
                        EdgeInsets.only(
                      bottom:
                          isMobile
                              ? 6
                              : 8,
                    ),

                    child: Material(
                      color:
                          Colors.transparent,

                      borderRadius:
                          BorderRadius
                              .circular(
                        12,
                      ),

                      clipBehavior:
                          Clip.antiAlias,

                      child: InkWell(
                        borderRadius:
                            BorderRadius
                                .circular(
                          12,
                        ),

                        onTap: () {
                          Navigator.of(
                            context,
                          ).push(
                            MaterialPageRoute(
                              builder: (
                                context,
                              ) {
                                return DriverProfileScreen(
                                  driver:
                                      standing
                                          .driver,

                                  constructor:
                                      standing
                                          .constructor,

                                  position:
                                      standing
                                          .position,

                                  points:
                                      standing
                                          .points,

                                  seasonYear:
                                      data
                                          .season
                                          .year,
                                );
                              },
                            ),
                          );
                        },

                        child: _driverRow(
                          position:
                              standing
                                  .position,

                          name:
                              standing
                                  .driver
                                  .fullName,

                          team:
                              standing
                                  .constructor
                                  ?.name,

                          points:
                              standing
                                  .points,

                          driverNumber:
                              standing
                                  .driver
                                  .permanentNumber,

                          isMobile:
                              isMobile,

                          isTablet:
                              isTablet,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // DRIVER ROW
  // ==========================================================================

  Widget _driverRow({
    required int position,
    required String name,
    required num points,
    required String? team,
    required int? driverNumber,
    required bool isMobile,
    required bool isTablet,
  }) {
    final Color backgroundColor =
        _teamColor(
      team,
    );

    final bool darkBackground =
        _isDarkTeam(
      team,
    );

    final Color textColor =
        darkBackground
            ? Colors.white
            : const Color(
                0xFF161616,
              );

    final String surname =
        _getSurname(
      name,
    );

    final String? driverImage =
        _driverImagePath(
      surname,
    );

    final String? teamLogo =
        _teamLogoPath(
      team,
    );

    if (isMobile) {
      return _mobileDriverRow(
        position: position,
        name: name,
        team: team,
        points: points,
        driverNumber: driverNumber,
        textColor: textColor,
        backgroundColor:
            backgroundColor,
        teamLogo: teamLogo,
        driverImage:
            driverImage,
        surname: surname,
      );
    }

    return _desktopDriverRow(
      position: position,
      name: name,
      team: team,
      points: points,
      driverNumber: driverNumber,
      textColor: textColor,
      backgroundColor:
          backgroundColor,
      teamLogo: teamLogo,
      driverImage:
          driverImage,
      surname: surname,
      isTablet: isTablet,
    );
  }

  // ==========================================================================
  // DESKTOP / TABLET DRIVER ROW
  // ==========================================================================

  Widget _desktopDriverRow({
    required int position,
    required String name,
    required String? team,
    required num points,
    required int? driverNumber,
    required Color textColor,
    required Color backgroundColor,
    required String? teamLogo,
    required String? driverImage,
    required String surname,
    required bool isTablet,
  }) {
    final double rowHeight =
        isTablet ? 105 : 122;

    final double logoWidth =
        isTablet ? 65 : 82;

    final double logoSize =
        isTablet ? 36 : 45;

    final double numberWidth =
        isTablet ? 70 : 88;

    final double numberSize =
        isTablet ? 40 : 48;

    final double imageWidth =
        isTablet ? 125 : 160;

    final double nameSize =
        isTablet ? 17 : 20;

    final double teamSize =
        isTablet ? 12 : 14;

    return Container(
      width: double.infinity,
      height: rowHeight,

      decoration: BoxDecoration(
        color: backgroundColor,

        borderRadius:
            BorderRadius.circular(
          12,
        ),
      ),

      clipBehavior:
          Clip.antiAlias,

      child: Row(
        children: [
          // ===============================================================
          // TEAM LOGO
          // ===============================================================

          SizedBox(
            width: logoWidth,
            height: rowHeight,

            child: Center(
              child: _buildTeamLogo(
                teamLogo,
                size: logoSize,
              ),
            ),
          ),

          // ===============================================================
          // NUMBER
          // ===============================================================

          SizedBox(
            width: numberWidth,

            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,

                child: Text(
                  driverNumber != null
                      ? '$driverNumber'
                      : '$position',

                  style: TextStyle(
                    color: textColor,

                    fontSize:
                        numberSize,

                    height: 1,

                    fontWeight:
                        FontWeight
                            .w900,

                    letterSpacing:
                        -2,
                  ),
                ),
              ),
            ),
          ),

          // ===============================================================
          // DRIVER PHOTO
          // ===============================================================

          SizedBox(
            width: imageWidth,
            height: rowHeight,

            child: _driverPortrait(
              path: driverImage,
              surname: surname,
              isTablet: isTablet,
            ),
          ),

          SizedBox(
            width:
                isTablet ? 12 : 20,
          ),

          // ===============================================================
          // INFO
          // ===============================================================

          Expanded(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment
                      .center,

              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [
                Text(
                  name,

                  maxLines: 1,

                  overflow:
                      TextOverflow
                          .ellipsis,

                  style: TextStyle(
                    color:
                        textColor,

                    fontSize:
                        nameSize,

                    height: 1,

                    fontWeight:
                        FontWeight
                            .w900,
                  ),
                ),

                if (team != null) ...[
                  SizedBox(
                    height:
                        isTablet
                            ? 6
                            : 8,
                  ),

                  Text(
                    team,

                    maxLines: 1,

                    overflow:
                        TextOverflow
                            .ellipsis,

                    style: TextStyle(
                      color:
                          textColor
                              .withValues(
                        alpha:
                            0.86,
                      ),

                      fontSize:
                          teamSize,

                      fontWeight:
                          FontWeight
                              .w500,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // ===============================================================
          // POINTS
          // ===============================================================

          Padding(
            padding:
                EdgeInsets.only(
              right:
                  isTablet
                      ? 16
                      : 26,
            ),

            child: Text(
              '${_formatPoints(points)} pts',

              style: TextStyle(
                color: textColor,

                fontSize:
                    isTablet
                        ? 13
                        : 15,

                fontWeight:
                    FontWeight
                        .w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // MOBILE DRIVER ROW
  // ==========================================================================

  Widget _mobileDriverRow({
    required int position,
    required String name,
    required String? team,
    required num points,
    required int? driverNumber,
    required Color textColor,
    required Color backgroundColor,
    required String? teamLogo,
    required String? driverImage,
    required String surname,
  }) {
    return LayoutBuilder(
      builder: (
        context,
        constraints,
      ) {
        final double width =
            constraints.maxWidth;

        // Para móviles muy pequeños reducimos
        // un poco más los bloques laterales.
        final bool verySmall =
            width < 390;

        final double rowHeight =
            verySmall ? 94 : 104;

        final double logoWidth =
            verySmall ? 42 : 50;

        final double logoSize =
            verySmall ? 26 : 30;

        final double numberWidth =
            verySmall ? 46 : 54;

        final double imageWidth =
            verySmall ? 72 : 88;

        return Container(
          width: double.infinity,
          height: rowHeight,

          decoration: BoxDecoration(
            color: backgroundColor,

            borderRadius:
                BorderRadius.circular(
              12,
            ),
          ),

          clipBehavior:
              Clip.antiAlias,

          child: Row(
            children: [
              // =============================================================
              // LOGO
              // =============================================================

              SizedBox(
                width: logoWidth,

                child: Center(
                  child: _buildTeamLogo(
                    teamLogo,
                    size: logoSize,
                  ),
                ),
              ),

              // =============================================================
              // NUMBER
              // =============================================================

              SizedBox(
                width: numberWidth,

                child: FittedBox(
                  fit:
                      BoxFit.scaleDown,

                  child: Text(
                    driverNumber !=
                            null
                        ? '$driverNumber'
                        : '$position',

                    style:
                        TextStyle(
                      color:
                          textColor,

                      fontSize:
                          verySmall
                              ? 28
                              : 32,

                      height: 1,

                      fontWeight:
                          FontWeight
                              .w900,

                      letterSpacing:
                          -1.5,
                    ),
                  ),
                ),
              ),

              // =============================================================
              // PHOTO
              // =============================================================

              SizedBox(
                width: imageWidth,
                height: rowHeight,

                child:
                    _driverPortrait(
                  path:
                      driverImage,
                  surname:
                      surname,
                  isMobile: true,
                ),
              ),

              const SizedBox(
                width: 8,
              ),

              // =============================================================
              // INFO
              // =============================================================

              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets
                          .only(
                    right: 8,
                  ),

                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .center,

                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [
                      Text(
                        name,

                        maxLines: 2,

                        overflow:
                            TextOverflow
                                .ellipsis,

                        style:
                            TextStyle(
                          color:
                              textColor,

                          fontSize:
                              verySmall
                                  ? 12
                                  : 14,

                          height:
                              1.05,

                          fontWeight:
                              FontWeight
                                  .w800,
                        ),
                      ),

                      if (team !=
                          null) ...[
                        const SizedBox(
                          height: 5,
                        ),

                        Text(
                          team,

                          maxLines: 1,

                          overflow:
                              TextOverflow
                                  .ellipsis,

                          style:
                              TextStyle(
                            color:
                                textColor
                                    .withValues(
                              alpha:
                                  0.82,
                            ),

                            fontSize:
                                verySmall
                                    ? 9
                                    : 10,
                          ),
                        ),
                      ],

                      const SizedBox(
                        height: 5,
                      ),

                      Text(
                        '${_formatPoints(points)} pts',

                        style:
                            TextStyle(
                          color:
                              textColor,

                          fontSize:
                              verySmall
                                  ? 9
                                  : 10,

                          fontWeight:
                              FontWeight
                                  .w700,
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

  // ==========================================================================
  // DRIVER PORTRAIT
  //
  // PNG transparente:
  //
  // lib/assets/drivers/{apellido}.png
  //
  // BoxFit.contain:
  // - mantiene la transparencia
  // - evita recortes agresivos
  //
  // El zoom individual se controla con _driverImageScale().
  // ==========================================================================

  // ==========================================================================
// DRIVER PORTRAIT
//
// IMPORTANTE:
//
// El PNG original puede tener al piloto completo,
// pero esta zona funciona como una "ventana".
//
// BoxFit.cover + scale + offset permiten mostrar
// principalmente CABEZA + TORSO.
//
// El fondo transparente del PNG SE CONSERVA.
// ==========================================================================

Widget _driverPortrait({
  required String? path,
  required String surname,
  bool isMobile = false,
  bool isTablet = false,
}) {
  // Foto todavía no disponible.
  // Reservamos el espacio sin intentar cargar asset.
  if (path == null) {
    return const SizedBox.expand();
  }

  final double scale = _driverImageScale(
    surname,
    isMobile: isMobile,
    isTablet: isTablet,
  );

  final Offset offset = _driverImageOffset(
    surname,
    isMobile: isMobile,
    isTablet: isTablet,
  );

  return ClipRect(
    child: Transform.translate(
      offset: offset,
      child: Transform.scale(
        scale: scale,

        // El zoom se hace tomando la parte superior
        // del piloto como referencia.
        alignment: Alignment.topCenter,

        child: Image.asset(
          path,
          width: double.infinity,
          height: double.infinity,

          // IMPORTANTE:
          // Esto recupera el comportamiento anterior.
          //
          // La imagen llena la "ventana" y lo que
          // sobra queda recortado.
          fit: BoxFit.cover,

          // Priorizamos cabeza / parte superior.
          alignment: Alignment.topCenter,

          errorBuilder: (
            context,
            error,
            stackTrace,
          ) {
            return const SizedBox.expand();
          },
        ),
      ),
    ),
  );
}

  // ==========================================================================
  // DRIVER IMAGE SCALE
  //
  // Mayor valor = más grande.
  //
  // Como las imágenes son transparentes,
  // esto controla cuánto torso aparece.
  // ==========================================================================
// ==========================================================================
// DRIVER IMAGE SCALE
//
// Mayor valor = mayor zoom.
//
// Estos valores controlan cuánto se acerca la cámara
// a la cara/torso.
//
// Puedes modificar cada piloto individualmente.
// ==========================================================================

double _driverImageScale(
  String surname, {
  bool isMobile = false,
  bool isTablet = false,
}) {
  final String driver = surname.toLowerCase();

  // --------------------------------------------------------------------------
  // AJUSTE RESPONSIVE GENERAL
  //
  // En mobile la ventana es más estrecha, por lo que
  // necesitamos ligeramente menos zoom.
  // --------------------------------------------------------------------------

  double responsiveFactor = 1.0;

  if (isMobile) {
    responsiveFactor = 0.90;
  } else if (isTablet) {
    responsiveFactor = 0.95;
  }

  switch (driver) {
    case 'russell':
      return 1.35 * responsiveFactor;

    case 'antonelli':
      return 1.40 * responsiveFactor;

    case 'hamilton':
      return 1.38 * responsiveFactor;

    case 'leclerc':
      return 1.38 * responsiveFactor;

    case 'norris':
      return 1.38 * responsiveFactor;

    case 'piastri':
      return 1.38 * responsiveFactor;

    case 'verstappen':
      return 1.38 * responsiveFactor;

    default:
      return 1.38 * responsiveFactor;
  }
}

  // ==========================================================================
  // DRIVER IMAGE OFFSET
  //
  // Offset(X,Y)
  //
  // X negativo = izquierda
  // X positivo = derecha
  //
  // Y negativo = arriba
  // Y positivo = abajo
  // ==========================================================================

  // ==========================================================================
// DRIVER IMAGE OFFSET
//
// Permite corregir manualmente cada fotografía.
//
// Offset(X, Y)
//
// X negativo  = izquierda
// X positivo  = derecha
//
// Y negativo  = arriba
// Y positivo  = abajo
//
// Ejemplo:
//
// Offset(5, -8)
//
// mueve:
// 5 px a la derecha
// 8 px hacia arriba.
// ==========================================================================

Offset _driverImageOffset(
  String surname, {
  bool isMobile = false,
  bool isTablet = false,
}) {
  final String driver = surname.toLowerCase();

  switch (driver) {
    case 'russell':
      return const Offset(
        0,
        0,
      );

    case 'antonelli':
      return const Offset(
        0,
        0,
      );

    case 'hamilton':
      return const Offset(
        0,
        0,
      );

    case 'leclerc':
      return const Offset(
        0,
        0,
      );

    case 'norris':
      return const Offset(
        0,
        0,
      );

    case 'piastri':
      return const Offset(
        0,
        0,
      );

    default:
      return Offset.zero;
  }
} 

  // ==========================================================================
  // DRIVER IMAGE PATH
  // ==========================================================================

  String? _driverImagePath(
    String surname,
  ) {
    final String normalized =
        _normalizeAssetName(
      surname,
    );

    if (!_availableDriverPhotos.contains(
      normalized,
    )) {
      return null;
    }

    return 'lib/assets/drivers/$normalized.png';
  }

  // ==========================================================================
  // SURNAME
  // ==========================================================================

  String _getSurname(
    String fullName,
  ) {
    final parts =
        fullName
            .trim()
            .split(
              RegExp(
                r'\s+',
              ),
            );

    if (parts.isEmpty) {
      return fullName;
    }

    return parts.last;
  }

  // ==========================================================================
  // NORMALIZE
  // ==========================================================================

  String _normalizeAssetName(
    String value,
  ) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n')
        .replaceAll(
          RegExp(
            r'[^a-z0-9]',
          ),
          '',
        );
  }

  // ==========================================================================
  // TEAM LOGO
  // ==========================================================================

  Widget _buildTeamLogo(
    String? path, {
    double size = 42,
  }) {
    if (path == null) {
      return SizedBox(
        width: size,
        height: size,
      );
    }

    return Image.asset(
      path,

      width: size,
      height: size,

      fit: BoxFit.contain,

      errorBuilder: (
        context,
        error,
        stackTrace,
      ) {
        return SizedBox(
          width: size,
          height: size,
        );
      },
    );
  }

  // ==========================================================================
  // TEAM LOGO PATH
  // ==========================================================================

  String? _teamLogoPath(
    String? team,
  ) {
    final String value =
        team
                ?.trim()
                .toLowerCase() ??
            '';

    String? assetName;

    if (value.contains(
      'mercedes',
    )) {
      assetName =
          'mercedes';
    } else if (value.contains(
      'ferrari',
    )) {
      assetName =
          'ferrari';
    } else if (value.contains(
      'mclaren',
    )) {
      assetName =
          'mclaren';
    } else if (value.contains(
      'red bull',
    )) {
      assetName =
          'redbull';
    } else if (value.contains(
      'aston',
    )) {
      assetName =
          'astonmartin';
    } else if (value.contains(
      'williams',
    )) {
      assetName =
          'williams';
    } else if (value.contains(
      'alpine',
    )) {
      assetName =
          'alpine';
    } else if (value.contains(
      'haas',
    )) {
      assetName =
          'haas';
    } else if (value.contains(
      'racing bulls',
    )) {
      assetName =
          'racingbulls';
    } else if (
        value.contains(
          'audi',
        ) ||
        value.contains(
          'sauber',
        )) {
      assetName =
          'audi';
    } else if (value.contains(
      'cadillac',
    )) {
      assetName =
          'cadillac';
    }

    if (assetName == null) {
      return null;
    }

    if (!_availableTeamLogos.contains(
      assetName,
    )) {
      return null;
    }

    return 'lib/assets/logo/$assetName.png';
  }

  // ==========================================================================
  // TEAM COLOR
  // ==========================================================================

  Color _teamColor(
    String? team,
  ) {
    final String value =
        team?.toLowerCase() ??
            '';

    if (value.contains(
      'mercedes',
    )) {
      return colorMercedes;
    }

    if (value.contains(
      'ferrari',
    )) {
      return colorFerrari;
    }

    if (value.contains(
      'mclaren',
    )) {
      return colorMcLaren;
    }

    if (value.contains(
      'red bull',
    )) {
      return colorRedBull;
    }

    if (value.contains(
      'aston',
    )) {
      return colorAstonMartin;
    }

    if (value.contains(
      'williams',
    )) {
      return colorWilliams;
    }

    if (value.contains(
      'alpine',
    )) {
      return colorAlpine;
    }

    if (value.contains(
      'haas',
    )) {
      return colorHaas;
    }

    if (value.contains(
      'racing bulls',
    )) {
      return colorRacingBulls;
    }

    if (
        value.contains(
          'audi',
        ) ||
        value.contains(
          'sauber',
        )) {
      return colorAudi;
    }

    if (value.contains(
      'cadillac',
    )) {
      return colorCadillac;
    }

    return const Color(
      0xFFE1E1E1,
    );
  }

  // ==========================================================================
  // DARK TEAM
  // ==========================================================================

  bool _isDarkTeam(
    String? team,
  ) {
    final String value =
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
  // NAVIGATION
  // ==========================================================================

  void _replaceWith(
    Widget screen,
  ) {
    Navigator.of(
      context,
    ).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            screen,
      ),
    );
  }

  // ==========================================================================
  // HISTORY TEMP
  // ==========================================================================

  void _showHistoryPending() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      const SnackBar(
        content: Text(
          'History se conectará en el paso 7',
        ),
      ),
    );
  }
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