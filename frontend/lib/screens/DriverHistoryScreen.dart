import 'package:flutter/material.dart';

import '../models/driver_profile_model.dart';
import '../models/home_model.dart';
import '../services/api_service.dart';

class DriverHistoryScreen extends StatefulWidget {
  final DriverSummaryModel driver;

  const DriverHistoryScreen({
    super.key,
    required this.driver,
  });

  @override
  State<DriverHistoryScreen> createState() =>
      _DriverHistoryScreenState();
}

class _DriverHistoryScreenState
    extends State<DriverHistoryScreen> {
  // ==========================================================================
  // COLORES
  // ==========================================================================

  static const colorGrisFondo = Color(0xFFEFEFEF);
  static const colorGrisTexto = Color(0xFF383838);

  // ==========================================================================
  // STATE
  //
  // Datos reales desde:
  // GET /api/drivers/{id}
  // ==========================================================================

  bool _loading = true;
  String? _error;
  DriverProfileModel? _profile;

  @override
  void initState() {
    super.initState();

    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final profile = await ApiService.getDriverProfile(
        driverId: widget.driver.id,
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

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final career = _profile?.career;

    final totalSeasons = _profile?.totalSeasons ?? 0;
    final totalGrandPrix = career?.starts ?? 0;
    final totalWins = career?.wins ?? 0;
    final totalPodiums = career?.podiums ?? 0;
    final totalPoles = _profile?.totalPoles ?? 0;

    return Scaffold(
      backgroundColor: colorGrisFondo,

      body: SafeArea(
        child: Column(
          children: [
            // Cabecera con botón volver.
            _buildHeader(context),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: SingleChildScrollView(
                  physics:
                      const AlwaysScrollableScrollPhysics(),

                  // El segundo valor (8) controla cuánto
                  // se separa el contenido desde arriba.
                  padding: const EdgeInsets.fromLTRB(
                    28,
                    8,
                    28,
                    28,
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      // =========================================================
                      // TÍTULO
                      // =========================================================

                      const Text(
                        'Histórico',

                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: colorGrisTexto,
                          fontSize: 36,
                          fontWeight:
                              FontWeight.w900,
                          fontStyle:
                              FontStyle.italic,
                        ),
                      ),

                      const SizedBox(height: 2),

                      // Nombre dinámico del piloto.
                      Text(
                        widget.driver.fullName,

                        style: const TextStyle(
                          fontFamily: 'Inter',
                          color: colorGrisTexto,
                          fontSize: 24,
                          fontWeight:
                              FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 22),

                      // =========================================================
                      // RESUMEN
                      // =========================================================

                      const Text(
                        'Resumen',

                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: colorGrisTexto,
                          fontSize: 20,
                          fontWeight:
                              FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Tarjeta con estadísticas principales.
                      if (_error != null)
                        _buildErrorState()
                      else
                        _buildStatsCard(
                          loading: _loading,
                          totalSeasons: totalSeasons,
                          totalGrandPrix: totalGrandPrix,
                          totalWins: totalWins,
                          totalPodiums: totalPodiums,
                          totalPoles: totalPoles,
                        ),

                      const SizedBox(height: 26),

                      // =========================================================
                      // TRAYECTORIA
                      // =========================================================

                      const Text(
                        'Trayectoria',

                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: colorGrisTexto,
                          fontSize: 20,
                          fontWeight:
                              FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 10),

                      if (!_loading &&
                          _error == null &&
                          (_profile?.seasons.isEmpty ??
                              true))
                        _buildHistoryEmptyState()
                      else if (_error == null)
                        _buildSeasonsList(
                          _profile?.seasons ?? const [],
                        ),
                    ],
                  ),
                ),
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

  Widget _buildHeader(
    BuildContext context,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        18,
        20,
        0,
      ),

      child: Align(
        alignment: Alignment.centerLeft,

        child: Material(
          color: colorGrisTexto,

          borderRadius:
              BorderRadius.circular(11),

          child: InkWell(
            borderRadius:
                BorderRadius.circular(11),

            onTap: () {
              Navigator.pop(context);
            },

            child: const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),

              child: Row(
                mainAxisSize:
                    MainAxisSize.min,

                children: [
                  Icon(
                    Icons.chevron_left,
                    color: Colors.white,
                    size: 17,
                  ),

                  SizedBox(width: 7),

                  Text(
                    'Perfil',

                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight:
                          FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // ERROR
  // ==========================================================================

  Widget _buildErrorState() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(12),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'No se pudo cargar el histórico.',
            style: TextStyle(
              fontFamily: 'Inter',
              color: colorGrisTexto,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 10),

          FilledButton(
            onPressed: _load,
            child: const Text(
              'Reintentar',
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // TARJETA RESUMEN HISTÓRICO
  //
  // Muestra:
  // - temporadas
  // - Grandes Premios
  // - victorias
  // - podios
  // - poles
  //
  // Datos reales desde GET /api/drivers/{id}.
  // ==========================================================================

  Widget _buildStatsCard({
    required bool loading,
    required int totalSeasons,
    required int totalGrandPrix,
    required int totalWins,
    required int totalPodiums,
    required int totalPoles,
  }) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 20,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(12),
      ),

      child: loading
          ? const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: 10,
                ),
                child: CircularProgressIndicator(),
              ),
            )
          : Wrap(
              // Separación horizontal.
              spacing: 40,

              // Separación vertical si no caben todos
              // en una sola fila.
              runSpacing: 22,

              children: [
                _historyStat(
                  'Temporadas',
                  totalSeasons.toString(),
                ),

                _historyStat(
                  'Grandes Premios',
                  totalGrandPrix.toString(),
                ),

                _historyStat(
                  'Victorias',
                  totalWins.toString(),
                ),

                _historyStat(
                  'Podios',
                  totalPodiums.toString(),
                ),

                _historyStat(
                  'Poles',
                  totalPoles.toString(),
                ),
              ],
            ),
    );
  }

  // ==========================================================================
  // ESTADÍSTICA INDIVIDUAL
  //
  // Ejemplo:
  //
  // Victorias
  // 4
  // ==========================================================================

  Widget _historyStat(
    String label,
    String value,
  ) {
    return SizedBox(
      width: 130,

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          // Nombre de la estadística.
          Text(
            label,

            style: const TextStyle(
              fontFamily: 'Inter',
              color: Color(
                0xFF777777,
              ),
              fontSize: 13,
              fontWeight:
                  FontWeight.w600,
            ),
          ),

          const SizedBox(height: 5),

          // Número.
          Text(
            value,

            style: const TextStyle(
              fontFamily: 'Inter',
              color: colorGrisTexto,
              fontSize: 29,
              fontWeight:
                  FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // TRAYECTORIA
  //
  // 2026  Mercedes  #3  160 pts
  // 2025  Mercedes  #4  ...
  //
  // Construida a partir de "seasons" en
  // GET /api/drivers/{id}.
  // ==========================================================================

  Widget _buildSeasonsList(
    List<DriverSeasonStatModel> seasons,
  ) {
    return Container(
      width: double.infinity,

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(12),
      ),

      child: Column(
        children: [
          for (final season in seasons)
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                season == seasons.last ? 14 : 0,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 55,
                        child: Text(
                          season.year?.toString() ?? '—',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            color: colorGrisTexto,
                            fontSize: 15,
                            fontWeight:
                                FontWeight.w900,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Text(
                          season.constructorName ??
                              'Sin equipo',
                          maxLines: 1,
                          overflow:
                              TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            color: colorGrisTexto,
                            fontSize: 15,
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),
                      ),

                      Text(
                        season.championshipPosition !=
                                null
                            ? '#${season.championshipPosition}'
                            : '—',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          color: Color(0xFF777777),
                          fontSize: 13,
                          fontWeight:
                              FontWeight.w700,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Text(
                        '${_formatPoints(season.points)} pts',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          color: colorGrisTexto,
                          fontSize: 13,
                          fontWeight:
                              FontWeight.w700,
                        ),
                      ),
                    ],
                  ),

                  if (season != seasons.last)
                    const Padding(
                      padding: EdgeInsets.only(
                        top: 14,
                      ),
                      child: Divider(
                        height: 1,
                        thickness: 1,
                        color: Color(0xFFEFEFEF),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _formatPoints(
    double points,
  ) {
    if (points == points.roundToDouble()) {
      return points.toInt().toString();
    }

    return points.toStringAsFixed(1);
  }

  // ==========================================================================
  // TRAYECTORIA VACÍA
  // ==========================================================================

  Widget _buildHistoryEmptyState() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(12),
      ),

      child: const Row(
        children: [
          Icon(
            Icons.timeline,
            color: colorGrisTexto,
            size: 24,
          ),

          SizedBox(width: 14),

          Expanded(
            child: Text(
              'Todavía no hay temporadas registradas '
              'para este piloto.',

              style: TextStyle(
                fontFamily: 'Inter',
                color: colorGrisTexto,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
