import 'package:flutter/material.dart';

import '../models/home_model.dart';

class DriverHistoryScreen extends StatelessWidget {
  final DriverSummaryModel driver;

  const DriverHistoryScreen({
    super.key,
    required this.driver,
  });

  // ==========================================================================
  // COLORES
  // ==========================================================================

  static const colorGrisFondo = Color(0xFFEFEFEF);
  static const colorGrisTexto = Color(0xFF383838);

  // ==========================================================================
  // DATA HISTÓRICA TEMPORAL
  //
  // ESTO VA AQUÍ:
  // dentro de DriverHistoryScreen,
  // pero FUERA del build().
  //
  // Por ahora están en 0 para dejar el front funcionando.
  // Después estos valores vendrán desde:
  //
  // /api/drivers/{id}/history
  // ==========================================================================

  int get totalSeasons => 0;
  int get totalGrandPrix => 0;
  int get totalWins => 0;
  int get totalPodiums => 0;
  int get totalPoles => 0;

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
            // Cabecera con botón volver.
            _buildHeader(context),

            Expanded(
              child: SingleChildScrollView(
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
                      driver.fullName,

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
                    _buildStatsCard(),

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

                    // Mientras no tengamos histórico desde API,
                    // dejamos un estado temporal.
                    _buildHistoryEmptyState(),
                  ],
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
  // TARJETA RESUMEN HISTÓRICO
  //
  // Muestra:
  // - temporadas
  // - Grandes Premios
  // - victorias
  // - podios
  // - poles
  // ==========================================================================

  Widget _buildStatsCard() {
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

      child: Wrap(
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
  // Por ahora esta sección es placeholder.
  //
  // Después aquí tendremos algo como:
  //
  // 2026  Mercedes  #3  160 pts
  // 2025  Mercedes  #4  ...
  // 2024  Mercedes  #6  ...
  //
  // Cada temporada podrá ser clickeable.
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
              'La trayectoria por temporada se '
              'cargará desde el histórico del piloto.',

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