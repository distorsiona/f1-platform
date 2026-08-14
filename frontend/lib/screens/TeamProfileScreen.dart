import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/team_profile_model.dart';
import '../services/api_service.dart';
import '../widgets/back_button_widget.dart';

class TeamProfileScreen extends StatefulWidget {
  final String constructorId;
  final int year;

  final void Function(TeamDriverModel driver)? onDriverTap;
  final VoidCallback? onTeamHistoryTap;

  const TeamProfileScreen({
    super.key,
    required this.constructorId,
    this.year = 2026,
    this.onDriverTap,
    this.onTeamHistoryTap,
  });

  @override
  State<TeamProfileScreen> createState() =>
      _TeamProfileScreenState();
}

class _TeamProfileScreenState extends State<TeamProfileScreen> {
  // ===========================================================================
  // COLORES
  // ===========================================================================

  static const Color colorFondo = Color(0xFFEFEFEF);
  static const Color colorOscuro = Color(0xFF393939);
  static const Color colorCeleste = Color(0xFF03BFB5);
  static const Color colorGris = Color(0xFF949398);
  static const Color colorCard = Color(0xFFD9D9D9);

  // ===========================================================================
  // REGLAMENTO 2026
  // ===========================================================================

  static const String regulations2026Url =
      'https://www-formula1-com.translate.goog/'
      'en/latest/article/'
      'fia-unveils-formula-1-regulations-for-2026-and-beyond-featuring-more-agile.'
      '75qJiYOHXgeJqsVQtDr2UB'
      '?_x_tr_sl=en'
      '&_x_tr_tl=es'
      '&_x_tr_hl=es'
      '&_x_tr_pto=sge'
      '&_x_tr_hist=true';

  // ===========================================================================
  // STATE
  // ===========================================================================

