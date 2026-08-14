import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/home_model.dart';
import '../services/api_service.dart';
import '../widgets/top_navigation_bar.dart';

import './DriversScreen.dart';
import './HomeScreen.dart';

class SeasonsScreen extends StatefulWidget {
  const SeasonsScreen({
    super.key,
  });

  @override
  State<SeasonsScreen> createState() => _SeasonsScreenState();
}

class _SeasonsScreenState extends State<SeasonsScreen> {
  // ==========================================================================
  // COLORS
  // ==========================================================================

  static const Color colorGrisFondo = Color(0xFFEFEFEF);
  static const Color colorGrisTexto = Color(0xFF383838);
  static const Color colorRojo = Color(0xFFFF0000);
  static const Color colorTemporadaActual = Color(0xFF393939);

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
              activeSection: AppSection.seasons,

              onHome: () {
                _replaceWith(
                  const HomeScreen(),
                );
              },

              onDrivers: () {
                _replaceWith(
                  const DriversScreen(),
                );
              },

              onSeasons: () {
                // Ya estamos en Seasons.
              },

              onHistory: _showHistoryPending,
            ),

            // =================================================================
            // CONTENT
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

    if (data == null) {
      return const Center(
        child: Text(
          'Temporadas no disponibles',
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
          final double width =
              constraints.maxWidth;

          final bool isMobile =
              width < 650;

          final bool isTablet =
              width >= 650 &&
                  width < 1000;

          final double horizontalPadding;

          if (isMobile) {
            horizontalPadding = 16;
          } else if (isTablet) {
            horizontalPadding = 24;
          } else {
            horizontalPadding = 28;
          }

          return ListView(
            physics:
                const AlwaysScrollableScrollPhysics(),

            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              isMobile ? 18 : 20,
              horizontalPadding,
              32,
            ),

            children: [
              Center(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(
                    maxWidth: 1200,
                  ),

                  child: _buildSeasonContent(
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
  // SEASON CONTENT
  // ==========================================================================

  Widget _buildSeasonContent(
    HomeModel data, {
    required bool isMobile,
    required bool isTablet,
  }) {
    final int currentYear =
        data.season.year;

    // =========================================================================
    // TEMPORADAS TEMPORALES
    //
    // Por ahora generamos algunos años anteriores a partir
    // de la temporada actual.
    //
    // Cuando exista endpoint:
    //
    // GET /api/seasons
    //
    // reemplazaremos esto por los años reales.
    // =========================================================================

    final List<int> previousYears = [
      currentYear - 1,
      currentYear - 2,
      currentYear - 3,
    ];

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        // ===================================================================
        // TITLE
        // ===================================================================

        Padding(
          padding: EdgeInsets.only(
            left: isMobile ? 6 : 8,
          ),

          child: Text(
            'SEASONS',

            style:
                GoogleFonts.dotGothic16(
              color:
                  colorGrisTexto,

              fontSize:
                  isMobile
                      ? 34
                      : 46,

              height: 1,

              fontWeight:
                  FontWeight.w400,

              letterSpacing:
                  -2,
            ),
          ),
        ),

        SizedBox(
          height:
              isMobile ? 14 : 12,
        ),

        // ===================================================================
        // CURRENT SEASON
        // ===================================================================

        _buildCurrentSeason(
          year: currentYear,
          isMobile: isMobile,
          isTablet: isTablet,
        ),

        SizedBox(
          height:
              isMobile ? 12 : 10,
        ),

        // ===================================================================
        // PREVIOUS SEASONS
        // ===================================================================

        ...previousYears.map(
          (
            year,
          ) {
            return Padding(
              padding:
                  const EdgeInsets.only(
                bottom: 10,
              ),

              child: _buildPreviousSeason(
                year: year,
                isMobile:
                    isMobile,
                isTablet:
                    isTablet,
              ),
            );
          },
        ),
      ],
    );
  }

  // ==========================================================================
  // CURRENT SEASON
  // ==========================================================================

  Widget _buildCurrentSeason({
    required int year,
    required bool isMobile,
    required bool isTablet,
  }) {
    final double height;

    if (isMobile) {
      height = 105;
    } else if (isTablet) {
      height = 118;
    } else {
      height = 128;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          _openSeason(
            year,
          );
        },

        child: Container(
          width: double.infinity,
          height: height,

          color:
              colorTemporadaActual,

          padding:
              EdgeInsets.symmetric(
            horizontal:
                isMobile
                    ? 22
                    : 32,
          ),

          alignment:
              Alignment.centerLeft,

          child: Text(
            '$year',

            style:
                GoogleFonts.dotGothic16(
              color:
                  Colors.white,

              fontSize:
                  isMobile
                      ? 42
                      : 58,

              height: 1,

              fontWeight:
                  FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // PREVIOUS SEASON
  // ==========================================================================

  Widget _buildPreviousSeason({
    required int year,
    required bool isMobile,
    required bool isTablet,
  }) {
    final double width;

    if (isMobile) {
      width = 150;
    } else if (isTablet) {
      width = 175;
    } else {
      width = 180;
    }

    final double height;

    if (isMobile) {
      height = 46;
    } else {
      height = 44;
    }

    return Material(
      color: Colors.transparent,

      child: InkWell(
        onTap: () {
          _openSeason(
            year,
          );
        },

        child: Container(
          width: width,
          height: height,

          color:
              colorRojo,

          alignment:
              Alignment.center,

          child: Text(
            '$year',

            style:
                GoogleFonts.dotGothic16(
              color:
                  Colors.white,

              fontSize:
                  isMobile
                      ? 30
                      : 34,

              height: 1,

              fontWeight:
                  FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // OPEN SEASON
  //
  // TEMPORAL:
  //
  // Todavía no conectamos el detalle.
  //
  // Después aquí navegaremos hacia:
  //
  // SeasonDetailScreen(year: year)
  // ==========================================================================

  void _openSeason(
    int year,
  ) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        content: Text(
          'Temporada $year',
        ),
      ),
    );
  }

  // ==========================================================================
  // NAVIGATION
  // ==========================================================================

  void _replaceWith(
    Widget screen,
  ) {
    Navigator.of(context)
        .pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            screen,
      ),
    );
  }

  // ==========================================================================
  // HISTORY TEMPORAL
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