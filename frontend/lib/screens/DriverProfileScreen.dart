import 'package:flutter/material.dart';

import '../models/driver_profile_model.dart';
import '../models/home_model.dart';
import '../responsive/app_breakpoints.dart';
import '../services/api_service.dart';

import 'DriverHistoryScreen.dart';
import 'SeasonDetailScreen.dart';
import 'TeamProfileScreen.dart';
import '../widgets/back_button_widget.dart';

class DriverProfileScreen extends StatelessWidget {
  final DriverSummaryModel driver;
  final ConstructorSummaryModel? constructor;
  final int? position;
  final double? points;
  final int seasonYear;

  const DriverProfileScreen({
    super.key,
    required this.driver,
    this.constructor,
    this.position,
    this.points,
    required this.seasonYear,
  });

  // ==========================================================================
  // COLORES
  // ==========================================================================

  static const Color colorBorde = Color(0xFF24002C);
  static const Color colorGrisFondo = Color(0xFFEFEFEF);
  static const Color colorGrisTexto = Color(0xFF383838);
  static const Color colorMercedes = Color(0xFF10BDB7);

  // ==========================================================================
  // BUILD PRINCIPAL
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final nameParts = _splitDriverName(driver.fullName);

    final firstNames = nameParts.$1;
    final lastName = nameParts.$2;

    final teamColor = _teamColor(
      constructor?.name,
    );