  bool _loading = true;
  String? _error;
  TeamProfileModel? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void didUpdateWidget(
    covariant TeamProfileScreen oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.constructorId != widget.constructorId ||
        oldWidget.year != widget.year) {
      _loadProfile();
    }
  }

  // ===========================================================================
  // API
  // ===========================================================================

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final profile = await ApiService.getTeamProfile(
        constructorId: widget.constructorId,
        year: widget.year,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _profile = profile;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorFondo,
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
          color: colorCeleste,
        ),
      );
    }

    if (_error != null) {
      return _buildError();
    }

    final profile = _profile;

    if (profile == null) {
      return _buildError();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        // ---------------------------------------------------------------------
        // MOBILE
        // ---------------------------------------------------------------------

        if (width < 700) {
          return _buildMobile(
            context,
            profile,
          );
        }

        // ---------------------------------------------------------------------
        // TABLET / VENTANA VERTICAL
        //
        // Aunque haya bastante ancho, si la ventana está muy vertical
        // evitamos intentar meter el mockup desktop.
        // ---------------------------------------------------------------------

        final aspectRatio = height > 0 ? width / height : 1.0;

        if (width < 900 || aspectRatio < 1.25) {
          return _buildTablet(
            context,
            profile,
          );
        }

        // ---------------------------------------------------------------------
        // DESKTOP
        // ---------------------------------------------------------------------

        return _buildDesktop(
          context,
          profile,
          constraints,
        );
      },
    );
  }

  // ===========================================================================
  // ERROR
  // ===========================================================================

  Widget _buildError() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 45,
              color: colorOscuro,
            ),
            const SizedBox(height: 15),
            const Text(
              'No se pudo cargar el constructor.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                color: colorOscuro,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            if (_error != null)
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: colorGris,
                  fontSize: 11,
                ),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorCeleste,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Reintentar',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // DESKTOP
  // ===========================================================================

  Widget _buildDesktop(
    BuildContext context,
    TeamProfileModel profile,
    BoxConstraints constraints,
  ) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;

    final horizontalPadding = _clamp(
      width * 0.018,
      14,
      28,
    );

    final verticalPadding = _clamp(
      height * 0.018,
      10,
      20,
    );

    final leftPanelWidth = _clamp(
      width * 0.245,
      215,
      345,
    );

    final contentGap = _clamp(
      width * 0.018,
      15,
      28,
    );

    final rightColumnWidth = _clamp(
      width * 0.23,
      205,
      300,
    );

    final headerHeight = _clamp(
      height * 0.235,
      105,
      145,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        verticalPadding,
        horizontalPadding,
        verticalPadding,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ===================================================================
          // COSTADO IZQUIERDO
          // ===================================================================

          SizedBox(
            width: leftPanelWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: BackButtonWidget(
                    label: 'Volver',
                    backgroundColor: colorCeleste,
                  ),
                ),

                SizedBox(
                  height: _clamp(
                    height * 0.025,
                    10,
                    17,
                  ),
                ),

                // -------------------------------------------------------------
                // AUTO
                //
                // Ocupa todo el espacio vertical restante del costado.
                // -------------------------------------------------------------

                Expanded(
                  child: _buildDesktopCar(
                    profile,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(
            width: contentGap,
          ),

          // ===================================================================
          // CENTRO + DERECHA
          // ===================================================================

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // =============================================================
                // HEADER
                // =============================================================

                SizedBox(
                  height: headerHeight,
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _displayTeamName(
                                profile.constructor.name,
                              ),
                              maxLines: 1,
                              style: const TextStyle(
                                fontFamily: 'DotGothic16',
                                color: colorCeleste,
                                fontSize: 76,
                                fontWeight: FontWeight.w400,
                                height: 0.9,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        '${profile.season.year}',
                        style: const TextStyle(
                          fontFamily: 'DotGothic16',
                          color: colorOscuro,
                          fontSize: 31,
                          fontWeight: FontWeight.w400,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(
                  height: _clamp(
                    height * 0.018,
                    8,
                    13,
                  ),
                ),

                // =============================================================
                // DRIVERS + LEGACY
                // =============================================================

                Expanded(
                  flex: 65,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _buildDriversCard(
                          profile,
                        ),
                      ),
                      SizedBox(
                        width: contentGap,
                      ),
                      SizedBox(
                        width: rightColumnWidth,
                        child: _buildLegacyCard(
                          profile,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(
                  height: _clamp(
                    height * 0.025,
                    11,
                    18,
                  ),
                ),

                // =============================================================
                // TECHNICAL + REGULATIONS + LOGO
                // =============================================================

                Expanded(
                  flex: 28,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _buildTechnicalCard(
                          profile,
                        ),
                      ),
                      SizedBox(
                        width: contentGap,
                      ),
                      SizedBox(
                        width: rightColumnWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: 36,
                              child: _buildRegulationsButton(
                                profile,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Expanded(
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    right: 15,
                                    child: _buildTeamLogo(
                                      profile,
                                    ),
                                  ),
                                  const Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: RotatedBox(
                                      quarterTurns: 1,
                                      child: Text(
                                        'Official page',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          color: colorOscuro,
                                          fontSize: 8,
                                          fontWeight: FontWeight.w400,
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
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // AUTO DESKTOP
  // ===========================================================================

  Widget _buildDesktopCar(
    TeamProfileModel profile,
  ) {
    final asset =
        'lib/assets/cars/'
        '${_teamAssetName(profile.constructor.name)}.png';

    return ClipRect(
      child: SizedBox.expand(
        child: Image.asset(
          asset,

          // -------------------------------------------------------------------
          // IMPORTANTE
          //
          // En desktop queremos que el auto recorra TODO el alto del costado.
          // fitHeight prioriza precisamente eso.
          // -------------------------------------------------------------------

          fit: BoxFit.fitHeight,
          alignment: Alignment.bottomCenter,
          errorBuilder: (
            context,
            error,
            stackTrace,
          ) {
            debugPrint(
              'ERROR AUTO DESKTOP: $asset | $error',
            );

            return const Center(
              child: Icon(
                Icons.directions_car_filled_rounded,
                color: colorGris,
                size: 90,
              ),
            );
          },
        ),
      ),
    );
  }

  // ===========================================================================
  // AUTO GENERAL
  // TABLET / MOBILE
  // ===========================================================================

  Widget _buildCarImage(
    TeamProfileModel profile,
  ) {
    final asset =
        'lib/assets/cars/'
        '${_teamAssetName(profile.constructor.name)}.png';

    return Image.asset(
      asset,
      fit: BoxFit.contain,
      alignment: Alignment.center,
      errorBuilder: (
        context,
        error,
        stackTrace,
      ) {
        debugPrint(
          'ERROR AUTO: $asset | $error',
        );

        return const Center(
          child: Icon(
            Icons.directions_car_filled_rounded,
            color: colorGris,
            size: 80,
          ),
        );
      },
    );
  }

  // ===========================================================================
  // TABLET / VENTANA INTERMEDIA
  // ===========================================================================

  Widget _buildTablet(
    BuildContext context,
    TeamProfileModel profile,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        18,
        16,
        18,
        28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: BackButtonWidget(
              label: 'Volver',
              backgroundColor: colorCeleste,
            ),
          ),

          const SizedBox(height: 17),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _displayTeamName(
                profile.constructor.name,
              ),
              maxLines: 1,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'DotGothic16',
                color: colorCeleste,
                fontSize: 65,
                height: 0.9,
              ),
            ),
          ),

          const SizedBox(height: 3),

          Text(
            '${profile.season.year}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'DotGothic16',
              color: colorOscuro,
              fontSize: 29,
              height: 1,
            ),
          ),

          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (
              context,
              constraints,
            ) {
              final width = constraints.maxWidth;

              // ---------------------------------------------------------------
              // Tablet relativamente ancho:
              // auto a la izquierda + drivers a la derecha.
              // ---------------------------------------------------------------

              if (width >= 720) {
                return SizedBox(
                  height: 470,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 34,
                        child: _buildCarImage(
                          profile,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 66,
                        child: Column(
                          children: [
                            Expanded(
                              flex: 58,
                              child: _buildDriversCard(
                                profile,
                              ),
                            ),
                            const SizedBox(height: 15),
                            Expanded(
                              flex: 42,
                              child: _buildTechnicalCard(
                                profile,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  SizedBox(
                    height: 390,
                    child: _buildCarImage(
                      profile,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 250,
                    child: _buildDriversCard(
                      profile,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 150,
                    child: _buildTechnicalCard(
                      profile,
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 16),

          SizedBox(
            height: 245,
            child: _buildLegacyCard(
              profile,
            ),
          ),

          const SizedBox(height: 16),

          Center(
            child: SizedBox(
              width: 190,
              height: 38,
              child: _buildRegulationsButton(
                profile,
              ),
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            height: 90,
            child: _buildTeamLogo(
              profile,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // MOBILE
  // ===========================================================================

  Widget _buildMobile(
    BuildContext context,
    TeamProfileModel profile,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        17,
        15,
        17,
        30,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: BackButtonWidget(
              label: 'Volver',
              backgroundColor: colorCeleste,
            ),
          ),

          const SizedBox(height: 18),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _displayTeamName(
                profile.constructor.name,
              ),
              maxLines: 1,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'DotGothic16',
                color: colorCeleste,
                fontSize: 58,
                height: 0.9,
              ),
            ),
          ),

          const SizedBox(height: 3),

          Text(
            '${profile.season.year}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'DotGothic16',
              color: colorOscuro,
              fontSize: 28,
              height: 1,
            ),
          ),

          const SizedBox(height: 17),

          SizedBox(
            height: 400,
            child: _buildCarImage(
              profile,
            ),
          ),

          const SizedBox(height: 18),

          SizedBox(
            height: 245,
            child: _buildDriversCard(
              profile,
            ),
          ),

          const SizedBox(height: 15),

          SizedBox(
            height: 245,
            child: _buildLegacyCard(
              profile,
            ),
          ),

          const SizedBox(height: 15),

          SizedBox(
            height: 145,
            child: _buildTechnicalCard(
              profile,
            ),
          ),

          const SizedBox(height: 15),

          Center(
            child: SizedBox(
              width: 190,
              height: 38,
              child: _buildRegulationsButton(
                profile,
              ),
            ),
          ),

          const SizedBox(height: 15),

          SizedBox(
            height: 90,
            child: _buildTeamLogo(
              profile,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // DRIVERS CARD
  // ===========================================================================

  Widget _buildDriversCard(
    TeamProfileModel profile,
  ) {
    final drivers = profile.drivers;

    return Container(
      decoration: BoxDecoration(
        color: colorCard,
        borderRadius: BorderRadius.circular(13),
      ),
      padding: const EdgeInsets.fromLTRB(
        30,
        17,
        7,
        10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DRIVERS',
            style: TextStyle(
              fontFamily: 'Inter',
              color: colorOscuro,
              fontSize: 26,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: drivers.isEmpty
                ? const Center(
                    child: Text(
                      'No driver information',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: colorGris,
                        fontSize: 12,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (
                        int index = 0;
                        index < drivers.length && index < 2;
                        index++
                      ) ...[
                        Expanded(
                          child: _buildDriverRow(
                            drivers[index],
                          ),
                        ),
                        if (index == 0 && drivers.length > 1)
                          const SizedBox(height: 8),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // DRIVER
  // ===========================================================================

  Widget _buildDriverRow(
    TeamDriverModel driver,
  ) {
    final canTap = widget.onDriverTap != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: canTap
            ? () {
                widget.onDriverTap!(
                  driver,
                );
              }
            : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // -----------------------------------------------------------------
            // BLOQUE CELESTE
            // -----------------------------------------------------------------

            Flexible(
              flex: 31,
              child: Container(
                constraints: const BoxConstraints(
                  minWidth: 76,
                  maxWidth: 110,
                ),
                color: colorCeleste,
              ),
            ),

            const SizedBox(width: 13),

            // -----------------------------------------------------------------
            // DATOS PILOTO
            // -----------------------------------------------------------------

            Expanded(
              flex: 69,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    constraints: const BoxConstraints(
                      minHeight: 40,
                      maxHeight: 46,
                    ),
                    decoration: BoxDecoration(
                      color: colorOscuro,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 66,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              driver.permanentNumber?.toString() ?? '—',
                              maxLines: 1,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                color: colorCeleste,
                                fontSize: 31,
                                height: 1,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            _driverDisplayName(
                              driver.fullName,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 5),

                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Nationality: '
                          '${_nationalityCode(driver.nationality)}'
                          ' | Points: '
                          '${_formatPoints(driver.points)}',
                          maxLines: 1,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            color: colorOscuro,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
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
    );
  }

  // ===========================================================================
  // TEAM LEGACY
  // ===========================================================================

  Widget _buildLegacyCard(
    TeamProfileModel profile,
  ) {
    final legacy = profile.legacy;

    return Container(
      decoration: BoxDecoration(
        color: colorCard,
        borderRadius: BorderRadius.circular(13),
      ),
      padding: const EdgeInsets.fromLTRB(
        22,
        17,
        18,
        17,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'Team Legacy',
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'Inter',
                color: colorCeleste,
                fontSize: 23,
                fontWeight: FontWeight.w600,
                height: 1,
              ),
            ),
          ),

          const SizedBox(height: 11),

          _legacyText(
            'Constructor’s Title: ${legacy.constructorTitles}',
          ),
          _legacyText(
            'Driver’s Title: ${legacy.driverTitles}',
          ),
          _legacyText(
            'Grand Prix Wins: ${legacy.grandPrixWins}',
          ),
          _legacyText(
            'Podiums: ${legacy.podiums}',
          ),

          const Spacer(),

          Align(
            alignment: Alignment.center,
            child: SizedBox(
              width: 141,
              height: 34,
              child: Material(
                color: colorCeleste,
                borderRadius: BorderRadius.circular(6),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: widget.onTeamHistoryTap,
                  child: const Center(
                    child: Text(
                      'Team History',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legacyText(
    String text,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 9,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          maxLines: 1,
          style: const TextStyle(
            fontFamily: 'Inter',
            color: Colors.black,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // TECHNICAL
  // ===========================================================================

  Widget _buildTechnicalCard(
    TeamProfileModel profile,
  ) {
    final tech = profile.technical;

    return Container(
      decoration: BoxDecoration(
        color: colorCard,
        borderRadius: BorderRadius.circular(13),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 21,
        vertical: 8,
      ),
      alignment: Alignment.centerLeft,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: RichText(
          text: TextSpan(
            style: const TextStyle(
              fontFamily: 'Inter',
              color: colorOscuro,
              fontSize: 14,
              height: 1.15,
            ),
            children: [
              _technicalLine(
                'Power Unit',
                tech.powerUnit,
              ),
              _technicalLine(
                'Chassis',
                tech.chassis,
              ),
              _technicalLine(
                'Weight',
                tech.weight,
              ),
              _technicalLine(
                'Tyres',
                tech.tyres,
              ),
              _technicalLine(
                'Top Speed',
                tech.topSpeed,
                last: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  TextSpan _technicalLine(
    String title,
    String? value, {
    bool last = false,
  }) {
    return TextSpan(
      children: [
        TextSpan(
          text: '$title: ',
          style: const TextStyle(
            fontWeight: FontWeight.w900,
          ),
        ),
        TextSpan(
          text: _displayValue(
            value,
          ),
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        if (!last)
          const TextSpan(
            text: '\n',
          ),
      ],
    );
  }

  // ===========================================================================
  // REGULATIONS
  // ===========================================================================

  Widget _buildRegulationsButton(
    TeamProfileModel profile,
  ) {
    return Material(
      color: colorCeleste,
      borderRadius: BorderRadius.circular(6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: profile.season.year == 2026
            ? _open2026Regulations
            : () {},
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
              ),
              child: Text(
                '${profile.season.year} Regulations',
                maxLines: 1,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open2026Regulations() async {
    final uri = Uri.parse(
      regulations2026Url,
    );

    try {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (error) {
      debugPrint(
        'No se pudo abrir Regulations: $error',
      );
    }
  }

  // ===========================================================================
  // LOGO EQUIPO
  // ===========================================================================

  Widget _buildTeamLogo(
    TeamProfileModel profile,
  ) {
    final asset =
        'lib/assets/teams/'
        '${_teamAssetName(profile.constructor.name)}.png';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          final url = profile.constructor.url;

          if (url == null || url.trim().isEmpty) {
            // Sigue siendo clickeable,
            // pero no realiza ninguna acción.
            return;
          }

          _openTeamPage(
            url,
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(4),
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
                'ERROR LOGO: $asset | $error',
              );

              return Center(
                child: Text(
                  profile.constructor.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: colorCeleste,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openTeamPage(
    String url,
  ) async {
    final uri = Uri.tryParse(
      url.trim(),
    );

    if (uri == null) {
      return;
    }

    try {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (error) {
      debugPrint(
        'No se pudo abrir página del equipo: $error',
      );
    }
  }

  // ===========================================================================
  // HELPERS
  // ===========================================================================

  String _displayValue(
    String? value,
  ) {
    if (value == null || value.trim().isEmpty) {
      return '---';
    }

    return value.trim();
  }

  String _displayTeamName(
    String name,
  ) {
    final lower = name.toLowerCase();

    if (lower.contains('mercedes')) {
      return 'Mercedes';
    }

    if (lower.contains('mclaren')) {
      return 'McLaren';
    }

    if (lower.contains('ferrari')) {
      return 'Ferrari';
    }

    if (lower.contains('red bull')) {
      return 'Red Bull';
    }

    if (lower.contains('aston martin')) {
      return 'Aston Martin';
    }

    if (lower.contains('williams')) {
      return 'Williams';
    }

    if (lower.contains('alpine')) {
      return 'Alpine';
    }

    if (lower.contains('haas')) {
      return 'Haas';
    }

    if (lower.contains('audi')) {
      return 'Audi';
    }

    if (lower.contains('racing bulls') ||
        lower.contains('visa cash app')) {
      return 'Racing Bulls';
    }

    if (lower.contains('cadillac')) {
      return 'Cadillac';
    }

    return name;
  }

  String _teamAssetName(
    String name,
  ) {
    final lower = name.toLowerCase();

    if (lower.contains('mercedes')) {
      return 'mercedes';
    }

    if (lower.contains('ferrari')) {
      return 'ferrari';
    }

    if (lower.contains('mclaren')) {
      return 'mclaren';
    }

    if (lower.contains('red bull')) {
      return 'red_bull';
    }

    if (lower.contains('aston martin')) {
      return 'aston_martin';
    }

    if (lower.contains('alpine')) {
      return 'alpine';
    }

    if (lower.contains('williams')) {
      return 'williams';
    }

    if (lower.contains('haas')) {
      return 'haas';
    }

    if (lower.contains('racing bulls') ||
        lower.contains('visa cash app')) {
      return 'racing_bulls';
    }

    if (lower.contains('audi') ||
        lower.contains('sauber') ||
        lower.contains('stake')) {
      return 'audi';
    }

    if (lower.contains('cadillac')) {
      return 'cadillac';
    }

    return lower
        .replaceAll('&', 'and')
        .replaceAll(
          RegExp(r'[^a-z0-9]+'),
          '_',
        )
        .replaceAll(
          RegExp(r'^_+|_+$'),
          '',
        );
  }

  String _driverDisplayName(
    String fullName,
  ) {
    final cleanName = fullName.trim();

    if (cleanName.isEmpty) {
      return '---';
    }

    if (cleanName.toLowerCase().contains(
          'andrea kimi antonelli',
        )) {
      return 'Kimi Antonelli';
    }

    return cleanName;
  }

  String _nationalityCode(
    String? nationality,
  ) {
    if (nationality == null ||
        nationality.trim().isEmpty) {
      return '---';
    }

    final value = nationality.trim().toLowerCase();

    const codes = <String, String>{
      'british': 'GBR',
      'united kingdom': 'GBR',
      'italian': 'ITA',
      'italy': 'ITA',
      'german': 'GER',
      'germany': 'GER',
      'spanish': 'ESP',
      'spain': 'ESP',
      'french': 'FRA',
      'france': 'FRA',
      'dutch': 'NED',
      'netherlands': 'NED',
      'australian': 'AUS',
      'australia': 'AUS',
      'canadian': 'CAN',
      'canada': 'CAN',
      'monegasque': 'MON',
      'monégasque': 'MON',
      'monaco': 'MON',
      'mexican': 'MEX',
      'mexico': 'MEX',
      'japanese': 'JPN',
      'japan': 'JPN',
      'thai': 'THA',
      'thailand': 'THA',
      'brazilian': 'BRA',
      'brazil': 'BRA',
      'new zealander': 'NZL',
      'new zealand': 'NZL',
      'american': 'USA',
      'united states': 'USA',
    };

    final mapped = codes[value];

    if (mapped != null) {
      return mapped;
    }

    final raw = nationality.trim();

    if (raw.length <= 3) {
      return raw.toUpperCase();
    }

    return raw.substring(0, 3).toUpperCase();
  }

  String _formatPoints(
    double points,
  ) {
    if (points == points.roundToDouble()) {
      return points.toInt().toString();
    }

    return points.toStringAsFixed(1);
  }

  double _clamp(
    double value,
    double min,
    double max,
  ) {
    return value.clamp(min, max).toDouble();
  }
}