    return Scaffold(
      backgroundColor: colorGrisFondo,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            if (AppBreakpoints.isMobile(width)) {
              return _buildMobile(
                context,
                firstNames,
                lastName,
                teamColor,
              );
            }

            if (AppBreakpoints.isTablet(width)) {
              return _buildTablet(
                context,
                firstNames,
                lastName,
                teamColor,
              );
            }

            return _buildDesktop(
              context,
              firstNames,
              lastName,
              teamColor,
            );
          },
        ),
      ),
    );
  }

  // ==========================================================================
  // DESKTOP >= 1100
  // ==========================================================================

  Widget _buildDesktop(
    BuildContext context,
    String firstNames,
    String lastName,
    Color teamColor,
  ) {
    return Container(
        width: double.infinity,
        height: double.infinity,
        color: colorGrisFondo,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            final horizontalPadding = _clamp(
              width * 0.025,
              24,
              52,
            );

            final verticalPadding = _clamp(
              height * 0.025,
              18,
              32,
            );

            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ==========================================================
                // LADO IZQUIERDO
                // ==========================================================

                Expanded(
                  flex: 68,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      verticalPadding,
                      18,
                      20,
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // ==================================================
                        // BOTÓN DRIVERS
                        // ==================================================

                        Positioned(
                          left: 0,
                          top: 0,
                          child: const BackButtonWidget(
                            label: 'Drivers',
                          ),
                        ),

                        // ==================================================
                        // CONTENIDO
                        // ==================================================

                        Positioned.fill(
                          child: Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.stretch,
                            children: [
                              // ============================================
                              // APELLIDO VERTICAL
                              // ============================================

                              SizedBox(
                                width: _clamp(
                                  width * 0.075,
                                  92,
                                  125,
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: _buildVerticalLastName(
                                    lastName,
                                    height,
                                    teamColor,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 18),

                              // ============================================
                              // CONTENIDO PRINCIPAL SCROLLEABLE
                              // ============================================

                              Expanded(
                                child: Scrollbar(
                                  thumbVisibility: false,
                                  child: SingleChildScrollView(
                                    physics:
                                        const ClampingScrollPhysics(),
                                    padding: const EdgeInsets.only(
                                      bottom: 30,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // =================================
                                        // LOGO EQUIPO
                                        // =================================

                                        SizedBox(
                                          width: double.infinity,
                                          child: Align(
                                            alignment: Alignment.center,
                                            child: _buildTeamHeader(
                                              width: _clamp(
                                                width * 0.15,
                                                150,
                                                220,
                                              ),
                                              height: _clamp(
                                                height * 0.13,
                                                85,
                                                130,
                                              ),
                                            ),
                                          ),
                                        ),

                                        SizedBox(
                                          height: _clamp(
                                            height * 0.055,
                                            30,
                                            55,
                                          ),
                                        ),

                                        // =================================
                                        // NÚMERO + NOMBRE
                                        // =================================

                                        _buildDriverName(
                                          firstNames,
                                          lastName,
                                          teamColor,
                                          numberSize: _clamp(
                                            width * 0.100,
                                            85,
                                            135,
                                          ),
                                          firstNameSize: _clamp(
                                            width * 0.068,
                                            46,
                                            68,
                                          ),
                                          lastNameSize: _clamp(
                                            width * 0.08,
                                            52,
                                            78,
                                          ),
                                        ),

                                        SizedBox(
                                          height: _clamp(
                                            height * 0.075,
                                            45,
                                            80,
                                          ),
                                        ),

                                        // =================================
                                        // TEMPORADA
                                        // =================================

                                        ConstrainedBox(
                                          constraints:
                                              const BoxConstraints(
                                            maxWidth: 850,
                                          ),
                                          child: _buildSeasonCard(
                                            context,
                                            teamColor,
                                          ),
                                        ),

                                        SizedBox(
                                          height: _clamp(
                                            height * 0.03,
                                            18,
                                            30,
                                          ),
                                        ),

                                        // =================================
                                        // HISTÓRICO
                                        // =================================

                                        ConstrainedBox(
                                          constraints:
                                              const BoxConstraints(
                                            maxWidth: 850,
                                          ),
                                          child: _buildHistoryCard(
                                            context,
                                          ),
                                        ),

                                        const SizedBox(height: 30),

                                        _buildNationalityStripe(),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ==========================================================
                // LADO DERECHO
                // ==========================================================

                Expanded(
                  flex: 32,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      8,
                      _clamp(
                        height * 0.03,
                        20,
                        34,
                      ),
                      _clamp(
                        width * 0.02,
                        18,
                        34,
                      ),
                      0,
                    ),
                    child: _buildDriverVisual(
                      teamColor,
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
  // TABLET 700 - 1099
  // ==========================================================================

  Widget _buildTablet(
    BuildContext context,
    String firstNames,
    String lastName,
    Color teamColor,
  ) {
    return Padding(
      padding: const EdgeInsets.all(7),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: colorGrisFondo,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 58,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      22,
                      22,
                      14,
                      24,
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: BackButtonWidget(
                                  label: 'Drivers',
                                ),
                              ),

                              _buildTeamHeader(
                                width: _clamp(
                                  width * 0.17,
                                  110,
                                  150,
                                ),
                                height: 90,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        _buildDriverName(
                          firstNames,
                          lastName,
                          teamColor,
                          numberSize: _clamp(
                            width * 0.10,
                            72,
                            92,
                          ),
                          firstNameSize: _clamp(
                            width * 0.055,
                            40,
                            52,
                          ),
                          lastNameSize: _clamp(
                            width * 0.065,
                            48,
                            62,
                          ),
                        ),

                        const SizedBox(height: 32),

                        _buildSeasonCard(
                          context,
                          teamColor,
                        ),

                        const SizedBox(height: 18),

                        _buildHistoryCard(
                          context,
                        ),

                        const SizedBox(height: 22),

                        _buildNationalityStripe(),
                      ],
                    ),
                  ),
                ),

                Expanded(
                  flex: 42,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      8,
                      22,
                      18,
                      0,
                    ),
                    child: _buildDriverVisual(
                      teamColor,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ==========================================================================
  // MOBILE < 700
  // ==========================================================================

  Widget _buildMobile(
    BuildContext context,
    String firstNames,
    String lastName,
    Color teamColor,
  ) {
    return Container(
      width: double.infinity,
      color: colorGrisFondo,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          18,
          18,
          18,
          26,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: BackButtonWidget(
                      label: 'Drivers',
                    ),
                  ),

                  _buildTeamHeader(
                    width: 110,
                    height: 68,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            _buildDriverName(
              firstNames,
              lastName,
              teamColor,
              numberSize: 70,
              firstNameSize: 38,
              lastNameSize: 44,
            ),

            const SizedBox(height: 22),

            AspectRatio(
              aspectRatio: 0.72,
              child: _buildDriverVisual(
                teamColor,
              ),
            ),

            const SizedBox(height: 20),

            _buildSeasonCard(
              context,
              teamColor,
            ),

            const SizedBox(height: 16),

            _buildHistoryCard(
              context,
            ),

            const SizedBox(height: 18),

            _buildNationalityStripe(),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // BOTÓN VOLVER
  // Se utiliza BackButtonWidget directamente en Desktop, Tablet y Mobile.
  // Por defecto hace Navigator.pop(context).
  // ==========================================================================

  // ==========================================================================
  // LOGO EQUIPO
  // ==========================================================================

  Widget _buildTeamHeader({
    required double width,
    required double height,
  }) {
    return _buildTeamLogo(
      width: width,
      height: height,
    );
  }

  Widget _buildTeamLogo({
    required double width,
    required double height,
  }) {
    final asset = _teamLogoAsset(
      constructor?.name,
    );

    if (asset == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: width,
      height: height,
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
        alignment: Alignment.center,
        errorBuilder: (
          context,
          error,
          stackTrace,
        ) {
          debugPrint(
            'ERROR TEAM LOGO: $error',
          );

          return const SizedBox.shrink();
        },
      ),
    );
  }

  // ==========================================================================
  // APELLIDO VERTICAL + CÓDIGO
  // ==========================================================================

  Widget _buildVerticalLastName(
    String lastName,
    double screenHeight,
    Color teamColor,
  ) {
    final driverCode =
        driver.code?.trim().toUpperCase() ?? '';

    return SizedBox(
      width: 105,
      height: screenHeight * 0.62,
      child: Center(
        child: RotatedBox(
          quarterTurns: 1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Text(
                  lastName.toUpperCase(),
                  maxLines: 1,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: colorGrisTexto,
                    fontSize: 500,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),

                if (driverCode.isNotEmpty)
                  Transform.translate(
                    offset: const Offset(
                      0,
                      -18,
                    ),
                    child: Text(
                      driverCode,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: teamColor,
                        fontSize: 500,
                        height: 1,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // NÚMERO + NOMBRE
  // ==========================================================================

  Widget _buildDriverName(
    String firstNames,
    String lastName,
    Color teamColor, {
    required double numberSize,
    required double firstNameSize,
    required double lastNameSize,
  }) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            driver.permanentNumber
                    ?.toString() ??
                '-',
            style: TextStyle(
              fontFamily: 'Inter',
              color: teamColor,
              fontSize: numberSize,
              height: 1,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: -4,
            ),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  firstNames,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: colorGrisTexto,
                    fontSize: firstNameSize,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    letterSpacing: -2,
                  ),
                ),
              ),

              const SizedBox(height: 2),

              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  lastName,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: teamColor,
                    fontSize: lastNameSize,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    letterSpacing: -2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // CARD TEMPORADA
  // ==========================================================================

  Widget _buildSeasonCard(
    BuildContext context,
    Color teamColor,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        SeasonDetailScreen(
                      year: seasonYear,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  11,
                  14,
                  8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Temporada actual · $seasonYear',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          color: colorGrisTexto,
                          fontSize: 19,
                          height: 1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: colorGrisTexto,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFF777777),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(
              28,
              14,
              20,
              16,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                _buildTeamSeasonRow(
                  context,
                  teamColor,
                ),

                const SizedBox(height: 10),

                _seasonText(
                  'Posición',
                  position != null
                      ? '#$position'
                      : 'No disponible',
                ),

                const SizedBox(height: 10),

                _seasonText(
                  'Puntos',
                  points != null
                      ? _formatPoints(points!)
                      : 'No disponible',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // EQUIPO
  // ==========================================================================

  Widget _buildTeamSeasonRow(
    BuildContext context,
    Color teamColor,
  ) {
    return Wrap(
      crossAxisAlignment:
          WrapCrossAlignment.center,
      children: [
        const Text(
          'Equipo: ',
          style: TextStyle(
            fontFamily: 'Inter',
            color: colorGrisTexto,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),

        if (constructor != null)
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius:
                  BorderRadius.circular(4),
              onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          TeamProfileScreen(
                        constructorId:
                            constructor!.id,
                        year: 2026,
                      ),
                    ),
                  );
                },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 2,
                  vertical: 2,
                ),
                child: Text(
                  constructor!.name,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: teamColor,
                    fontSize: 15,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),
              ),
            ),
          )
        else
          const Text(
            'No disponible',
            style: TextStyle(
              fontFamily: 'Inter',
              color: colorGrisTexto,
              fontSize: 15,
              fontWeight: FontWeight.w400,
            ),
          ),
      ],
    );
  }

  Widget _seasonText(
    String label,
    String value,
  ) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(
              fontFamily: 'Inter',
              color: colorGrisTexto,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(
              fontFamily: 'Inter',
              color: colorGrisTexto,
              fontSize: 15,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // HISTÓRICO
  // ==========================================================================

  Widget _buildHistoryCard(
    BuildContext context,
  ) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  DriverHistoryScreen(
                driver: driver,
              ),
            ),
          );
        },
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(
            minHeight: 120,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  11,
                  14,
                  8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Histórico',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: colorGrisTexto,
                          fontSize: 18,
                          height: 1,
                          fontWeight:
                              FontWeight.w800,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: colorGrisTexto,
                      size: 20,
                    ),
                  ],
                ),
              ),

              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFF777777),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  14,
                ),
                child: FutureBuilder<DriverProfileModel>(
                  future: ApiService.getDriverProfile(
                    driverId: driver.id,
                  ),
                  builder: (context, snapshot) {
                    final career = snapshot.data?.career;

                    final totalSeasons =
                        snapshot.data?.totalSeasons ?? 0;
                    final totalGrandPrix =
                        career?.starts ?? 0;
                    final totalWins =
                        career?.wins ?? 0;
                    final totalPodiums =
                        career?.podiums ?? 0;

                    return LayoutBuilder(
                      builder:
                          (context, constraints) {
                        final compact =
                            constraints.maxWidth <
                                500;

                        if (compact) {
                          return Wrap(
                            spacing: 28,
                            runSpacing: 16,
                            children: [
                              _historyPreviewStat(
                                'Temporadas',
                                totalSeasons.toString(),
                              ),
                              _historyPreviewStat(
                                'GP',
                                totalGrandPrix.toString(),
                              ),
                              _historyPreviewStat(
                                'Victorias',
                                totalWins.toString(),
                              ),
                              _historyPreviewStat(
                                'Podios',
                                totalPodiums.toString(),
                              ),
                            ],
                          );
                        }

                        return Row(
                          children: [
                            Expanded(
                              child:
                                  _historyPreviewStat(
                                'Temporadas',
                                totalSeasons.toString(),
                              ),
                            ),
                            Expanded(
                              child:
                                  _historyPreviewStat(
                                'GP',
                                totalGrandPrix.toString(),
                              ),
                            ),
                            Expanded(
                              child:
                                  _historyPreviewStat(
                                'Victorias',
                                totalWins.toString(),
                              ),
                            ),
                            Expanded(
                              child:
                                  _historyPreviewStat(
                                'Podios',
                                totalPodiums.toString(),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _historyPreviewStat(
    String label,
    String value,
  ) {
    return SizedBox(
      width: 100,
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              color: Color(0xFF777777),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Inter',
              color: colorGrisTexto,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // IMAGEN PILOTO
  // ==========================================================================

  Widget _buildDriverVisual(
    Color teamColor,
  ) {
    final String? asset = _driverImageAsset(
      driver.fullName,
    );

    if (asset == null) {
      return Container(
        color: Colors.white,
        alignment: Alignment.center,
        child: Icon(
          Icons.person,
          size: 150,
          color: teamColor.withValues(
            alpha: 0.3,
          ),
        ),
      );
    }

    return ClipRect(
      child: Image.asset(
        asset,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        alignment: const Alignment(
          0,
          -1,
        ),
        errorBuilder: (
          context,
          error,
          stackTrace,
        ) {
          debugPrint(
            'ERROR DRIVER IMAGE: $error',
          );

          return Container(
            color: Colors.white,
            alignment: Alignment.center,
            child: Icon(
              Icons.person,
              size: 150,
              color: teamColor.withValues(
                alpha: 0.3,
              ),
            ),
          );
        },
      ),
    );
  }

  // ==========================================================================
  // NACIONALIDAD
  // ==========================================================================

  Widget _buildNationalityStripe() {
    final colors = _nationalityColors(
      driver.nationality,
    );

    return SizedBox(
      width: 78,
      height: 20,
      child: Row(
        children: colors
            .map(
              (color) => Expanded(
                child: Container(
                  color: color,
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  // ==========================================================================
  // HELPERS
  // ==========================================================================

  (String, String) _splitDriverName(
    String fullName,
  ) {
    final parts = fullName
        .trim()
        .split(
          RegExp(r'\s+'),
        );

    if (parts.length <= 1) {
      return (
        '',
        fullName,
      );
    }

    final lastName = parts.last;

    final firstNames = parts
        .sublist(
          0,
          parts.length - 1,
        )
        .join(' ');

    return (
      firstNames,
      lastName,
    );
  }

  // Solo estos pilotos tienen foto subida todavía.
  // Para el resto devolvemos null y evitamos que Image.asset
  // intente cargar un archivo que no existe.
  static const Set<String> _availableDriverPhotos = {
    'antonelli',
    'hamilton',
    'leclerc',
    'norris',
    'piastri',
    'russell',
  };

  String? _driverImageAsset(
    String fullName,
  ) {
    final parts = fullName
        .trim()
        .split(
          RegExp(r'\s+'),
        );

    if (parts.isEmpty ||
        (parts.length == 1 &&
            parts.first.isEmpty)) {
      return null;
    }

    final lastName = _normalizeAssetName(
      parts.last,
    );

    if (!_availableDriverPhotos.contains(lastName)) {
      return null;
    }

    return 'lib/assets/drivers/${lastName}F.png';
  }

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
          RegExp(r'[^a-z0-9]'),
          '',
        );
  }

  String? _teamLogoAsset(
    String? team,
  ) {
    final value =
        team?.trim().toLowerCase() ?? '';

    if (value.isEmpty) {
      return null;
    }

    const teamAssets =
        <String, String>{
      'mercedes': 'mercedes',
      'ferrari': 'ferrari',
      'mclaren': 'mclaren',
      'red bull': 'red_bull',
      'aston martin': 'aston_martin',
      'williams': 'williams',
      'alpine': 'alpine',
      'haas': 'haas',
      'audi': 'audi',
      'cadillac': 'cadillac',
    };

    for (final entry in teamAssets.entries) {
      if (value.contains(entry.key)) {
        return 'lib/assets/teams/${entry.value}.png';
      }
    }

    return null;
  }

  List<Color> _nationalityColors(
    String? nationality,
  ) {
    final value =
        nationality?.trim().toLowerCase() ??
            '';

    if (value.contains('british') ||
        value.contains(
          'united kingdom',
        )) {
      return const [
        Color(0xFF012169),
        Colors.white,
        Color(0xFFC8102E),
      ];
    }

    if (value.contains('italian') ||
        value.contains('italy')) {
      return const [
        Color(0xFF009246),
        Colors.white,
        Color(0xFFCE2B37),
      ];
    }

    if (value.contains('monegasque') ||
        value.contains('monaco')) {
      return const [
        Color(0xFFCE1126),
        Colors.white,
      ];
    }

    if (value.contains('dutch') ||
        value.contains('netherlands')) {
      return const [
        Color(0xFFAE1C28),
        Colors.white,
        Color(0xFF21468B),
      ];
    }

    if (value.contains('spanish') ||
        value.contains('spain')) {
      return const [
        Color(0xFFAA151B),
        Color(0xFFF1BF00),
        Color(0xFFAA151B),
      ];
    }

    if (value.contains('canadian') ||
        value.contains('canada')) {
      return const [
        Color(0xFFD80621),
        Colors.white,
        Color(0xFFD80621),
      ];
    }

    if (value.contains('australian') ||
        value.contains('australia')) {
      return const [
        Color(0xFF012169),
        Colors.white,
        Color(0xFFC8102E),
      ];
    }

    return const [
      Color(0xFF444444),
      Colors.white,
      Color(0xFFAAAAAA),
    ];
  }

  // ==========================================================================
  // COLOR EQUIPO
  // ==========================================================================

  Color _teamColor(
    String? team,
  ) {
    final value =
        team?.toLowerCase() ?? '';

    if (value.contains('mercedes')) {
      return colorMercedes;
    }

    if (value.contains('ferrari')) {
      return const Color(
        0xFFFF0800,
      );
    }

    if (value.contains('mclaren')) {
      return const Color(
        0xFFFF8700,
      );
    }

    if (value.contains('red bull')) {
      return const Color(
        0xFF3671C6,
      );
    }

    if (value.contains('aston')) {
      return const Color(
        0xFF229971,
      );
    }

    if (value.contains('williams')) {
      return const Color(
        0xFF64C4FF,
      );
    }

    if (value.contains('alpine')) {
      return const Color(
        0xFFFF87BC,
      );
    }

    if (value.contains('haas')) {
      return const Color(
        0xFFB6BABD,
      );
    }

    if (value.contains('audi')) {
      return const Color(
        0xFFBB0A30,
      );
    }

    if (value.contains('cadillac')) {
      return const Color(
        0xFF6E6E6E,
      );
    }

    return colorGrisTexto;
  }

  // ==========================================================================
  // CLAMP
  // ==========================================================================

  double _clamp(
    double value,
    double min,
    double max,
  ) {
    return value
        .clamp(
          min,
          max,
        )
        .toDouble();
  }
}

// ============================================================================
// FORMATEAR PUNTOS
// ============================================================================

String _formatPoints(
  num points,
) {
  if (points % 1 == 0) {
    return points.toInt().toString();
  }

  return points.toString();
}